# fast-fix — instala as skills para Claude Code, Codex e Antigravity (Windows)
# Uso: powershell -ExecutionPolicy Bypass -File .\install.ps1

$ErrorActionPreference = 'Stop'

$src = Join-Path $PSScriptRoot '.agents\skills'
if (-not (Test-Path $src)) {
    Write-Error 'Pasta .agents\skills não encontrada ao lado deste script.'
    exit 1
}

$dests = @(
    (Join-Path $HOME '.claude\skills'),          # Claude Code
    (Join-Path $HOME '.agents\skills'),          # Codex
    (Join-Path $HOME '.gemini\config\skills')    # Antigravity
)

foreach ($dest in $dests) {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Get-ChildItem $src -Directory -Filter 'fast-fix*' | ForEach-Object {
        $target = Join-Path $dest $_.Name
        if (Test-Path $target) { Remove-Item $target -Recurse -Force }
        Copy-Item $_.FullName $target -Recurse
    }
    Write-Host "Instalado em $dest"
}

foreach ($sub in 'logs', 'backup', 'relatorios') {
    New-Item -ItemType Directory -Force -Path (Join-Path $HOME "fast-fix\$sub") | Out-Null
}

Write-Host ''
Write-Host 'Pronto. Reinicie o agente e chame:'
Write-Host '  Claude Code e Antigravity: /fast-fix'
Write-Host '  Codex: $fast-fix'
