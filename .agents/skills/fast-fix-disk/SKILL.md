---
name: fast-fix-disk
description: Analisa espaço livre, saúde do disco e lixo recuperável (temporários, caches, lixeira, arquivos grandes, duplicados) e faz limpeza segura com confirmação. Use quando o usuário disser que está sem espaço, disco cheio, ou que o computador está lento.
---

# Disco e arquivos

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: Fase 1 só leitura, confirmação antes de cada ação, e `fast-fix-backup` antes da primeira alteração.

## Fase 1 — Diagnóstico (somente leitura)

1. **Espaço por partição**
    - Windows: `Get-Volume | Where DriveLetter | Select DriveLetter,FileSystemLabel,@{n='LivreGB';e={[math]::Round($_.SizeRemaining/1GB,1)}},@{n='TotalGB';e={[math]::Round($_.Size/1GB,1)}}`
    - macOS: `df -h /`
    - Linux: `df -h -x tmpfs -x devtmpfs`
2. **Saúde do disco**
    - Windows: `Get-PhysicalDisk | Select FriendlyName,HealthStatus,OperationalStatus` e `Get-PhysicalDisk | Get-StorageReliabilityCounter | Select Wear,ReadErrorsTotal,Temperature` (o segundo exige admin)
    - macOS: `diskutil info disk0 | grep -i smart`
    - Linux: `sudo smartctl -H /dev/sda` (se não houver, sugira instalar `smartmontools`)
3. **Maiores pastas no perfil do usuário (top 20)**
    - Windows:
      ```powershell
      Get-ChildItem $env:USERPROFILE -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
        [pscustomobject]@{ Pasta = $_.FullName; GB = [math]::Round((Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1GB, 2) }
      } | Sort-Object GB -Descending | Select-Object -First 20
      ```
    - macOS: `du -xh -d 2 ~ 2>/dev/null | sort -rh | head -20`
    - Linux: `du -xh --max-depth=2 ~ 2>/dev/null | sort -rh | head -20`
4. **Lixo recuperável** (some o tamanho de cada item)
    - Windows: `$env:TEMP`, `C:\Windows\Temp`, `C:\Windows\SoftwareDistribution\Download`, lixeira, caches de navegador (`%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache`, `%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache`)
    - macOS: `~/Library/Caches`, `~/.Trash`, `~/Library/Logs`
    - Linux: `~/.cache`, `~/.local/share/Trash`, `journalctl --disk-usage`, cache do apt (`/var/cache/apt/archives`) ou dnf
5. **Arquivos acima de 1 GB** no perfil do usuário e **downloads com mais de 90 dias**.
6. **Duplicados** por hash, só em Documentos, Downloads, Imagens e Área de Trabalho.

## Interpretar

- Espaço livre abaixo de 15% no disco do sistema: **crítico**.
- Disco com status diferente de saudável, setores realocados ou erros de leitura: **crítico**. Recomende backup imediato e não faça limpeza pesada antes.
- Espaço livre entre 15% e 25%: **importante**.

## Fase 2 — Ações (cada uma com confirmação)

1. Mostre a lista exata do que será removido e o total em GB antes de qualquer remoção.
2. **Temporários e caches**: apague só o conteúdo das pastas listadas no item 4, nunca a pasta em si. Feche o navegador antes de limpar o cache dele. O cache do Windows Update exige parar o serviço: `Stop-Service wuauserv`, limpar, `Start-Service wuauserv`.
3. **Lixeira**: Windows `Clear-RecycleBin -Force`; macOS `rm -rf ~/.Trash/*`; Linux `gio trash --empty`.
4. **Arquivos grandes e duplicados**: nunca escolha sozinho. Liste, deixe o usuário escolher e **mova para a lixeira** em vez de apagar:
    - Windows: `Add-Type -AssemblyName Microsoft.VisualBasic; [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($caminho, 'OnlyErrorDialogs', 'SendToRecycleBin')`
    - macOS: `osascript -e 'tell application "Finder" to delete POSIX file "/caminho/arquivo"'`
    - Linux: `gio trash "/caminho/arquivo"`
5. **Otimização**: HD mecânico `defrag C: /O`; SSD `Optimize-Volume -DriveLetter C -ReTrim -Verbose` (Windows) ou `sudo fstrim -av` (Linux). macOS faz TRIM sozinho. **Nunca desfragmente SSD.**
6. Ao final, meça de novo o espaço livre e informe quanto foi recuperado.

## Registro de ações

Cada ação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl`:

- Temporários, caches, lixeira esvaziada: `"reversible": false`, `"undo": null`.
- Arquivo movido para a lixeira: `"reversible": true`, `"undo"` descrevendo restaurar o caminho original pela lixeira, `"target"` com o caminho original.
- Desfragmentação e TRIM: `"reversible": false`.

Campos: `id`, `time`, `skill` (`fast-fix-disk`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
