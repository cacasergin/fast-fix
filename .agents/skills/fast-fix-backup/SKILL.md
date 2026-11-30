---
name: fast-fix-backup
description: Verifica se existe backup recente dos arquivos pessoais e cria um ponto de restauração do sistema antes de qualquer alteração. Pré-requisito obrigatório antes de qualquer ação das skills fast-fix. Use também quando o usuário perguntar se tem backup.
---

# Backup e ponto de restauração

## Verificar (somente leitura)

- **Windows**
    - Pontos de restauração: `Get-ComputerRestorePoint` (admin)
    - Proteção do sistema ativa: `Get-CimInstance -Namespace root/default -ClassName SystemRestoreConfig` ou checar se `Get-ComputerRestorePoint` retorna algo
    - Histórico de Arquivos e OneDrive com backup de pastas (Área de Trabalho, Documentos, Imagens)
- **macOS**
    - `tmutil latestbackup` e `tmutil destinationinfo`
    - iCloud Drive com Mesa e Documentos
- **Linux**
    - Timeshift: `sudo timeshift --list`
    - Déjà Dup: `gsettings get org.gnome.DejaDup last-backup`

## Regras

1. **Sem backup dos arquivos pessoais nos últimos 30 dias**: avise com destaque e recomende fazer um antes de limpezas grandes. Não bloqueie o fluxo, mas peça uma confirmação a mais.
2. **Criar ponto de restauração antes da primeira ação da Fase 2.**
    - **Windows** (admin):
        - Se a proteção estiver desligada, pergunte e ative: `Enable-ComputerRestore -Drive "C:\"`.
        - Criar: `Checkpoint-Computer -Description "fast-fix" -RestorePointType MODIFY_SETTINGS`.
        - O Windows ignora um ponto novo se já houver um criado nas últimas 24 horas. Confira com `Get-ComputerRestorePoint` e, se o mais recente tiver menos de 24 horas, use esse e informe ao usuário.
    - **macOS**: `tmutil localsnapshot` (snapshot local do APFS). Confira com `tmutil listlocalsnapshots /`.
    - **Linux**: `sudo timeshift --create --comments "fast-fix"`, se o Timeshift estiver instalado.
3. **Se não for possível criar o ponto de restauração** (sem admin, sem Timeshift, proteção recusada), diga isso claramente e só continue com nova confirmação explícita.

## Registro

Grave em `~/fast-fix/logs/AAAA-MM-DD.jsonl` uma linha com `"action": "restore-point"`, `"target"` com a identificação do ponto (número, nome do snapshot ou data), `"reversible": false` e `"undo": null`. A skill `fast-fix-undo` usa essa linha como último recurso.
