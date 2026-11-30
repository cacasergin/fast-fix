---
name: fast-fix-drivers
description: Resolve dispositivos que sumiram ou pararam de funcionar (touchpad, Wi-Fi, Bluetooth, som, webcam, teclado, mouse) e drivers com erro ou desatualizados. Use quando o usuário relatar que alguma peça ou acessório do computador parou de funcionar.
---

# Drivers e dispositivos

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: diagnóstico só leitura, confirmação antes de cada ação, e `fast-fix-backup` antes da primeira alteração.

## Entender o sintoma

Pergunte em linguagem simples:
1. O que parou de funcionar?
2. Desde quando?
3. Aconteceu algo antes? (atualização, queda, programa instalado, bebida derramada)

## Diagnóstico (somente leitura)

1. **Dispositivos com problema**
    - Windows: `Get-PnpDevice | Where Status -ne 'OK' | Select Class,FriendlyName,Status,InstanceId`
    - macOS: `system_profiler SPUSBDataType SPBluetoothDataType SPAudioDataType SPCameraDataType`
    - Linux: `lspci -k`, `lsusb`, `sudo dmesg | tail -50`
2. O dispositivo aparece? Está desativado? Tem driver?
3. **Verificações rápidas por caso**
    - **Touchpad:** tecla de função do touchpad (geralmente F5, F6 ou F9 com Fn); Configurações > Bluetooth e dispositivos > Touchpad; opção "desativar touchpad quando um mouse estiver conectado".
    - **Wi-Fi e Bluetooth:** modo avião; chave física; no Linux `rfkill list`.
    - **Som:** dispositivo de saída padrão; volume e mudo; serviço de áudio.
    - **Webcam:** permissão de câmera nas configurações de privacidade; tampa física.

## Correções, da menos para a mais invasiva (cada uma com confirmação)

1. **Reativar**
    - Windows: `Enable-PnpDevice -InstanceId '<id>' -Confirm:$false` (admin). Undo: `Disable-PnpDevice -InstanceId '<id>' -Confirm:$false`.
    - Linux: `rfkill unblock wifi` ou `rfkill unblock bluetooth`. Undo: `rfkill block <tipo>`.
2. **Reiniciar serviço**
    - Windows: `Restart-Service Audiosrv` (som), `Restart-Service bthserv` (Bluetooth).
    - macOS: `sudo killall coreaudiod` (som), desligar e ligar o Bluetooth.
    - Linux: `systemctl --user restart pipewire` ou `pulseaudio -k` (som), `sudo systemctl restart bluetooth`.
3. **Reinstalar driver (Windows)**
    - Backup primeiro: `pnputil /enum-devices /instanceid "<id>" /drivers` para achar o `oemXX.inf`, depois `pnputil /export-driver oemXX.inf "$env:USERPROFILE\fast-fix\backup\drivers"`.
    - Reinstalar: `pnputil /remove-device "<id>"` e `pnputil /scan-devices`.
    - Undo: `pnputil /add-driver "$env:USERPROFILE\fast-fix\backup\drivers\oemXX.inf" /install`.
4. **Atualizar driver**: Windows Update > Atualizações opcionais, ou site do fabricante. Informe o modelo exato (`Get-CimInstance Win32_ComputerSystem | Select Manufacturer,Model`). Exporte o driver atual antes, como no item 3.
5. **Driver novo quebrou tudo**: reinstale a versão exportada no backup. Sem backup, use o ponto de restauração com a skill `fast-fix-undo`.

## Saída

Explique o que foi encontrado, o que foi feito e se resolveu. Se nada resolveu e o dispositivo nem aparece na lista, diga que pode ser defeito de hardware e recomende assistência técnica.

## Registro de ações

Cada ação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl`, com o comando de undo e o caminho do driver exportado em `backup`. Reiniciar serviço: `"reversible": false`.

Campos: `id`, `time`, `skill` (`fast-fix-drivers`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
