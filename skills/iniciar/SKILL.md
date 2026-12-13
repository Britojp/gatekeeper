---
name: iniciar
description: Prepara um projeto para o gatekeeper, escrevendo as regras no CLAUDE.md e ativando os plugins de apoio. Use quando o usuário disser "inicia o pipeline neste projeto", "configura o pipeline" ou quando a skill pipeline não achar as regras no CLAUDE.md.
---
1. Leia o projeto: CLAUDE.md atual, manifestos (package.json etc.), pastas, testes, migrations e docs.
2. Parta de `references/regras.md`. Preencha cada `<…>` com o que o projeto realmente usa; o que não der para descobrir, pergunte. Remova o que não se aplica à stack (sem web, sem banco…). Não invente comando: rode ou confira antes de escrever.
3. Mostre o resultado e **espere aprovação**. Depois acrescente ao CLAUDE.md sem apagar regra existente; em conflito, pergunte. Projeto que já tem nomes em outro idioma: pergunte se o inglês vale só para código novo ou se haverá migração; não renomeie nada por conta própria.
4. Crie o arquivo de decisões, se não existir.
5. Crie `scripts/gate.sh` a partir de `references/gate.sh` (executável): troque cada `<…>` pelos comandos e extensões reais do projeto e ajuste o padrão `PAT` se a linguagem não for TypeScript. Rode-o na branch de integração e confirme que passa antes de seguir.
6. Mescle `references/settings.json` em `.claude/settings.json`, preservando o que já houver, só com o sim do usuário (instala plugins de terceiros).
