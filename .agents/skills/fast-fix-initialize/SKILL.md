---
name: fast-fix-initialize
description: Lista e classifica programas e serviços que iniciam junto com o sistema e desativa os desnecessários de forma reversível. Use quando o computador demora para ligar, fica lento logo depois de ligar, ou o usuário quer saber o que abre sozinho.
---

# Inicialização

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: Fase 1 só leitura, confirmação antes de cada ação, e `fast-fix-backup` antes da primeira alteração.

## Fase 1 — Diagnóstico (somente leitura)

- **Windows**
    - `Get-CimInstance Win32_StartupCommand | Select Name,Command,Location,User`
    - Chaves `HKCU:\Software\Microsoft\Windows\CurrentVersion\Run` e `HKLM:\Software\Microsoft\Windows\CurrentVersion\Run`
    - Pastas de inicialização: `shell:startup` (`$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup`)
    - Tarefas agendadas no logon: `Get-ScheduledTask | Where { $_.Triggers.CimClass.CimClassName -match 'Logon|Boot' -and $_.State -ne 'Disabled' }`
    - Tempo de boot (admin): `Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Diagnostics-Performance/Operational'; Id=100} -MaxEvents 5`
- **macOS**
    - `osascript -e 'tell application "System Events" to get the name of every login item'`
    - `ls ~/Library/LaunchAgents /Library/LaunchAgents /Library/LaunchDaemons`
- **Linux**
    - `systemctl list-unit-files --state=enabled --type=service`
    - `systemctl --user list-unit-files --state=enabled`
    - `ls ~/.config/autostart /etc/xdg/autostart`
    - `systemd-analyze blame | head -20`

## Classificar cada item

| Classe | Exemplos | Ação sugerida |
|---|---|---|
| Essencial | antivírus, drivers de áudio, touchpad e vídeo, VPN corporativa | manter |
| Útil | OneDrive, Google Drive, Dropbox | manter |
| Desnecessário | atualizadores, launchers de jogos (Steam, Epic), apps de fabricante, Spotify, Teams pessoal | desativar |
| Desconhecido | nome estranho, sem editor | não mexer; encaminhar para `fast-fix-security` |

## Fase 2 — Ações (cada uma com confirmação)

**Sempre desativar, nunca apagar.** Salve o backup antes de cada mudança.

- **Windows**
    - Chave Run: `reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" "$env:USERPROFILE\fast-fix\backup\run-HKCU-<data>.reg"` e depois `Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '<nome>'`. Undo: `reg import <arquivo .reg>`. Para HKLM, precisa de admin.
    - Atalho na pasta de inicialização: mover para `~/fast-fix/backup/startup/`. Undo: mover de volta.
    - Tarefa agendada: `Disable-ScheduledTask -TaskName '<nome>'`. Undo: `Enable-ScheduledTask -TaskName '<nome>'`.
- **macOS**
    - Login item: `osascript -e 'tell application "System Events" to delete login item "<nome>"'`. Undo: `osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/<App>.app", hidden:false}'`.
    - LaunchAgent do usuário: `launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/<arquivo>.plist` e mover o plist para `~/fast-fix/backup/launchagents/`. Undo: mover de volta e `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/<arquivo>.plist`.
    - Itens em `/Library` exigem sudo; explique antes.
- **Linux**
    - Serviço do sistema: `sudo systemctl disable --now <serviço>`. Undo: `sudo systemctl enable --now <serviço>`.
    - Serviço do usuário: `systemctl --user disable --now <serviço>`. Undo: `systemctl --user enable --now <serviço>`.
    - Autostart: renomear `~/.config/autostart/<app>.desktop` para `<app>.desktop.disabled`. Undo: renomear de volta.

## Registro de ações

Cada item desativado vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl` com `"reversible": true`, o comando de undo exato e o caminho do backup.

Campos: `id`, `time`, `skill` (`fast-fix-initialize`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
