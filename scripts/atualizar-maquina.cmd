: <<'CMD'
@echo off
chcp 65001 >nul
set "BASH_EXE=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%BASH_EXE%" set "BASH_EXE=%LocalAppData%\Programs\Git\bin\bash.exe"
if not exist "%BASH_EXE%" (echo Git para Windows nao encontrado. & if not defined OFICINA_SEM_PAUSA pause & exit /b 1)
"%BASH_EXE%" "%~f0" %*
if not defined OFICINA_SEM_PAUSA pause
exit /b
CMD
# Oficina: deixa esta máquina igual ao GitHub, sem perder trabalho.
#
#   Windows: dois cliques neste arquivo, dentro da pasta dos projetos.
#   Terminal: bash atualizar-maquina.cmd [--so-conferir] [pasta]
#
# O que faz, em cada repositório da pasta:
#   1. envia ao GitHub os commits que só existem aqui. A branch principal nunca é enviada:
#      o que estiver parado nela vai para maquina/<nome-da-maquina>/<branch>;
#   2. avança as branches que só estão atrás (fast-forward);
#   3. num vault do Obsidian, também faz o commit das notas e junta os dois lados;
#   4. se a branch aberta já foi enviada e já entrou na principal, volta para a principal.
# Se o histórico foi refeito no GitHub (para tirar uma senha, por exemplo), o antigo daqui não sobe de novo: só avisa.
# O que nunca faz: apagar, forçar envio, fazer commit de código ou mexer em repositório de
# outro dono (OFICINA_DONO, por padrão JoaoEquer). Arquivo de código sem commit só aparece no aviso.
set -u
dono="${OFICINA_DONO:-JoaoEquer}"
conferir=0
pasta=""
for a in "$@"; do case "$a" in --so-conferir) conferir=1 ;; *) pasta="$a" ;; esac; done
if [ -z "$pasta" ]; then # sem pasta: a do arquivo, ou a que guarda a Oficina se ele estiver em Oficina/scripts
  pasta="$(cd "$(dirname "$0")" && pwd)"
  [ -f "$pasta/../.claude-plugin/plugin.json" ] && pasta="$pasta/../.."
fi
cd "$pasta" || exit 1
maquina="$(printf '%s' "${COMPUTERNAME:-$(hostname)}" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9-')"
export GIT_TERMINAL_PROMPT=0
uniao="$(mktemp)"; trap 'rm -f "$uniao"' EXIT
printf 'log.md merge=union\nindex.md merge=union\n' > "$uniao"
feito=0; pendente=0
diz() { printf '  %s\n' "$1"; }
fez() { diz "$1"; feito=$((feito + 1)); }
falta() { diz "ATENÇÃO: $1"; pendente=$((pendente + 1)); }
antigo="tem o histórico antigo de algo que foi refeito no GitHub; não enviei. Clone de novo em outra pasta e confira"
conta() { git rev-list --count "$1" 2>/dev/null || echo 0; }

junta_notas() { # junta_notas <ref>: traz o outro lado; em log.md e index.md ficam as linhas dos dois
  local base f nossas novas juntas
  base="$(git merge-base HEAD "$1")" || return 1
  git -c core.attributesFile="$uniao" merge -q --no-commit --no-ff "$1" >/dev/null 2>&1 || return 1
  for f in log.md index.md; do # trava: o resultado não pode ter mais linhas do que as daqui mais as que chegaram
    [ -f "$f" ] || continue
    nossas="$(git show "HEAD:$f" 2>/dev/null | wc -l)"
    novas="$(git diff --numstat "$base" "$1" -- "$f" | cut -f1)"
    juntas="$(git show ":$f" 2>/dev/null | wc -l)"
    [ "$juntas" -le "$((nossas + ${novas:-0} + 1))" ] || return 1
  done
  git commit -q --no-edit
}

refeito() { # refeito <branch> <commits do outro lado...>: o histórico daqui é uma versão antiga do que está no GitHub?
  local aqui="$1"; shift
  git merge-base "$aqui" "origin/$principal" >/dev/null 2>&1 || return 0
  # reescrever o histórico troca o código dos commits, mas mantém a data do autor e o título
  [ -n "$(LC_ALL=C comm -12 <(git log --format='%at %s' "$aqui" --not "$@" | LC_ALL=C sort -u) \
                            <(git log --format='%at %s' "$@" --not "$aqui" | LC_ALL=C sort -u))" ]
}

guarda() { # guarda <branch>: envia para uma branch própria desta máquina
  local alvo="maquina/$maquina/$1"
  git push -q origin "$1:refs/heads/$alvo" 2>/dev/null && { fez "$2 em $alvo"; return 0; }
  alvo="$alvo-$(date +%Y%m%d-%H%M)"
  git push -q origin "$1:refs/heads/$alvo" 2>/dev/null && { fez "$2 em $alvo"; return 0; }
  falta "não consegui enviar $1 ($2)"; return 1
}

repo() {
  local nome="$1" url principal atual sujos vault=0 b frente atras
  url="$(git remote get-url origin 2>/dev/null)" || { falta "sem cópia no GitHub"; return; }
  if ! printf '%s' "$url" | grep -qiE "[:/]$dono/[^/]+$"; then diz "de outro dono, não mexo"; return; fi
  if [ -e .git/MERGE_HEAD ] || [ -d .git/rebase-merge ] || [ -d .git/rebase-apply ]; then falta "merge ou rebase pela metade"; return; fi
  git fetch -q origin 2>/dev/null || { falta "não consegui falar com o GitHub"; return; }
  principal="$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null)"; principal="${principal#origin/}"
  [ -n "$principal" ] || { git show-ref -q --verify refs/remotes/origin/main && principal=main || principal=master; }
  atual="$(git symbolic-ref -q --short HEAD)"
  [ -d .obsidian ] && vault=1
  sujos="$(git status --porcelain | wc -l | tr -d ' ')"
  if [ "$sujos" -gt 0 ]; then
    if [ "$vault" = 1 ] && [ "$conferir" = 0 ] && [ -n "$atual" ]; then
      # autocrlf=input: nota salva com quebra de linha do Windows entra como as outras, senão o arquivo todo "muda"
      if git -c core.autocrlf=input -c core.safecrlf=false add -A && git commit -q -m "vault: notas salvas em $maquina"; then fez "commit de $sujos arquivos de nota"; sujos=0; else falta "o commit das notas falhou"; fi
    else falta "$sujos arquivos sem commit em ${atual:-HEAD solto}, não mexi"; fi
  fi
  if [ "$conferir" = 0 ] && [ -f scripts/check.mjs ] && command -v node >/dev/null 2>&1 && ! node scripts/check.mjs >/dev/null 2>&1; then
    falta "scripts/check.mjs falhou, então não enviei nada"; return
  fi
  for b in $(git for-each-ref --format='%(refname:short)' refs/heads); do
    if ! git show-ref -q --verify "refs/remotes/origin/$b"; then
      frente="$(git rev-list --count "$b" --not --remotes=origin 2>/dev/null || echo 0)"
      [ "$frente" -gt 0 ] || continue
      if refeito "$b" --remotes=origin; then falta "$b $antigo"
      elif [ "$conferir" = 1 ]; then falta "$b: $frente commits só aqui"
      elif git push -q -u origin "$b" 2>/dev/null; then fez "$b enviada ($frente commits)"
      else falta "não consegui enviar $b ($frente commits)"; fi
      continue
    fi
    frente="$(conta "origin/$b..$b")"; atras="$(conta "$b..origin/$b")"
    [ "$frente$atras" = "00" ] && continue
    if [ "$frente" -gt 0 ] && [ "$atras" -gt 0 ] && refeito "$b" "origin/$b"; then falta "$b $antigo"; continue; fi
    if [ "$conferir" = 1 ]; then falta "$b: $frente commits só aqui, $atras atrás"; continue; fi
    if [ "$frente" -eq 0 ]; then
      if [ "$b" != "$atual" ]; then git fetch -q . "refs/remotes/origin/$b:refs/heads/$b" 2>/dev/null && fez "$b avançou $atras commits" || falta "$b não avançou"
      elif git merge -q --ff-only "origin/$b" >/dev/null 2>&1; then fez "$b avançou $atras commits"
      else falta "$b está $atras commits atrás e tem arquivo sem commit no caminho"; fi
    elif [ "$vault" = 1 ] && [ "$b" = "$atual" ]; then
      if [ "$atras" -gt 0 ] && ! junta_notas "origin/$b"; then
        git merge --abort 2>/dev/null; guarda "$b" "conflito nas notas, guardei os $frente commits"; pendente=$((pendente + 1)); continue
      fi
      git push -q origin "$b" 2>/dev/null && fez "notas juntas e enviadas" || falta "notas juntas, mas o envio falhou"
    elif [ "$b" = "$principal" ] || [ "$atras" -gt 0 ]; then
      guarda "$b" "$frente commits só desta máquina, guardados" && [ "$atras" -gt 0 ] && falta "$b precisa ser juntada com o GitHub ($atras commits atrás)"
    elif git push -q origin "$b" 2>/dev/null; then fez "$b enviada ($frente commits)"
    else falta "não consegui enviar $b"; fi
  done
  if [ "$conferir" = 0 ] && [ "$sujos" = 0 ] && [ -n "$atual" ] && [ "$atual" != "$principal" ] &&
     git show-ref -q --verify "refs/remotes/origin/$atual" && git merge-base --is-ancestor "$atual" "origin/$principal"; then
    git switch -q "$principal" 2>/dev/null && fez "$atual já entrou na $principal; voltei para a $principal"
  fi
}

echo "Máquina: $maquina   Pasta: $(pwd)"
for d in */; do
  d="${d%/}"
  case "$d" in node_modules|.*) continue ;; esac
  if [ -e "$d/.git" ]; then echo "$d"; pushd "$d" >/dev/null || continue; repo "$d"; popd >/dev/null || exit 1
  elif [ -n "$(ls -A "$d" 2>/dev/null)" ]; then echo "$d"; falta "pasta sem git, só existe aqui"; fi
done
echo
[ "$conferir" = 1 ] && echo "Só conferi. Pendências: $pendente" || echo "Pronto. Ações: $feito. Pendências: $pendente"
exit 0
