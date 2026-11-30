---
name: fast-fix-memory
description: Identifica programas e processos que consomem muita memória RAM ou CPU, uso de swap e processos suspeitos, e sugere fechar ou desinstalar com confirmação. Use quando o computador estiver lento, travando ou com a ventoinha alta sem motivo.
---

# Memória e processos

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: Fase 1 só leitura, confirmação antes de cada ação, e `fast-fix-backup` antes da primeira alteração.

## Fase 1 — Diagnóstico (somente leitura)

1. **Amostre 3 vezes, com 10 segundos entre elas**, para não confundir um pico momentâneo com problema.
2. **Top 10 por RAM e por CPU**
    - Windows: `Get-Process | Sort-Object WorkingSet64 -Descending | Select -First 10 Name,Id,@{n='RAM_MB';e={[math]::Round($_.WorkingSet64/1MB)}},CPU,Path`
    - macOS: `ps aux -m | head -11` (RAM) e `ps aux -r | head -11` (CPU)
    - Linux: `ps aux --sort=-%mem | head -11` e `ps aux --sort=-%cpu | head -11`
3. **RAM em uso e swap**
    - Windows: `Get-CimInstance Win32_OperatingSystem | Select TotalVisibleMemorySize,FreePhysicalMemory` e `Get-CimInstance Win32_PageFileUsage`
    - macOS: `memory_pressure` e `sysctl vm.swapusage`
    - Linux: `free -h` e `swapon --show`
4. **Processos suspeitos**: sem assinatura digital (Windows: `Get-AuthenticodeSignature <Path>`), rodando de pastas temporárias ou de Downloads, ou com nome imitando processo do sistema (ex.: `svch0st.exe`).

## Interpretar

- RAM em uso média acima de 85%: **importante**. Sugira fechar programas ou ampliar a memória.
- Swap alto e constante: confirma falta de RAM.
- Navegador acima de 2 GB: **sugestão**. Menos abas, menos extensões.
- Processo suspeito: **crítico**. Não encerre por conta própria; recomende a skill `fast-fix-security`.

## Fase 2 — Ações (cada uma com confirmação)

- **Encerrar processo**: só com confirmação e nunca processos do sistema (`System`, `csrss`, `winlogon`, `lsass`, `kernel_task`, `WindowServer`, `launchd`, `systemd`, `Xorg`). Windows `Stop-Process -Id <id>`; macOS/Linux `kill <pid>`.
- **Desinstalar programa**: encaminhe para a skill `fast-fix-apps`.

## Registro de ações

Cada ação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl`. Processo encerrado: `"reversible": false`, `"undo": null`, `"target"` com nome e caminho do executável (para o usuário reabrir se quiser).

Campos: `id`, `time`, `skill` (`fast-fix-memory`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
