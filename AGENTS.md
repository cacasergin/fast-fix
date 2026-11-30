# fast-fix — regras para agentes

Este repositório contém skills no padrão Agent Skills (agentskills.io) em `.agents/skills/`, para diagnosticar e otimizar computadores Windows, macOS e Linux.

## Regras de segurança (valem para todas as skills fast-fix)

1. **Fase 1 é somente leitura.** Nada é apagado, desativado, instalado ou alterado antes de o usuário ver o relatório.
2. **Confirmação item por item.** Toda alteração exige um "sim" explícito do usuário para aquele item.
3. **Ponto de restauração primeiro.** Use `fast-fix-backup` antes da primeira alteração.
4. **Caminhos proibidos:** `C:\Windows`, `C:\Program Files`, `C:\Program Files (x86)` (exceto via desinstalador oficial), `/System`, `/usr`, `/bin`, `/sbin`, `/boot`, `/etc`, `/Library` na raiz.
5. **Log obrigatório.** Cada alteração vira uma linha em `~/fast-fix/logs/AAAA-MM-DD.jsonl` com o comando de undo.
6. **Admin/sudo:** explique por que antes de pedir. Sem permissão, nunca tente contornar.
7. **Linguagem simples.** O usuário é leigo.

## Skills

| Skill | Função |
|---|---|
| fast-fix | Diagnóstico completo, relatório e plano de ação |
| fast-fix-overview | Perfil do hardware e saúde geral |
| fast-fix-disk | Espaço, saúde do disco e limpeza |
| fast-fix-memory | RAM, CPU e processos |
| fast-fix-initialize | Programas que iniciam com o sistema |
| fast-fix-drivers | Dispositivos sumidos e drivers |
| fast-fix-printer | Impressoras |
| fast-fix-network | Internet e Wi-Fi |
| fast-fix-security | Antivírus, firewall, extensões |
| fast-fix-backup | Backup e ponto de restauração |
| fast-fix-power | Energia e temperatura |
| fast-fix-apps | Programas inúteis |
| fast-fix-undo | Desfaz ações pelo log |
