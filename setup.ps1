# ============================================================
# setup.ps1 - Bootstrap do ambiente de desenvolvimento
# ============================================================
# Uso:  .\setup.ps1
# ============================================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Power Apps Canvas Starter - Setup"
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ── 1. Verificar .NET SDK 10+ (necessário para `dnx`) ──
Write-Host "[1/2] Verificando .NET SDK..." -ForegroundColor Yellow

$dotnetVersion = $null
try {
    $sdks = dotnet --list-sdks 2>&1
    $dotnetVersion = ($sdks | Where-Object { $_ -match "^10\." } | Select-Object -First 1)
} catch {
    # dotnet não encontrado
}

if (-not $dotnetVersion) {
    Write-Host "  ERRO: .NET 10 SDK não encontrado." -ForegroundColor Red
    Write-Host "  Instale em: https://dotnet.microsoft.com/download/dotnet/10.0" -ForegroundColor Red
    Write-Host ""
    exit 1
}
Write-Host "  OK: $dotnetVersion" -ForegroundColor Green

# ── 2. Configurar arquivo .env (opcional, só para fluxo VS Code + Copilot) ──
Write-Host "[2/2] Configurando variaveis de ambiente (opcional)..." -ForegroundColor Yellow

$envFile = Join-Path $PSScriptRoot ".env"
$envExample = Join-Path $PSScriptRoot ".env.example"

if ((-not (Test-Path $envFile)) -and (Test-Path $envExample)) {
    Write-Host "  Pulado: so preencha o .env se for usar o fluxo VS Code + GitHub Copilot." -ForegroundColor DarkGray
    Write-Host "  Usando Claude Code, use o comando 'connect' do plugin canvas-apps." -ForegroundColor DarkGray
} else {
    Write-Host "  OK" -ForegroundColor Green
}

# ── Resumo ──
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Setup concluido!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Proximos passos (Claude Code):" -ForegroundColor Yellow
Write-Host "  1. Abra seu app no Power Apps Studio e habilite a coautoria"
Write-Host "     (Settings > Updates > Coauthoring) - mantenha a aba aberta"
Write-Host "  2. No Claude Code: /plugin marketplace add microsoft/power-platform-skills"
Write-Host "  3. /plugin install canvas-apps@power-platform-skills"
Write-Host "  4. Peca para conectar, colando a URL do Power Apps Studio"
Write-Host ""
Write-Host "Ver README.md para o passo a passo completo e a alternativa via VS Code." -ForegroundColor DarkGray
Write-Host ""
