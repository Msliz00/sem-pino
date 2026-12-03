# Contexto do projeto (sem-pino)

Dono: 00BABY (Bekas). Idioma: sempre português do Brasil, tom direto.

## O que tem neste repositório
- **App Next.js "painel-experts"** (`src/`, `supabase/`, `package.json`): app em produção na Vercel (projeto `experts-painel`, publicado a partir da `main`). **Não mexer nele sem pedido explícito** — tem Supabase, APIs de upload e sync com Google Sheets.
- **MS COMPANY · Action Forte** (`docs/igaming/`, antes chamado Glassy): painel atual da operação de iGaming. HTML único (`index.html`) + dados (`dados.js`, `window.IG`). Foco do trabalho agora.
- Legados em `docs/` (não reintroduzir sem pedido): `painel-central-experts.html` + `painel-dados.js` (Garimpo/desapego), `bingobet_junho_2026_scroll.html`, `painel-preview-v8.html`.

## MS COMPANY (docs/igaming)
- Visual estilo console (referência: tela inicial do PS5, sem logos/símbolos da Sony): barra superior com abas **Métricas | Campanhas | Filtro de base**, relógio e avatar (menu com Sair); fundo 3D em canvas (ondas em perspectiva douradas → azuis + partículas; cai para menos detalhe em aparelho lento e fica parado com movimento reduzido); cartões inclinam com o mouse.
- Páginas: **Métricas** = fileira de 10 blocos (Resultado, ROI, Investimento, NGR, Depósitos, Cliques, Registros, FTD, CPA, Custo/FTD); o selecionado cresce e o painel de destaque abaixo mostra valor, variação e gráfico grande de colunas por dia (setas do teclado navegam). **Campanhas** = cadastradas + ranking + tabela ordenável + detalhe lateral.
- Filtros numa linha: 7/14/30 dias, Tudo, Personalizado, Canal (Geral, SMS, E-mail, Live, Hacker). Sem filtro de status (removido a pedido).
- Visual preto e dourado com luzes azuis (`--blue`). Cores de dado validadas para daltonismo sobre `#141310`: ouro `#b38a26` (NGR/lucro), azul `#5b8fd9` (investimento), carmim `#c93d5c` (prejuízo). Texto de variação: `#2fb85a` / `#e5636f`.
- Marca no topo do script: `const MARCA = { nome: "MS COMPANY", sub: "Action Forte" }`. Logo: selo hexagonal dourado com monograma MS e borda azul (`const MARK` no script; arquivos `docs/igaming/logo-ms-company.svg` e `.png`). O e-mail interno do login continua `@glassy.app.invalid` (não mudar, as contas dependem dele).
- **Dados são de EXEMPLO.** Regerar: `python3 scripts/gerar_dados_glassy.py docs/igaming/dados.js` (seed fixo, reproduzível). Formato por campanha/dia: `[investimento, impressões, cliques, registros, FTD, depósitos, NGR]`.
- Login: **Supabase Auth** no projeto `experts-painel` (`SB_URL`/`SB_KEY` publicável no topo do script). Usuário vira e-mail interno: `bekas` → `bekas@glassy.app.invalid`. Só entra quem está em `public.glassy_membros`. **Nunca gravar senha, telefone ou e-mail em texto no repositório** (é público).
- Página Campanhas: cartão "Campanhas cadastradas" + botão **Adicionar campanha** (nome, canal + público, início/fim, status, arquivo da base). Grava em `public.glassy_campanhas`; o arquivo vai para o bucket **privado** `glassy-bases` (lista de contatos = dado pessoal, LGPD: o painel mostra só nome do arquivo e quantidade de contatos).
- Página **Filtro de base** (CRM das casas GOL e FRESCO): lista "Campanhas feitas" (filtros casa/disparo/base filtrada, encerrar/reativar), cartão "Consultar base" (diz se a base já foi usada e se está filtrada, pela impressão digital SHA-256 dos contatos, e quantos contatos já estão em ações ativas) e **Adicionar campanha** (responsáveis Bekas/Lipe/Brunão, nome, casa GOL/FRESCO, tipo SMS/Ligação/WhatsApp, **copy** obrigatória com contador de caracteres e de SMS, data, base CSV/XLSX; na lista, botão "Ver copy"). Opção **Segmentar base**: envia métricas de cada OP (GOL/FRESCO), cruza com as bases das ações ativas e com os eventos das métricas, marca o que sai e salva a base filtrada. Métricas são lidas só no navegador; no banco fica só o resumo (`filtro` jsonb). Tabela `public.glassy_disparos`, arquivos em `glassy-bases/disparos/`.
- Contato é casado por telefone (DDD + 8 últimos dígitos, ignora 55 e o 9), e-mail, CPF ou ID, detectados pelo título da coluna ou pelo conteúdo.
- Banco: migrations `007_glassy_campanhas.sql`, `008_glassy_disparos.sql` e `009_glassy_disparos_copy.sql` **aplicadas** no projeto `experts-painel` (tabelas `glassy_*`, RLS por membro, bucket). Isolado do app dos experts — não alterar tabelas dele. O projeto Supabase pausa por inatividade (plano grátis): se o login parar, reativar em Restore project.
- Conta atual: usuário `Bekas00` (e-mail interno `bekas00@glassy.app.invalid`), membro em `glassy_membros`. Novas contas: criar em Authentication → Users (Auto Confirm) e inserir em `glassy_membros`.
- A página do claude.ai (artifact) não alcança o Supabase (CSP); o Glassy com login/cadastro roda no GitHub Pages e na Vercel.

## Fluxo de entrega
- Branch de trabalho: `claude/bingobet-instagram-report-june-sh9zlp` (o GitHub Pages publica desta branch, pasta `/docs`).
- PR #1 leva `docs/` para a `main` para um projeto Vercel **separado** (`glassy-action-forte`, Root Directory `docs/igaming`, Framework "Other"). Nunca usar o projeto `experts-painel` para o Glassy.
- Cuidado com nomes de classe CSS repetidos: `.tb` é a tabela e `.mbar` já quebrou barras antes. A barra superior se chama `.topbar`.
- Antes de entregar: testar login, as três páginas, filtros, sem rolagem lateral em 1440px e 375px, sem erros no console. Depois: commit, push e mandar o link.
