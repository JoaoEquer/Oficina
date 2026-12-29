#!/usr/bin/env bash
# Oficina — test for atualizar-maquina.cmd. No network: "GitHub" is a folder of bare repos.
#   bash scripts/test-atualizar-maquina.sh
set -euo pipefail
script="$(cd "$(dirname "$0")" && pwd)/atualizar-maquina.cmd"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
command -v cygpath >/dev/null 2>&1 && tmp="$(cygpath -m "$tmp")"
export GIT_CONFIG_GLOBAL="$tmp/gitconfig" COMPUTERNAME=PC
git config --global url."file:///${tmp#/}/gh/".insteadOf https://github.com/
git config --global user.name t; git config --global user.email t@t
git config --global init.defaultBranch main; git config --global core.autocrlf false
mkdir -p "$tmp/gh" "$tmp/outra" "$tmp/pc"

novo() { # novo <dono/repo> [vault]
  git init -q --bare "$tmp/gh/$1.git"; git clone -q "https://github.com/$1.git" "$tmp/outra/${1#*/}" 2>/dev/null
  ( cd "$tmp/outra/${1#*/}"; echo base > base
    if [ "${2:-}" ]; then mkdir .obsidian; echo x > .obsidian/x; echo inicio > log.md; fi
    git add -A; git commit -q -m base; git push -q origin main )
  git clone -q "https://github.com/$1.git" "$tmp/pc/${1#*/}"
}
muda() { ( cd "$tmp/$1"; echo "$2" >> "$3"; git add -A; git commit -q -m "$2"; [ "${4:-}" ] && git push -q origin HEAD; true ); }
no_gh() { git --git-dir="$tmp/gh/$1.git" "${@:2}"; }

for r in atras divergiu ramo sujo juntada recente; do novo "JoaoEquer/$r"; done
novo JoaoEquer/limpo; novo JoaoEquer/zerado; novo JoaoEquer/vaultlimpo v
novo JoaoEquer/vault v; novo JoaoEquer/vaultwin v; novo Empresa/producao
muda outra/atras n1 n push
muda outra/divergiu n1 n push; muda pc/divergiu p1 p
git -C "$tmp/pc/ramo" checkout -q -b feat/x; muda pc/ramo f1 f
# nota salva com quebra de linha do Windows: não pode duplicar o arquivo
muda outra/vaultwin nota-outra log.md push; printf 'inicio\r\nnota-pc\r\n' > "$tmp/pc/vaultwin/log.md"
muda outra/vault nota-outra log.md push; echo nota-pc >> "$tmp/pc/vault/log.md"
echo mexido >> "$tmp/pc/sujo/base"
git -C "$tmp/pc/juntada" checkout -q -b feat/pronta; muda pc/juntada f1 f; git -C "$tmp/pc/juntada" push -q -u origin feat/pronta
( cd "$tmp/outra/juntada"; git fetch -q; git merge -q --no-ff --no-edit origin/feat/pronta; git push -q origin main )
git -C "$tmp/pc/recente" checkout -q -b feat/comecando
muda pc/producao p1 p
# histórico refeito no GitHub para tirar uma senha: o do PC é o antigo e não pode voltar
for r in limpo vaultlimpo; do
  muda outra/$r n1 n push; echo senha=123 > "$tmp/outra/$r/segredo"; muda outra/$r com-segredo n push; muda outra/$r n3 n push
  git -C "$tmp/pc/$r" pull -q
  ( cd "$tmp/outra/$r"; git filter-branch -f --index-filter 'git rm -q --cached --ignore-unmatch segredo' HEAD >/dev/null 2>&1; git push -q -f origin main )
done
muda pc/limpo trabalho-novo t; git -C "$tmp/pc/limpo" branch feat/antiga
echo nota-pc >> "$tmp/pc/vaultlimpo/log.md"
# recomeçado do zero, sem nenhum commit em comum
( cd "$tmp/outra/zerado"; git checkout -q --orphan z; git commit -q -m limpo; git push -q -f origin z:main )
muda pc/zerado p1 p
antes="$(git -C "$tmp/pc/divergiu" rev-parse HEAD)"

saida="$(bash "$script" --so-conferir "$tmp/pc")"
[ "$(no_gh JoaoEquer/ramo branch | wc -l)" -eq 1 ] || { echo "--so-conferir enviou algo"; exit 1; }
saida="$(bash "$script" "$tmp/pc")"

erro=0; ok() { if eval "$2"; then echo "[ok] $1"; else echo "[FALHOU] $1"; erro=1; fi; }
ok "avança o que está atrás"            '[ -f "$tmp/pc/atras/n" ]'
ok "guarda o que divergiu, sem mexer na main" '[ "$(no_gh JoaoEquer/divergiu rev-parse maquina/pc/main)" = "$antes" ] && ! no_gh JoaoEquer/divergiu cat-file -e main:p 2>/dev/null'
ok "não altera a branch local que divergiu" '[ "$(git -C "$tmp/pc/divergiu" rev-parse HEAD)" = "$antes" ]'
ok "volta para a principal quando a branch já entrou" '[ "$(git -C "$tmp/pc/juntada" branch --show-current)" = main ] && [ -f "$tmp/pc/juntada/f" ]'
ok "não tira ninguém de branch recém-criada" '[ "$(git -C "$tmp/pc/recente" branch --show-current)" = feat/comecando ]'
ok "envia branch nova"                  'no_gh JoaoEquer/ramo rev-parse -q --verify feat/x >/dev/null'
ok "junta as notas dos dois lados"      'no_gh JoaoEquer/vault show main:log.md | grep -q nota-pc && no_gh JoaoEquer/vault show main:log.md | grep -q nota-outra'
ok "nota com quebra de linha do Windows não duplica o diário" '[ "$(no_gh JoaoEquer/vaultwin show main:log.md | tr -d "\r" | sort | tr "\n" " ")" = "inicio nota-outra nota-pc " ]'
ok "não faz commit de código"           '[ -n "$(git -C "$tmp/pc/sujo" status --porcelain)" ]'
sem_segredo() { ! no_gh "JoaoEquer/$1" log --all --name-only --format= | grep -q segredo && [ "$(no_gh "JoaoEquer/$1" branch | wc -l)" -eq "$2" ]; }
ok "histórico refeito no GitHub não volta com o antigo" 'sem_segredo limpo 1 && sem_segredo vaultlimpo 1'
ok "histórico recomeçado do zero não recebe o antigo" '[ "$(no_gh JoaoEquer/zerado branch | wc -l)" -eq 1 ]'
ok "avisa quando o histórico foi refeito" '[ "$(grep -c "histórico antigo" <<<"$saida")" -eq 4 ]'
ok "não mexe em repositório de outro dono" '! no_gh Empresa/producao cat-file -e main:p 2>/dev/null && [ "$(no_gh Empresa/producao branch | wc -l)" -eq 1 ]'
[ "$erro" -eq 0 ] || { echo "$saida"; exit 1; }
