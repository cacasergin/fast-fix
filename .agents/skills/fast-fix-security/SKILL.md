---
name: fast-fix-security
description: Verifica a proteção básica e sinais de malware (antivírus, firewall, extensões de navegador, programas recentes desconhecidos, página inicial ou buscador trocados, proxy). Ativa proteções e roda varredura com confirmação; não apaga arquivos suspeitos. Use quando houver pop-ups, navegador estranho, lentidão sem explicação ou suspeita de vírus.
---

# Segurança

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: diagnóstico só leitura e confirmação antes de cada ação.

## Diagnóstico (somente leitura)

1. **Antivírus ativo e atualizado**
    - Windows: `Get-MpComputerStatus | Select AMServiceEnabled,RealTimeProtectionEnabled,AntivirusSignatureAge,QuickScanAge`. Se outro antivírus estiver instalado: `Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct`.
    - macOS: `spctl --status` (Gatekeeper). XProtect vem embutido.
    - Linux: não há antivírus padrão; verifique ClamAV com `clamscan --version`.
2. **Firewall**
    - Windows: `Get-NetFirewallProfile | Select Name,Enabled`
    - macOS: `/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate`
    - Linux: `sudo ufw status` ou `sudo firewall-cmd --state`
3. **Extensões de navegador**: leia o `manifest.json` de cada extensão e liste nome e permissões.
    - Chrome: Windows `%LOCALAPPDATA%\Google\Chrome\User Data\Default\Extensions`; macOS `~/Library/Application Support/Google/Chrome/Default/Extensions`; Linux `~/.config/google-chrome/Default/Extensions`
    - Edge: Windows `%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Extensions`; macOS `~/Library/Application Support/Microsoft Edge/Default/Extensions`
    - Firefox: arquivo `extensions.json` dentro da pasta de perfil
4. **Programas instalados nos últimos 30 dias** sem editor conhecido (veja a skill `fast-fix-apps` para o inventário).
5. **Sinais clássicos**: página inicial ou buscador trocados, proxy configurado (Windows `netsh winhttp show proxy` e `Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' | Select ProxyEnable,ProxyServer`; macOS `scutil --proxy`; Linux `env | grep -i proxy`), pop-ups.

## Interpretar

- Antivírus desligado ou assinaturas com mais de 7 dias: **crítico**.
- Firewall desligado: **crítico**.
- Dois antivírus ativos ao mesmo tempo: **importante** (conflitam e deixam o PC lento).
- Extensão pouco conhecida com permissão de "ler e alterar todos os dados dos sites" (`<all_urls>`): **importante**.
- Proxy ativo que o usuário não reconhece: **crítico**.

## Fase 2 — Ações (cada uma com confirmação)

- **Ativar proteção em tempo real** (Windows, admin): `Set-MpPreference -DisableRealtimeMonitoring $false`. Undo: só se o usuário insistir, com aviso de risco.
- **Atualizar assinaturas**: `Update-MpSignature` (`"reversible": false`).
- **Varredura rápida**: `Start-MpScan -ScanType QuickScan` (`"reversible": false`). macOS e Linux: `clamscan -r --bell -i ~` se ClamAV existir.
- **Ativar firewall**: Windows `Set-NetFirewallProfile -All -Enabled True`; macOS `sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on`; Linux `sudo ufw enable`.
- **Extensões e programas suspeitos**: só listar e explicar o risco. O usuário remove pelo navegador ou pela skill `fast-fix-apps`.
- **Nunca apague arquivos de malware na mão.** Deixe o antivírus colocar em quarentena.

## Registro de ações

Cada ação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl`.

Campos: `id`, `time`, `skill` (`fast-fix-security`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
