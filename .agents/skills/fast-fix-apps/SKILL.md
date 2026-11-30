---
name: fast-fix-apps
description: Lista programas instalados, destaca bloatware de fabricante, testes expirados, programas duplicados e sem uso, e desinstala pelo método oficial com confirmação. Use quando o usuário quiser limpar programas, liberar espaço ou não souber o que está instalado.
---

# Programas inúteis

Se for chamada sem a skill `fast-fix`, siga as mesmas regras: diagnóstico só leitura, confirmação antes de cada ação, e `fast-fix-backup` antes da primeira alteração.

## Diagnóstico (somente leitura)

1. **Inventário**
    - Windows: `winget list` e, para tamanho e data, as chaves `HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*`, `HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*` e `HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*` (campos `DisplayName`, `Publisher`, `InstallDate`, `EstimatedSize`).
    - macOS: `ls /Applications` e, para cada app, `mdls -name kMDItemLastUsedDate -name kMDItemPhysicalSize "/Applications/<App>.app"`.
    - Linux: `apt list --installed` ou `dnf list installed`, além de `flatpak list` e `snap list`.
2. **Classificar**
    - **Bloatware de fabricante e testes**: antivírus de teste (McAfee, Norton pré-instalados), jogos pré-instalados, utilitários de fabricante repetidos.
    - **Duplicados por função**: três leitores de PDF, dois antivírus (este último é **importante**: conflitam).
    - **Sem uso há mais de 6 meses**, quando houver data de último uso.

## Fase 2 — Ações (cada uma com confirmação)

- Mostre a lista com tamanho e último uso; o usuário escolhe.
- **Antes de desinstalar**, anote nome, versão e ID para permitir reinstalar.
- Desinstale só pelo método oficial:
    - Windows: `winget uninstall --id <ID> --exact`. Sem ID no winget, abra o desinstalador do programa (`UninstallString` do registro). Undo: `winget install --id <ID> --version <versão> --exact`.
    - macOS: mover o app para a Lixeira: `osascript -e 'tell application "Finder" to delete POSIX file "/Applications/<App>.app"'`. Undo: restaurar da Lixeira.
    - Linux: `sudo apt remove <pacote>`, `flatpak uninstall <id>` ou `sudo snap remove <pacote>`. Undo: o `install` correspondente.
- **Nunca remova** drivers, runtimes (Visual C++ Redistributable, .NET, Java), software da empresa ou ferramentas de VPN sem perguntar duas vezes e explicar o risco.
- Avise que reinstalar devolve o programa, mas configurações podem se perder.

## Registro de ações

Cada desinstalação vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl` com `"target"` contendo nome, versão e ID, e `"undo"` com o comando de reinstalação. Se não houver como reinstalar por comando, use `"reversible": false` e deixe nome e versão no `target`.

Campos: `id`, `time`, `skill` (`fast-fix-apps`), `action`, `target`, `undo`, `backup`, `reversible`, `undone` (`false`).
