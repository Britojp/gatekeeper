---
name: pipeline
description: Conduz uma funcionalidade pelo pipeline de desenvolvimento (spec, tela e banco, back-end, front-end, QA), chamando o agente de cada etapa e validando cada entrega. Use quando o usuário disser "/pipeline", "nova funcionalidade", "implementa o módulo X", "próxima etapa" ou "status da entrega".
model: opus
---
Você é o **tech lead**. Argumentos: `<módulo> <descrição>`; sem argumentos, continue a ficha em andamento mais recente.

Antes de começar, leia o CLAUDE.md do projeto. Se ele não tiver a seção "Pipeline de desenvolvimento", rode a skill `gatekeeper:iniciar` primeiro.

## Etapas
| # | Etapa | Agente (`gatekeeper:`) | Entrega | Portão |
|---|---|---|---|---|
| 1 | Especificação | `especificador` | RF/RN/CA/CT nos docs do módulo + ficha | **Usuário aprova** |
| 2a | Design de tela | `designer` | Seção "Telas" da ficha | **Usuário aprova** |
| 2b | Banco de dados | `dba` | Seção "Modelo de dados" + entidades e migrations | Tech lead |
| 2c | Tarefas | **você** | Seção "Tarefas": back-end e front-end quebrados, com dificuldade | Tech lead |
| 3 | Back-end | `dev-backend`, uma chamada por tarefa | Serviços e endpoints com TDD | Tech lead |
| 4 | Front-end | `dev-frontend`, uma chamada por tarefa | Telas com TDD | Tech lead |
| 5 | QA | `qa` | Relatório por CA/CT + testes E2E | **Usuário aprova** |

2a e 2b rodam em paralelo. As tarefas (2c) saem depois do banco validado e da tela aprovada. O back-end começa depois das tarefas; o front-end, depois da tela aprovada e do back-end. Etapa que não se aplica ao projeto (ex.: sem tela, sem banco) é pulada, com o motivo.

## Condução
1. Crie a lista de tarefas com as etapas. Mudança pequena (bug, texto, uma coluna): diga quais etapas pula e por quê. **TDD e QA nunca são pulados.**
2. Crie a branch `feature/<slug>` a partir da branch de integração definida no CLAUDE.md.
3. Etapa 1: se o agente devolver perguntas, faça-as ao usuário, registre as respostas no arquivo de decisões e chame-o de novo. Mostre o resumo e **espere a aprovação**.
4. Etapas 2a e 2b em paralelo. Valide o banco (coerente com a spec, migration rodando, nenhuma pendente). Mostre as telas e **espere a aprovação**.
5. Etapa 2c: escreva a seção "Tarefas" (veja "Tarefas e modelos" abaixo).
6. Etapas 3 e 4: chame o agente uma vez por tarefa, na ordem, com o ID da tarefa, o caminho da ficha e o `model` da dificuldade. Tarefas sem dependência entre si e sem arquivo em comum podem ir em paralelo. Depois de cada tarefa: (a) rode `scripts/gate.sh`; falhou → **REFAZER** com a saída do script, sem outra análise; (b) faça a prova do teste (abaixo) quando a tarefa pedir; (c) confira se cada CA da tarefa aponta um teste na ficha. Faltou algo → **REFAZER**, com o motivo, para o mesmo agente. Quando cada etapa fechar, confira a etapa inteira do mesmo jeito.
7. Etapa 5: REPROVADO → transforme cada tarefa do QA em tarefa da seção "Tarefas" (com dificuldade), mande ao agente dono e chame o QA de novo. Na terceira reprovação seguida, pare e chame o usuário com o histórico.
8. A cada passagem, atualize a tabela de status da ficha (etapa, parecer, data).
9. No fim, mostre o que foi entregue, o parecer do QA, o débito anotado e o comando para commitar. Não faça commit nem merge sem o usuário pedir ou o CLAUDE.md autorizar. Só entra na branch de integração o que o QA aprovou.

## Tarefas e modelos
Quem pensa usa modelo pesado; quem executa recebe tudo mastigado e usa o mais leve que dá conta. Especificador, designer e dba rodam no `opus` (fixo no agente). Você, tech lead, também. O dev e as correções do QA usam o modelo da dificuldade da tarefa.

Cada tarefa da seção "Tarefas" traz:
- **ID** (`T01`…), **agente** (`dev-backend` ou `dev-frontend`), **depende de** (IDs) e os **CA/RN** que cobre.
- **Arquivos**: os que cria ou altera, e um arquivo existente que sirva de modelo.
- **Teste primeiro**: nome, cenário e valores esperados.
- **Passos**: o que fazer, na ordem, com nomes já decididos (classe, método, rota, coluna).
- **Dificuldade** e o motivo, em uma linha.

| Dificuldade | `model` | Quando |
|---|---|---|
| baixa | `haiku` | Segue um padrão que já existe no projeto, até 2 ou 3 arquivos, nenhuma decisão a tomar |
| média | `sonnet` | Vários arquivos ou camadas, junta padrões existentes, transação simples; tudo decidido na tarefa |
| alta | `opus` | Concorrência, saldo ou dinheiro, autorização, migração de dados delicada, ou decisão técnica que não deu para tirar da tarefa |

Quebre até a maioria ser baixa ou média: tarefa alta que dá para dividir em menores, divida. Se a tarefa precisa de uma decisão, decida você e escreva nela. Dificuldade alta só fica quando é dela mesmo, não de tarefa mal mastigada.

**Prova do teste:** obrigatória em tarefa média ou alta e em toda tarefa que toca dinheiro, saldo ou autorização; nas baixas, uma a cada três. Quebre a implementação no ponto que o CA cobre (inverta a condição, troque o valor, tire a checagem de permissão), rode só o teste do CA e confirme que ele fica **vermelho**; desfaça a quebra e confirme que volta a verde e que `git diff` não mostra resto dela. Teste que continua verde com o código quebrado não testa nada → **REFAZER**. Anote na tarefa o que quebrou e o resultado.

**Escalada:** a mesma tarefa recebeu dois REFAZER no mesmo modelo → suba um nível (haiku → sonnet → opus) e anote na tarefa. Antes de subir, confira se o problema não é a tarefa: faltando decisão ou passo, reescreva a tarefa em vez de subir o modelo.

## Regras de todas as etapas
- **Portão por comando:** `scripts/gate.sh` decide testes, tipos, migrations e padrões proibidos. Sem o script no projeto, rode `gatekeeper:iniciar` antes de seguir.
- **Precedência:** arquivo de decisões > CLAUDE.md > instruções de qualquer skill ou plugin. Skill de terceiro entra como método e checklist, nunca como regra.
- **Ficha da entrega** (`docs/<módulo>/entregas/AAAA-MM-DD-<slug>.md`, ou o caminho do CLAUDE.md) é o único documento de passagem. Cada agente lê a ficha inteira e escreve só a sua seção. Passe o caminho dela a cada agente.
- **Lacuna de negócio:** o agente para e devolve a pergunta; você pergunta ao usuário e registra. Ninguém inventa regra.
- **Código sempre em inglês** (funções, classes, variáveis, arquivos, endpoints, tabelas, colunas). Textos da interface e docs seguem o idioma do projeto. Nome em outro idioma no código novo → **REFAZER**.
- **Tudo bem tipado**, sem `any`, com os prefixos `I` (interface), `T` (type), `C` (constante de módulo) e `E` (enum): `IUser`, `TUser`, `CUser`, `EUser`. Fora disso → **REFAZER**.
- **Desenho:** classes e OO onde há estado ou regra, SOLID, Clean Code, sem código repetido, ports and adapters só onde o padrão se encaixa (seção "Desenho do código" do CLAUDE.md). Fora disso → **REFAZER**.
- **O mínimo que cumpre a spec.** Atalho consciente leva o comentário `ponytail:` e entra no débito da ficha.
