---
name: fast-fix-network
description: Diagnostica internet lenta ou instável (sinal de Wi-Fi, DNS, latência, perda de pacotes, velocidade, programas consumindo banda). Use quando o usuário reclamar que a internet está lenta, sites demoram a abrir ou a conexão cai.
---

# Rede e internet

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: diagnóstico só leitura, confirmação antes de cada ação, e `fast-fix-backup` antes da primeira alteração.

## Diagnóstico (somente leitura)

1. **Tipo de conexão e sinal**
    - Windows: `netsh wlan show interfaces` (Sinal, Taxa de recepção, Banda)
    - macOS: `system_profiler SPAirPortDataType` (Signal / Noise, PHY Mode, Channel)
    - Linux: `nmcli -f IN-USE,SSID,SIGNAL,CHAN,RATE dev wifi`
2. **Latência e perda**: `ping -n 20 8.8.8.8` (Windows) ou `ping -c 20 8.8.8.8` (macOS e Linux). Repita com o IP do roteador (gateway) para separar problema do Wi-Fi de problema do provedor.
    - Gateway: Windows `(Get-NetRoute -DestinationPrefix 0.0.0.0/0).NextHop`; macOS `route -n get default`; Linux `ip route | grep default`.
3. **DNS**: compare o tempo de resolução no DNS atual e no 1.1.1.1.
    - Windows: `Measure-Command { Resolve-DnsName google.com -DnsOnly }` e `Measure-Command { Resolve-DnsName google.com -Server 1.1.1.1 -DnsOnly }`
    - macOS e Linux: `dig google.com | grep "Query time"` e `dig @1.1.1.1 google.com | grep "Query time"`
4. **Velocidade**: `speedtest` (Ookla CLI) se estiver instalado; senão, peça ao usuário para abrir fast.com e dizer o número.
5. **Programas usando a rede**
    - Windows: `Get-NetTCPConnection -State Established | Group OwningProcess | Sort Count -Desc | Select -First 10 Count,@{n='Processo';e={(Get-Process -Id $_.Name).Name}}`
    - macOS: `nettop -P -L 1`
    - Linux: `sudo nethogs` (se instalado) ou `ss -tp`

## Interpretar

- Sinal abaixo de 50%: **importante**. Aproximar do roteador, usar a rede 5 GHz ou cabo.
- Perda acima de 2% até o roteador: problema de Wi-Fi. Só depois do roteador: problema do provedor.
- DNS atual muito mais lento que 1.1.1.1: **sugestão**, trocar DNS.
- Velocidade muito abaixo do contratado **no cabo**: problema do provedor, não do computador.

## Fase 2 — Ações (cada uma com confirmação)

1. **Renovar rede** (`"reversible": false`)
    - Windows: `ipconfig /flushdns`; `ipconfig /release` e `ipconfig /renew`
    - macOS: `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder`
    - Linux: `resolvectl flush-caches`
2. **Trocar DNS** (grave antes os servidores atuais no log)
    - Windows: anotar `Get-DnsClientServerAddress -InterfaceAlias 'Wi-Fi' -AddressFamily IPv4`; aplicar `Set-DnsClientServerAddress -InterfaceAlias 'Wi-Fi' -ServerAddresses 1.1.1.1,8.8.8.8` (admin). Undo: `Set-DnsClientServerAddress -InterfaceAlias 'Wi-Fi' -ServerAddresses <antigos>`, ou `-ResetServerAddresses` se antes era automático.
    - macOS: anotar `networksetup -getdnsservers Wi-Fi`; aplicar `sudo networksetup -setdnsservers Wi-Fi 1.1.1.1 8.8.8.8`. Undo: `sudo networksetup -setdnsservers Wi-Fi <antigos>` ou `Empty` se antes era automático.
    - Linux: anotar `nmcli -g ipv4.dns,ipv4.ignore-auto-dns con show '<conexão>'`; aplicar `nmcli con mod '<conexão>' ipv4.dns "1.1.1.1 8.8.8.8" ipv4.ignore-auto-dns yes && nmcli con up '<conexão>'`. Undo: restaurar os valores anotados e `nmcli con up`.
3. **Esquecer e reconectar o Wi-Fi**: só com a senha em mãos. Peça ao usuário para confirmar que sabe a senha antes.

## Registro de ações

Cada ação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl`. Troca de DNS: `"reversible": true`, com os servidores antigos dentro do comando de undo.

Campos: `id`, `time`, `skill` (`fast-fix-network`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
