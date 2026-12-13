# <Projeto> — regras de implementação
Valem para qualquer pessoa ou agente.

## Fontes de verdade
1. `<docs/decisoes.md>`: decisões de produto e stack. Prevalecem sobre tudo.
2. `<docs/problemas.md>`: defeitos conhecidos; toda regra corrigida ganha teste com o ID.
3. `<docs/modulos/<módulo>/>`: RF, RN, CA, CT.
4. <sistema antigo, se houver: só consulta, para entender a intenção>
Lacuna ou contradição → perguntar ao usuário e registrar a decisão. Não inventar regra de negócio.
**Precedência:** decisões > este CLAUDE.md > skills e plugins.

## Pipeline de desenvolvimento
Toda funcionalidade nova passa por `/gatekeeper:pipeline <módulo> <descrição>`. Ficha da entrega: `<caminho>/entregas/AAAA-MM-DD-<slug>.md`.
Git: `feature/<slug>` sai da `<develop>` e só volta com QA APROVADO. Nunca mesclar na `<main>` sem pedido.

## Stack
<stack>

## Tipagem
- Tudo tipado: parâmetros, retornos de função, props, respostas da API e estado. `strict` ligado; sem `any`, `@ts-ignore` ou `as` para calar erro (dado de fora entra como `unknown` e é validado).
- Prefixo por espécie, em PascalCase: interface `IUser`, type `TUser`, constante `CUser`, enum `EUser`.
- `C` vale para constante de módulo (valor fixo compartilhado, ex.: `CUserRoles`), não para `const` local. Classes, funções e componentes não levam prefixo.

## Desenho do código
- **Classes e orientação a objeto onde há estado, regra de negócio ou variação de comportamento** (serviços, entidades, adapters). Função pura e componente de tela continuam funções: não criar classe só por criar.
- **SOLID:** uma responsabilidade por classe; estender sem reescrever; subtipo substitui o pai; interfaces pequenas; depender de abstração, injetada pelo construtor.
- **Ports and adapters onde o padrão se encaixa:** fronteira externa (API de terceiro, e-mail, arquivos, fila, pagamento) ou mais de uma implementação real. A porta é uma interface do domínio (`IEmailSender`); o adapter implementa (`SmtpEmailSender`); o domínio não importa a lib. CRUD simples sobre o banco não ganha porta.
- **Clean Code:** nomes que dizem a intenção, funções curtas que fazem uma coisa, retorno cedo, sem número mágico, sem código morto; comentário explica o porquê.
- **Não repetir código:** antes de criar, procure; serve a dois módulos → mova para `shared/` e atualize os dois usos.

## TDD obrigatório
- Vermelho, verde, refatora. Bug: primeiro o teste que o reproduz.
- Cálculo: unitário com valores feitos à mão e comentados. Endpoint: integração com permissão (401/403), validação (400) e caminho feliz. Tela: comportamento, não implementação.
- Nada entregue com teste falhando, `skip` ou `only`. Teste nunca depende de rede.
- Testes na pasta `tests/` do módulo; E2E em `<pasta e2e>`, com o ID do CA no nome.

## Estrutura
- Organizada por módulo; o que serve a dois vai para `shared/`. Um módulo usa outro só pelo serviço exportado.

## Telas
- Lista + cadastro em telas próprias (a mesma para criar e editar). Cadastro nunca é modal; diálogo só para confirmação curta.
- Listagens com paginação, busca, ordenação e filtros no servidor (`{ items, total, page, pageSize }`); parâmetro desconhecido → 400.
- Design system: catálogo vivo em `<rota>`, só tokens (sem hex solto), tema claro e escuro se houver. Dado do servidor no `<cache de dados>`.

## Banco e dados
- Esquema muda só por migration, que também migra os dados existentes.
- Exclusão lógica (`deleted_at`); em uso → 409; nome único ignora excluídos.
- Dinheiro em centavos inteiros, nunca float. Datas de negócio `AAAA-MM-DD` no fuso `<fuso>`.
- Escrita multi-tabela em transação; saldo com update atômico.
- Autorização no servidor; a tela só esconde.

## Idioma
- **Código sempre em inglês:** funções, classes, variáveis, tipos, arquivos, endpoints, campos da API, tabelas, colunas, índices e migrations.
- Textos da interface em <idioma da interface>. Documentos, specs e decisões em <idioma dos docs>.
- Termo de negócio sem tradução óbvia: registre o par no glossário (`<docs/glossario.md>`) e use sempre o mesmo nome.

## Comandos
<infra, dev, testes, tipos, e2e, migrations>
- Portão: `scripts/gate.sh` (testes, tipos, migrations pendentes e `skip`/`only`/`any`/`ts-ignore` nos arquivos tocados). Só passa com saída 0.

## Antes de considerar pronto
1. `scripts/gate.sh` passa (testes, tipos, migrations, padrões).
2. Testes que mordem: o teste do CA falha quando a implementação é quebrada.
3. Decisões novas registradas.
4. E2E verde, todo CA/CT coberto e QA **APROVADO** na ficha.
