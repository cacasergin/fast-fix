---
name: fast-fix-undo
description: Desfaz alterações feitas pelas skills fast-fix lendo o log de ações em ~/fast-fix/logs. Use quando o usuário pedir para desfazer, reverter ou voltar como estava depois de uma otimização, ou quando algo parou de funcionar depois do fast-fix.
disable-model-invocation: true
---

# fast-fix undo

Você reverte alterações feitas pelo fast-fix. **Só desfaz o que está no log**; nunca adivinha o que foi feito.

## Formato do log

Arquivos `~/fast-fix/logs/AAAA-MM-DD.jsonl`, uma ação por linha:

```json
{"id": "20261126-0943-01", "time": "2026-11-26T09:43:02-03:00", "skill": "fast-fix-initialize", "action": "disable-startup", "target": "OneDrive", "undo": "reg import ~/fast-fix/backup/run-HKCU-20261126.reg", "backup": "~/fast-fix/backup/run-HKCU-20261126.reg", "reversible": true, "undone": false}
```

- `undo`: comando exato que reverte a ação, ou `null`.
- `backup`: arquivo salvo antes da mudança, quando houver.
- `reversible: false`: ação sem volta (cache limpo, processo encerrado, varredura).

## Fluxo

1. Leia as sessões em `~/fast-fix/logs/` e mostre ao usuário, em linguagem simples, o que foi feito em cada uma: data, área e o que mudou. Ignore linhas já com `"undone": true`.
2. Pergunte o que desfazer: uma ação, uma sessão inteira ou tudo desde uma data.
3. Monte o plano **em ordem inversa** (da mais recente para a mais antiga) e separe:
    - **Reversíveis**: serão desfeitas.
    - **Não reversíveis**: explique por que e qual a alternativa (reabrir o programa, reinstalar, restaurar da lixeira manualmente).
4. Peça confirmação do plano inteiro.
5. Execute cada `undo`, um por vez. Se pedir admin ou sudo, explique antes.
6. Confira se voltou: item de volta na inicialização, serviço ativo, driver presente, DNS antigo, plano de energia antigo.
7. No log, troque `"undone": false` por `"undone": true` na linha original e acrescente uma linha nova com `"action": "undo"` e `"target"` igual ao `id` da ação revertida.

## Casos por tipo de ação

| Ação original | Como desfazer |
|---|---|
| Item de inicialização desativado | `reg import`, `Enable-ScheduledTask`, `launchctl bootstrap`, `systemctl enable` ou renomear `.desktop.disabled` de volta, conforme o `undo` |
| Arquivo ou app movido para a lixeira | Restaurar da lixeira para o caminho em `target`, se ainda estiver lá |
| Temporários, caches e lixeira esvaziada | Não reversível; o sistema recria os caches sozinho |
| Plano de energia trocado | Reaplicar o plano anterior gravado no `undo` |
| DNS trocado | Restaurar os servidores antigos gravados no `undo` |
| Driver reinstalado ou atualizado | `pnputil /add-driver <backup> /install`; sem backup, ponto de restauração |
| Dispositivo reativado ou desativado | Comando inverso no `undo` |
| Programa desinstalado | Rodar o comando de reinstalação do `undo`; avisar que configurações podem ter se perdido |
| Impressora adicionada | `Remove-Printer` ou `lpadmin -x` |
| Antivírus ou firewall ativado | Só desfazer se o usuário insistir, com aviso claro de risco |

## Último recurso: ponto de restauração

Se o log estiver faltando ou corrompido, ou o problema continuar depois do undo, ofereça voltar ao ponto de restauração registrado pela `fast-fix-backup` (linha com `"action": "restore-point"`):

- **Windows**: `rstrui.exe` (assistente) ou `Restore-Computer -RestorePoint <número>` (reinicia o computador).
- **macOS**: snapshots locais só são restaurados pelo modo de Recuperação (Utilitário de Disco ou Time Machine). Explique os passos ao usuário; não é possível fazer por comando com o sistema ligado.
- **Linux**: `sudo timeshift --restore`.

Avise que o ponto de restauração desfaz **tudo** que mudou no sistema depois dele, não só o fast-fix, e peça confirmação. Arquivos pessoais não são afetados no Windows; no Linux, depende da configuração do Timeshift.

## Regras

- Nunca execute um `undo` que não veio do log.
- Nunca apague o log; ele é o histórico do que foi feito.
- Sem log e sem ponto de restauração: diga claramente que não há como reverter automaticamente e ajude o usuário a desfazer manualmente pelo sintoma.
