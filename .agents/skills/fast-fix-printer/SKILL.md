---
name: fast-fix-printer
description: Instala, configura e destrava impressoras (fila travada, impressora offline, documento que não sai, nova impressora USB ou de rede). Use quando o usuário quiser configurar uma impressora ou reclamar que não consegue imprimir.
---

# Impressoras

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: diagnóstico só leitura e confirmação antes de cada ação.

## Diagnóstico (somente leitura)

- Windows: `Get-Printer | Select Name,PrinterStatus,PortName,DriverName`, `Get-PrintJob -PrinterName '<nome>'`, `Get-Service Spooler`.
- macOS e Linux: `lpstat -p -d` (impressoras e padrão), `lpstat -o` (fila).

## Casos

1. **Fila travada**
    - Windows (admin): `Get-PrintJob -PrinterName '<nome>' | Remove-PrintJob`, depois `Restart-Service Spooler`.
    - macOS e Linux: `cancel -a '<nome>'`, depois (Linux) `sudo systemctl restart cups`.
2. **Impressora offline**
    - Verifique se está ligada, com papel e sem erro no painel.
    - Rede: descubra o IP pela porta (`Get-PrinterPort`, ou `lpstat -v`) e teste com `ping <ip>`.
    - Windows: desmarque "Usar impressora offline" na fila de impressão.
    - Se o IP mudou, reconfigure a porta com o IP novo.
3. **Nova impressora**
    - Descobrir:
        - Windows: Configurações > Impressoras e scanners > Adicionar dispositivo; ou `Get-PrinterPort`.
        - macOS: `dns-sd -B _ipp._tcp` (Ctrl+C para parar).
        - Linux: `lpinfo -v`.
    - Instalar:
        - Windows: preferir o assistente do sistema; por comando, `Add-PrinterPort -Name 'IP_<ip>' -PrinterHostAddress '<ip>'` e `Add-Printer -Name '<nome>' -DriverName '<driver>' -PortName 'IP_<ip>'`.
        - macOS e Linux: `lpadmin -p <nome> -E -v ipp://<ip>/ipp/print -m everywhere` (IPP Everywhere, sem driver do fabricante).
        - Undo: `Remove-Printer -Name '<nome>'` ou `lpadmin -x <nome>`.
4. **Sempre terminar com página de teste** e perguntar se saiu certo:
    - Windows: abrir as propriedades da impressora e "Imprimir página de teste", ou `Invoke-CimMethod -InputObject (Get-CimInstance Win32_Printer -Filter "Name='<nome>'") -MethodName PrintTestPage`.
    - macOS e Linux: `echo "Teste fast-fix" | lp -d <nome>`.

## Registro de ações

Cada ação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl`. Impressora adicionada: `"reversible": true` com o comando de remoção. Fila cancelada e spooler reiniciado: `"reversible": false`.

Campos: `id`, `time`, `skill` (`fast-fix-printer`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
