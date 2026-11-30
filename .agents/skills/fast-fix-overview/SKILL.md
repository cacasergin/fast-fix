---
name: fast-fix-overview
description: Levanta o perfil de hardware e a saúde geral do computador (SO, CPU, RAM, tipo de disco, tempo ligado, atualizações pendentes, bateria). Somente leitura. Use no início de um diagnóstico ou quando o usuário perguntar qual é a configuração do PC.
---

# Visão geral do computador

Esta skill **só lê**. Nunca altera nada.

## Coletar

| Item | Windows (PowerShell) | macOS | Linux |
|---|---|---|---|
| SO e versão | `Get-CimInstance Win32_OperatingSystem \| Select Caption,Version` | `sw_vers` | `cat /etc/os-release` |
| CPU | `Get-CimInstance Win32_Processor \| Select Name,NumberOfCores` | `sysctl -n machdep.cpu.brand_string` (Apple Silicon: `sysctl -n hw.model`) | `lscpu` |
| RAM total | `(Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB` | `sysctl -n hw.memsize` | `free -h` |
| Tipo de disco | `Get-PhysicalDisk \| Select FriendlyName,MediaType,Size` | `diskutil info / \| grep -i "solid state"` | `lsblk -d -o NAME,ROTA,SIZE` (ROTA 1 = HD) |
| Tempo ligado | `(Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime` | `uptime` | `uptime -p` |
| Atualizações | Configurações > Windows Update; se o módulo PSWindowsUpdate existir, `Get-WindowsUpdate` | `softwareupdate -l` | `apt list --upgradable` ou `dnf check-update` |
| Bateria | `powercfg /batteryreport /output $env:TEMP\bateria.html` | `system_profiler SPPowerDataType` | `upower -i $(upower -e \| grep BAT)` |

Se um comando falhar ou não existir, registre "não disponível" e siga em frente.

## Interpretar

- **HD mecânico como disco do sistema:** importante. Causa provável de lentidão; sugira trocar por SSD.
- **RAM abaixo de 8 GB** em Windows 11 ou macOS recente: importante. Limita uso com navegador e vários programas.
- **Ligado há mais de 7 dias:** sugestão. Reiniciar resolve vazamentos de memória.
- **Atualizações de segurança pendentes:** crítico.
- **Bateria abaixo de 70% da capacidade original:** importante.

## Saída

Devolva um bloco Markdown "Perfil da máquina" com os itens acima e uma lista de achados, cada um com gravidade (crítico, importante, sugestão).
