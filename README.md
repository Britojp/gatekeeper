# gatekeeper

Pipeline com portões: spec → tela e banco → back-end → front-end → QA, com TDD obrigatório.

## Instalar
```
claude plugin marketplace add Britojp/gatekeeper
claude plugin install gatekeeper@britojp
```
## Usar num projeto
1. `/gatekeeper:iniciar` (escreve as regras no CLAUDE.md e ativa os plugins de apoio)
2. `/gatekeeper:pipeline <módulo> <descrição>`

## Plugins de apoio
agent-skills, postgres-best-practices, database-design, pr-review-toolkit e qa-skills. Opcional: ponytail.

`skills/frontend-design-ui-ux` é cópia de `ulpi-io/skills`, sem arquivo de licença: não torne este repositório público com ela.
