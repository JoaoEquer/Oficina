# Norte da Oficina

A Oficina não tem trava nem teto. Skill nova e melhoria entram sempre que o uso mostrar onde. Este arquivo diz para onde crescer, como cada peça amadurece e quando ela sai. As regras de conteúdo continuam em [HOW-TO-GROW.md](HOW-TO-GROW.md).

## Para onde

Toda melhoria precisa empurrar pelo menos um destes três ponteiros. Se não empurra nenhum, ela espera no radar.

| Ponteiro | Como saber que melhorou |
|---|---|
| **Errar menos** | O agente parou de repetir um erro que eu já tinha corrigido |
| **Entregar versão melhor** | A versão nova do app saiu com menos retrabalho que a anterior |
| **Custar menos** | Caiu o custo fixo por sessão (`claude plugin details oficina`) ou o gasto no `/usage` |

## O que vira melhoria

| Sinal | O que fazer, nesta ordem |
|---|---|
| Corrigi o agente duas vezes do mesmo jeito | Ajustar a skill que já cobre o assunto. Skill nova só se nenhuma cobrir |
| Vi um vídeo, artigo ou repositório bom | Anotar no radar qual lacuna ele fecha. Copiar a ideia vem antes de instalar o pacote |
| Uma skill não disparou quando devia | Reescrever a `description`: o problema costuma ser o gatilho |
| Uma skill disparou e atrapalhou | Cortar o trecho que atrapalhou, ou dizer na `description` quando não usar |
| Um app pediu algo que se repetiu em outro app | Extrair o padrão, sem nome de cliente |

## Como uma peça amadurece

| Estágio | Entra quando | Sai quando |
|---|---|---|
| **Experimental** | Fecha uma lacuna que existe hoje. Pode entrar no mesmo dia | Foi usada em duas tarefas reais |
| **Em uso** | As duas tarefas ficaram melhores com ela, e o resultado está anotado | Passou três meses sem disparar, ou algo melhor apareceu |
| **Removida** | Ninguém sentiu falta | Fica no histórico do git, e volta se fizer falta |

Experimental leva a palavra **experimental** no `AGENTS.md`. O resultado das duas tarefas vai no `tests.md` da skill, em uma linha: data, tarefa, com a skill, sem a skill.

## O ciclo de uma melhoria

1. **Sinal.** Uma frase: o que aconteceu e em qual tarefa.
2. **Menor mudança que resolve.** Uma linha numa skill existente vale mais que uma skill nova.
3. **Prova.** Uma tarefa real, com e sem a mudança.
4. **PR com CI verde.** Entrou no `main`, chega a todas as máquinas.

## O ciclo de uma versão de app

A Oficina existe para os apps. Cada versão nova segue o mesmo caminho:

1. **Usar o app e anotar o que incomodou.** A lista vem do uso, não de ideia solta.
2. **Escolher até três melhorias** e escrever o objetivo da versão em uma frase.
3. **Questionar o plano** com a `grilling` antes de escrever código.
4. **Construir** com as skills da área e um teste para cada bug corrigido.
5. **Revisar** com quem não escreveu: `/oficina:review` em outra sessão.
6. **Publicar e usar por uma semana.** O que se repetir volta para a Oficina.

Uma versão por vez, em um app por vez. Para escolher o app, a ordem é:

1. está quebrado para alguém que usa hoje;
2. outra pessoa depende dele;
3. gera renda ou prova de trabalho;
4. ideia nova.

## Ritmo

| Quando | O quê |
|---|---|
| Ao começar e ao fechar o dia | `scripts/atualizar-maquina.cmd` na pasta dos projetos |
| Uma vez por mês | Medir uma skill experimental e decidir se ela fica |
| A cada três meses | `/skill-doctor`: reescrever ou remover o que não dispara |
