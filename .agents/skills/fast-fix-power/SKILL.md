---
name: fast-fix-power
description: Verifica plano de energia, modo economia, superaquecimento e limitação de desempenho (throttling). Use quando o computador fica lento depois de um tempo de uso, esquenta muito, a ventoinha faz barulho, ou fica lento só na bateria.
---

# Energia e temperatura

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: diagnóstico só leitura, confirmação antes de cada ação, e `fast-fix-backup` antes da primeira alteração.

## Diagnóstico (somente leitura)

1. **Plano de energia**
    - Windows: `powercfg /getactivescheme` e `powercfg /list`
    - macOS: `pmset -g` (procure `lowpowermode`)
    - Linux: `powerprofilesctl get`, ou `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor`
2. **Temperatura e throttling**
    - Windows: `Get-CimInstance -Namespace root/wmi -ClassName MSAcpi_ThermalZoneTemperature` (admin; valor em décimos de Kelvin: °C = valor/10 − 273,15). Muitas máquinas não expõem isso; se falhar, sugira o programa gratuito HWiNFO.
    - macOS: `pmset -g therm` (`CPU_Speed_Limit` abaixo de 100 indica throttling)
    - Linux: `sensors` (pacote `lm-sensors`)
3. **Na tomada ou na bateria**: Windows `(Get-CimInstance Win32_Battery).BatteryStatus` (2 = na tomada); macOS `pmset -g batt`; Linux `cat /sys/class/power_supply/AC*/online`.

## Interpretar

- Modo economia ativo **na tomada**: **importante**. Causa comum de lentidão.
- CPU acima de 90 °C ou limite de velocidade abaixo de 100: **crítico**. Provável poeira ou pasta térmica velha.
- Lento só na bateria: normal em parte; explique e sugira o modo equilibrado.

## Fase 2 — Ações (cada uma com confirmação)

- **Trocar plano de energia** (anote o atual antes):
    - Windows: anotar o GUID de `powercfg /getactivescheme`; aplicar `powercfg /setactive SCHEME_BALANCED` (ou `SCHEME_MIN` para alto desempenho). Undo: `powercfg /setactive <GUID anterior>`.
    - macOS: `sudo pmset -a lowpowermode 0`. Undo: `sudo pmset -a lowpowermode 1`.
    - Linux: `powerprofilesctl set balanced` (ou `performance`). Undo: `powerprofilesctl set <perfil anterior>`.
- **Hardware**: só orientar. Limpar as saídas de ar, usar sobre superfície rígida, e procurar assistência para limpeza interna e troca de pasta térmica. Nunca sugira abrir o notebook a um leigo.

## Registro de ações

Cada ação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl`, com o plano anterior dentro do comando de undo e `"reversible": true`.

Campos: `id`, `time`, `skill` (`fast-fix-power`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
