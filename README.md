# Power Apps Canvas Starter

Template para desenvolver **Power Apps Canvas Apps** via código, usando o **Canvas Authoring MCP Server** da Microsoft. As telas do app ficam representadas como arquivos `.pa.yaml` versionáveis em `src/`, e são editadas conversando com um assistente de IA (Claude Code ou GitHub Copilot) em vez de só no editor visual do Power Apps Studio.

Baseado na estrutura de [felipeneivadc/Demo-MCP-Power-Apps-Canvas](https://github.com/felipeneivadc/Demo-MCP-Power-Apps-Canvas), adaptado como template em branco para novas soluções e com o fluxo primário via Claude Code.

> Use **"Use this template"** no GitHub para começar uma nova solução a partir daqui, mantendo o `src/` vazio até conectar ao seu app.

## Estrutura do Projeto

```
├── .env.example         # Template de variáveis (só usado no fluxo VS Code/Copilot)
├── .gitignore            # Protege .env e .vscode/mcp.json
├── global.json           # Trava a versão mínima do .NET SDK (10.0, necessário p/ `dnx`)
├── setup.sh              # Bootstrap (Linux/macOS/Bash)
├── setup.ps1             # Bootstrap (Windows/PowerShell)
├── src/
│   ├── App.pa.yaml                    # Tema + tela inicial do app
│   ├── SolicitacoesScreen.pa.yaml     # Tela 1: Solicitações/Pedidos
│   ├── CriacaoDocumentoScreen.pa.yaml # Tela 2: Criação de Documentos (modelo Licitação)
│   ├── AssinarDocumentosScreen.pa.yaml# Tela 3: Assinar Documentos
│   ├── CRMScreen.pa.yaml              # Tela 4: CRM (histórico, observações)
│   └── ControleGeralScreen.pa.yaml    # Tela 5: Controle Geral (usuários, dashboard)
└── README.md
```

## App: Procuradoria Digital (assinatura de documentos)

Este starter já está customizado para um app de gestão e assinatura digital de
documentos para o setor de procuradoria de uma prefeitura. As 5 telas abaixo
formam a casca navegável inicial (sem fonte de dados conectada ainda — os
placeholders de listas/combos serão ligados a uma fonte real na próxima etapa):

1. **Solicitações/Pedidos** — atribuição de documentos a pessoas, modelos de
   documento (hoje só "Licitação") e solicitação de demanda pelos gestores.
2. **Criação de Documentos** — formulário padronizado (cabeçalho, descritivo,
   responsável pela assinatura, pessoas em cópia).
3. **Assinar Documentos** — lista de pendências, visualizador de documento e
   ação futura de posicionar a assinatura digital (estilo app gov).
4. **CRM** — documentos atribuídos/em cópia, histórico de aprovações e lead
   time, devolução ao solicitante com observação.
5. **Controle Geral** — gestão de usuários/níveis de acesso e dashboard de
   indicadores (tempo médio, volume por tipo, status, solicitantes).

Todas as telas compartilham a mesma barra de navegação superior.

## Pré-requisitos

| Requisito | Versão | Link |
|-----------|--------|------|
| .NET SDK | 10.0+ (traz `dnx`, usado para rodar o MCP server) | [Download](https://dotnet.microsoft.com/download/dotnet/10.0) |
| Power Apps | Acesso ao ambiente, com um Canvas App já criado | [Power Apps](https://make.powerapps.com) |
| Claude Code **ou** VS Code + GitHub Copilot | — | ver seções abaixo |

Rode o bootstrap para validar o .NET SDK:

```bash
chmod +x setup.sh && ./setup.sh
```
(Windows: `.\setup.ps1`)

## Fluxo principal: Claude Code

A Microsoft publica um plugin oficial do Claude Code que já empacota o MCP server, skills e agentes para Power Apps Canvas: [`microsoft/power-platform-skills`](https://github.com/microsoft/power-platform-skills/tree/main/plugins/canvas-apps).

### 1. Instalar o plugin

No chat do Claude Code:

```
/plugin marketplace add microsoft/power-platform-skills
/plugin install canvas-apps@power-platform-skills
```

### 2. Habilitar a coautoria no Power Apps

1. Abra seu app canvas no Power Apps Studio (`make.powerapps.com`)
2. Vá em **Settings → Updates → Coauthoring** e ative
3. Mantenha essa aba do navegador aberta durante todo o desenvolvimento

> A conexão depende dessa aba do Studio aberta e de um login interativo (via Azure Identity SDK) na primeira vez que conectar — nenhum token é salvo no disco.

### 3. Conectar

No chat, peça para conectar e cole a URL completa do Power Apps Studio (a mesma aba aberta no passo anterior):

```
https://make.powerapps.com/e/{ENVIRONMENT_ID}/canvas/?action=edit&app-id=%2Fproviders%2FMicrosoft.PowerApps%2Fapps%2F{APP_ID}
```

O plugin extrai os IDs e abre a sessão de coautoria (ferramenta `connect`).

### 4. Desenvolver

Peça em linguagem natural:
- "Liste os data sources conectados ao app"
- "Crie uma tela de listagem com filtros"
- "Adicione um campo de busca na gallery"

As mudanças são sincronizadas para os arquivos `src/*.pa.yaml` (ferramentas `sync_canvas` / `compile_canvas`), que ficam versionados neste repositório.

### Ferramentas MCP disponíveis

| Ferramenta | Descrição |
|-----------|-----------|
| `connect` | Conecta a um Canvas App e ambiente Power Platform específicos |
| `list_data_sources` | Lista as fontes de dados conectadas |
| `get_data_source_schema` | Retorna colunas e tipos de uma fonte de dados |
| `list_controls` | Lista controles disponíveis |
| `describe_control` | Detalha propriedades e variantes de um controle |
| `list_apis` | Lista conectores/APIs disponíveis na sessão |
| `describe_api` | Detalha operações de um conector |
| `compile_canvas` | Valida e aplica os arquivos `.pa.yaml` locais via serviço de autoria |
| `sync_canvas` | Baixa o estado atual do app, sobrescrevendo os `.pa.yaml` locais |
| `list_accounts` | Lista contas autenticadas no cache local |
| `remove_account` | Desconecta uma conta do cache local |

## Fluxo alternativo: VS Code + GitHub Copilot

Se preferir o editor visual com Copilot em vez do Claude Code:

1. Extraia os IDs da URL do Power Apps Studio e preencha o `.env` (copie de `.env.example`):

   | Variável | Como obter |
   |----------|-----------|
   | `CANVAS_ENVIRONMENT_ID` | Segmento entre `/e/` e `/canvas/` na URL |
   | `CANVAS_APP_ID` | Último segmento do parâmetro `app-id` (após URL decode) |
   | `CANVAS_CLUSTER_CATEGORY` | `prod` para `make.powerapps.com`; `test` para outros hosts |

2. Crie `.vscode/mcp.json` (gitignored — cada dev/solução gera o seu) referenciando as env vars com `${env:VARIABLE}` e apontando para o mesmo MCP server (`dnx Microsoft.PowerApps.CanvasAuthoring.McpServer --yes`).
3. No VS Code, abra `.vscode/mcp.json` e clique **Start** na entrada do servidor.
4. Use o chat do GitHub Copilot normalmente — as mudanças sincronizam para `src/*.pa.yaml` do mesmo jeito.

## Segurança

- IDs de ambiente e app **nunca são commitados** (`.env` e `.vscode/mcp.json` estão no `.gitignore`)
- Autenticação via **Azure Identity SDK** (sem tokens armazenados em texto no repo)
- O `.env.example` contém apenas placeholders para orientação

## Referências

- [Canvas Apps MCP Plugin (microsoft/power-platform-skills)](https://github.com/microsoft/power-platform-skills/tree/main/plugins/canvas-apps)
- [Documentação oficial de external tools para Canvas Apps](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/create-canvas-external-tools)
- [Power Fx Reference](https://learn.microsoft.com/en-us/power-platform/power-fx/overview)
- [Demo original (com app de exemplo "Solicitações de Viagem")](https://github.com/felipeneivadc/Demo-MCP-Power-Apps-Canvas)
