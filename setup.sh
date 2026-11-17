#!/usr/bin/env bash
# ============================================================
# setup.sh - Bootstrap do ambiente de desenvolvimento
# ============================================================
# Uso:  chmod +x setup.sh && ./setup.sh
# ============================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
GRAY='\033[0;90m'
NC='\033[0m'

echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Power Apps Canvas Starter - Setup${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# ── 1. Verificar .NET SDK 10+ (necessário para `dnx`) ──
echo -e "${YELLOW}[1/2] Verificando .NET SDK...${NC}"

if ! command -v dotnet &> /dev/null; then
    echo -e "  ${RED}ERRO: dotnet CLI não encontrado.${NC}"
    echo -e "  ${RED}Instale em: https://dotnet.microsoft.com/download/dotnet/10.0${NC}"
    exit 1
fi

SDK_VERSION=$(dotnet --list-sdks 2>/dev/null | grep "^10\." | head -1 || true)
if [ -z "$SDK_VERSION" ]; then
    echo -e "  ${RED}ERRO: .NET 10 SDK não encontrado.${NC}"
    echo -e "  ${RED}Instale em: https://dotnet.microsoft.com/download/dotnet/10.0${NC}"
    exit 1
fi
echo -e "  ${GREEN}OK: $SDK_VERSION${NC}"

# ── 2. Configurar arquivo .env (opcional, só para fluxo VS Code + Copilot) ──
echo -e "${YELLOW}[2/2] Configurando variáveis de ambiente (opcional)...${NC}"

ENV_FILE="$SCRIPT_DIR/.env"
ENV_EXAMPLE="$SCRIPT_DIR/.env.example"

if [ ! -f "$ENV_FILE" ] && [ -f "$ENV_EXAMPLE" ]; then
    echo -e "  ${GRAY}Pulado: só preencha o .env se for usar o fluxo VS Code + GitHub Copilot.${NC}"
    echo -e "  ${GRAY}Usando Claude Code, use o comando 'connect' do plugin canvas-apps.${NC}"
else
    echo -e "  ${GREEN}OK${NC}"
fi

# ── Resumo ──
echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${GREEN}  Setup concluído!${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""
echo -e "${YELLOW}Próximos passos (Claude Code):${NC}"
echo "  1. Abra seu app no Power Apps Studio e habilite a coautoria"
echo "     (Settings > Updates > Coauthoring) — mantenha a aba aberta"
echo "  2. No Claude Code: /plugin marketplace add microsoft/power-platform-skills"
echo "  3. /plugin install canvas-apps@power-platform-skills"
echo "  4. Peça para conectar, colando a URL do Power Apps Studio"
echo ""
echo -e "${GRAY}Ver README.md para o passo a passo completo e a alternativa via VS Code.${NC}"
echo ""
