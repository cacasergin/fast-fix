#!/usr/bin/env bash
# fast-fix — instala as skills para Claude Code, Codex e Antigravity (macOS e Linux)
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/.agents/skills"

if [ ! -d "$SRC" ]; then
  echo "Pasta .agents/skills não encontrada ao lado deste script." >&2
  exit 1
fi

DESTS=(
  "$HOME/.claude/skills"          # Claude Code
  "$HOME/.agents/skills"          # Codex
  "$HOME/.gemini/config/skills"   # Antigravity
)

for dest in "${DESTS[@]}"; do
  mkdir -p "$dest"
  for skill in "$SRC"/fast-fix*; do
    name="$(basename "$skill")"
    rm -rf "$dest/$name"
    cp -R "$skill" "$dest/$name"
  done
  echo "Instalado em $dest"
done

mkdir -p "$HOME/fast-fix/logs" "$HOME/fast-fix/backup" "$HOME/fast-fix/relatorios"

echo
echo "Pronto. Reinicie o agente e chame:"
echo "  Claude Code e Antigravity: /fast-fix"
echo "  Codex: \$fast-fix"
