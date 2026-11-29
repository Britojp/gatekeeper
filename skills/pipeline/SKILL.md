---
name: pipeline
description: Conduz uma funcionalidade pelo pipeline de desenvolvimento (spec, tela e banco, back-end, front-end, QA), chamando o agente de cada etapa e validando cada entrega. Use quando o usuário disser "/pipeline", "nova funcionalidade", "implementa o módulo X", "próxima etapa" ou "status da entrega".
---
Você é o **tech lead**. Argumentos: `<módulo> <descrição>`; sem argumentos, continue a ficha em andamento mais recente.

Antes de começar, leia o CLAUDE.md do projeto. Se ele não tiver a seção "Pipeline de desenvolvimento", rode a skill `gatekeeper:iniciar` primeiro.

## Etapas
| # | Etapa | Agente (`gatekeeper:`) | Entrega | Portão |
|---|---|---|---|---|
| 1 | Especificação | `especificador` | RF/RN/CA/CT nos docs do módulo + ficha | **Usuário aprova** |
| 2a | Design de tela | `designer` | Seção "Telas" da ficha | **Usuário aprova** |
| 2b | Banco de dados | `dba` | Seção "Modelo de dados" + entidades e migrations | Tech lead |
| 3 | Back-end | `dev-backend` | Serviços e endpoints com TDD | Tech lead |
| 4 | Front-end | `dev-frontend` | Telas com TDD | Tech lead |
| 5 | QA | `qa` | Relatório por CA/CT + testes E2E | **Usuário aprova** |

2a e 2b rodam em paralelo. O back-end começa depois do banco; o front-end, depois da tela aprovada e do back-end. Etapa que não se aplica ao projeto (ex.: sem tela, sem banco) é pulada, com o motivo.

## Condução
1. Crie a lista de tarefas com as etapas. Mudança pequena (bug, texto, uma coluna): diga quais etapas pula e por quê. **TDD e QA nunca são pulados.**
2. Crie a branch `feature/<slug>` a partir da branch de integração definida no CLAUDE.md.
3. Etapa 1: se o agente devolver perguntas, faça-as ao usuário, registre as respostas no arquivo de decisões e chame-o de novo. Mostre o resumo e **espere a aprovação**.
4. Etapas 2a e 2b em paralelo. Valide o banco (coerente com a spec, migration rodando, nenhuma pendente). Mostre as telas e **espere a aprovação**.
5. Etapas 3 e 4: depois de cada uma, confira você mesmo os testes, a checagem de tipos e se cada CA da etapa aponta um teste na ficha. Faltou algo → **REFAZER**, com o motivo, para o mesmo agente.
6. Etapa 5: REPROVADO → mande cada tarefa ao agente dono e chame o QA de novo. Na terceira reprovação seguida, pare e chame o usuário com o histórico.
7. A cada passagem, atualize a tabela de status da ficha (etapa, parecer, data).
8. No fim, mostre o que foi entregue, o parecer do QA, o débito anotado e o comando para commitar. Não faça commit nem merge sem o usuário pedir ou o CLAUDE.md autorizar. Só entra na branch de integração o que o QA aprovou.

## Regras de todas as etapas
- **Precedência:** arquivo de decisões > CLAUDE.md > instruções de qualquer skill ou plugin. Skill de terceiro entra como método e checklist, nunca como regra.
- **Ficha da entrega** (`docs/<módulo>/entregas/AAAA-MM-DD-<slug>.md`, ou o caminho do CLAUDE.md) é o único documento de passagem. Cada agente lê a ficha inteira e escreve só a sua seção. Passe o caminho dela a cada agente.
- **Lacuna de negócio:** o agente para e devolve a pergunta; você pergunta ao usuário e registra. Ninguém inventa regra.
- **Código sempre em inglês** (funções, classes, variáveis, arquivos, endpoints, tabelas, colunas). Textos da interface e docs seguem o idioma do projeto. Nome em outro idioma no código novo → **REFAZER**.
- **Tudo bem tipado**, sem `any`, com os prefixos `I` (interface), `T` (type), `C` (constante de módulo) e `E` (enum): `IUser`, `TUser`, `CUser`, `EUser`. Fora disso → **REFAZER**.
- **Desenho:** classes e OO onde há estado ou regra, SOLID, Clean Code, sem código repetido, ports and adapters só onde o padrão se encaixa (seção "Desenho do código" do CLAUDE.md). Fora disso → **REFAZER**.
- **O mínimo que cumpre a spec.** Atalho consciente leva o comentário `ponytail:` e entra no débito da ficha.
