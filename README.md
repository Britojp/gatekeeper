# gatekeeper

Plugin do Claude Code que conduz uma funcionalidade por um pipeline com portões: especificação, tela e banco, back-end, front-end e QA, com TDD obrigatório. Nada avança sem parecer.

## Instalar
```
claude plugin marketplace add Britojp/gatekeeper
claude plugin install gatekeeper@britojp
```

## Usar num projeto
1. `/gatekeeper:iniciar`: escreve as regras no CLAUDE.md e ativa os plugins de apoio (uma vez por projeto).
2. `/gatekeeper:pipeline <módulo> <descrição>`: conduz uma funcionalidade. Sem argumentos, retoma a entrega em andamento.

## Arquitetura

### Camadas
| Camada | Onde | Papel |
|---|---|---|
| Orquestração | `skills/pipeline` | A sessão principal vira **tech lead**: abre etapas, chama agentes, dá parecer, fala com o usuário |
| Execução | `agents/` | Um subagente por papel, cada um com contexto próprio e só a sua tarefa |
| Método | skills de apoio (preload no agente) | Como fazer: spec, TDD, modelagem, revisão, Playwright |
| Regras | `CLAUDE.md` do projeto | O que vale no projeto: stack, padrões, comandos |
| Memória | ficha da entrega + arquivo de decisões | Passagem entre etapas e entre sessões |

Os agentes não conversam entre si: tudo passa pelo tech lead e pela ficha.

### Fluxo
```mermaid
flowchart TD
    P[Pedido] --> S[1. especificador]
    S --> G1{Usuário aprova}
    G1 -->|ajustes| S
    G1 --> D[2a. designer]
    G1 --> B[2b. dba]
    D --> G2{Usuário aprova}
    G2 -->|ajustes| D
    B --> G3{Tech lead}
    G3 -->|REFAZER| B
    G3 --> T[2c. tarefas com dificuldade]
    G2 --> T
    T --> BE[3. dev-backend]
    BE --> G4{Tech lead}
    G4 -->|REFAZER| BE
    G4 --> FE[4. dev-frontend]
    FE --> G5{Tech lead}
    G5 -->|REFAZER| FE
    G5 --> QA[5. qa]
    QA -->|REPROVADO: tarefa volta ao agente dono| G6{Tech lead}
    G6 --> QA
    QA -->|APROVADO| G7{Usuário aprova}
    G7 --> F[Entrega]
```

### Etapas
| # | Agente | Modelo | Skills pré-carregadas | Lê | Entrega | Portão |
|---|---|---|---|---|---|---|
| 1 | `especificador` | opus | `agent-skills:spec-driven-development` | decisões, defeitos, docs do módulo, sistema antigo | RF/RN/CA/CT + ficha | Usuário |
| 2a | `designer` | opus | `gatekeeper:frontend-design-ui-ux` | ficha, catálogo de componentes, telas parecidas | Seção "Telas" (sem código) | Usuário |
| 2b | `dba` | opus | `postgres-best-practices`, `database-design:postgresql-table-design` | ficha, entidades | Seção "Modelo de dados", entidades, migrations | Tech lead |
| 2c | tech lead | opus | — | ficha inteira, código existente | Seção "Tarefas" com dificuldade | Tech lead |
| 3 | `dev-backend` | da tarefa | `test-driven-development`, `incremental-implementation` | ficha inteira | Serviços e endpoints com TDD | Tech lead |
| 4 | `dev-frontend` | da tarefa | `frontend-ui-engineering`, `code-review-and-quality` | seções "Telas" e "Back-end" | Telas com TDD | Tech lead |
| 5 | `qa` | sonnet | `qa-skills:playwright-runner`, `qa-skills:use-profiles` | CA/CT da ficha, app rodando, diff | Relatório por CA/CT e testes E2E | Usuário |

### Modelos
Quem pensa usa modelo pesado; quem executa recebe a tarefa mastigada e usa o mais leve que dá conta. O tech lead quebra o back-end e o front-end em tarefas (arquivos, teste primeiro, passos, nomes decididos) e dá a cada uma uma dificuldade: **baixa → haiku**, **média → sonnet**, **alta → opus**. Ele passa o modelo ao chamar o dev e tenta quebrar até quase tudo ser baixa ou média. Dois REFAZER na mesma tarefa sobem um nível, depois de conferir se o que falta não é a própria tarefa. Critérios em `skills/pipeline/SKILL.md`, seção "Tarefas e modelos".

### Portões objetivos
- **`scripts/gate.sh`** (gerado pelo `iniciar` no projeto, a partir de `skills/iniciar/references/gate.sh`): roda testes, tipos e migrations pendentes e procura `skip`/`only`, `any` e `ts-ignore` nos arquivos tocados. Saída 0 ou nada passa. O dev roda antes de entregar; o tech lead, depois de cada tarefa; o QA, no início.
- **Prova do teste:** o tech lead quebra a implementação no ponto do CA e confirma que o teste fica vermelho. Obrigatória em tarefa média, alta, e em dinheiro ou autorização; nas baixas, uma a cada três. Teste que não morde → REFAZER.

### Regras de condução
- 2a e 2b rodam em paralelo. As tarefas saem depois do banco validado e da tela aprovada; o back-end começa depois delas; o front-end, depois da tela aprovada e do back-end.
- Mudança pequena pode pular etapas, com o motivo dito. TDD e QA nunca.
- Três reprovações seguidas no QA: o pipeline para e chama o usuário.
- Lacuna de negócio: o agente para e devolve a pergunta. A resposta vai para o arquivo de decisões.
- O QA não corrige código de produção; só escreve testes E2E.
- Não há commit nem merge sem pedido do usuário ou autorização do CLAUDE.md.

### Precedência
`decisões` > `CLAUDE.md` > skills e plugins. Skill de terceiro é método e checklist, nunca regra.

### Ficha da entrega
`docs/<módulo>/entregas/AAAA-MM-DD-<slug>.md` (ou o caminho definido no CLAUDE.md). Cada agente lê inteira e escreve só a sua seção.

| Seção | Quem escreve |
|---|---|
| Objetivo, Fora do escopo, IDs cobertos | especificador |
| Telas | designer |
| Modelo de dados | dba |
| Tarefas | tech lead |
| Back-end | dev-backend |
| Front-end | dev-frontend |
| QA | qa |
| Débito | quem encontrar |
| Status por etapa | tech lead |

### O `iniciar`
Um plugin não leva `CLAUDE.md` junto. Por isso o `iniciar` lê o projeto, preenche o modelo `references/regras.md` com o que ele usa de verdade, pede aprovação, grava no `CLAUDE.md`, cria o arquivo de decisões e, com o seu sim, mescla `references/settings.json` em `.claude/settings.json`.

## Padrões de código
- **Inglês** em todo o código, endpoints, tabelas e colunas; tela e documentos no idioma do projeto.
- **Tipagem estrita**, sem `any`; prefixos `IUser` (interface), `TUser` (type), `CUser` (constante de módulo), `EUser` (enum).
- **OO** onde há estado ou regra; **SOLID**; **Clean Code**; sem código repetido.
- **Ports and adapters** nas fronteiras externas ou quando há mais de uma implementação.
- **TDD** obrigatório; exclusão lógica; dinheiro em centavos; autorização no servidor.

O modelo completo está em [`skills/iniciar/references/regras.md`](skills/iniciar/references/regras.md).

## Estrutura
```
gatekeeper/
├── .claude-plugin/
│   ├── plugin.json          # nome e versão do plugin
│   └── marketplace.json     # o repositório é o próprio marketplace (britojp)
├── agents/                  # um arquivo por papel
│   ├── especificador.md  designer.md      dba.md
│   └── dev-backend.md    dev-frontend.md  qa.md
└── skills/
    ├── pipeline/SKILL.md    # o tech lead
    ├── iniciar/             # preparo do projeto
    │   ├── SKILL.md
    │   └── references/      # regras.md, settings.json, gate.sh
    └── frontend-design-ui-ux/   # cópia de terceiro, usada pelo designer
```

## Dependências
Ativadas pelo `iniciar`, não pelo `plugin install`:

| Plugin | Marketplace |
|---|---|
| agent-skills | `addyosmani/agent-skills` |
| postgres-best-practices | `supabase/agent-skills` |
| database-design | `wshobson/agents` |
| pr-review-toolkit | oficial da Anthropic |
| qa-skills | `neonwatty/qa-skills` |

Opcional: ponytail (o mínimo que cumpre a spec).

## Como evoluir
| Mudar | Arquivo |
|---|---|
| Ordem, portões, condução, critérios de dificuldade | `skills/pipeline/SKILL.md` |
| Modelo fixo de um papel | `model:` em `agents/<papel>.md` |
| Comportamento de um papel | `agents/<papel>.md` |
| Padrão de código | `skills/iniciar/references/regras.md` (e o agente que cobra) |

Depois: suba `version` em `plugin.json`, rode `claude plugin validate .`, faça commit e push, e atualize com `claude plugin marketplace update britojp` e `claude plugin update gatekeeper@britojp`. Projeto já iniciado não recebe regra nova sozinho: rode o `iniciar` de novo.

## Licença
`skills/frontend-design-ui-ux` é cópia de `ulpi-io/skills`, sem arquivo de licença: não torne este repositório público com ela.
