#!/usr/bin/env bash
#
# sync.sh — Sincroniza vault Obsidian com repositório GitHub
# Uso: bash sync.sh [push|pull|auto]
#
# push  → commit + push alterações locais
# pull  → puxar alterações do remoto
# auto  → pull, depois push se houver mudanças locais
#
set -e

VAULT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$VAULT_DIR"

# Arquivos do Obsidian que não devem subir pro git
cat > .gitignore << 'GITIGNORE'
node_modules/
.DS_Store
*.exe
*.dll
.env
secrets/
GITIGNORE

action="${1:-auto}"

case "$action" in
  pull)
    echo "📥 Pulling from GitHub..."
    git pull origin main 2>/dev/null || git pull origin master 2>/dev/null || true
    echo "✅ Pull concluído"
    ;;
  push)
    echo "📤 Checking for changes..."
    if git status --porcelain | grep -q .; then
      git add -A
      git commit -m "📝 Sync Hermes → Obsidian $(date '+%Y-%m-%d %H:%M')"
      git push origin HEAD 2>/dev/null || git push origin main 2>/dev/null || git push origin master 2>/dev/null || true
      echo "✅ Push concluído"
    else
      echo "ℹ️  Nada a commitar"
    fi
    ;;
  auto)
    echo "📥 Pull..."
    git pull origin main 2>/dev/null || git pull origin master 2>/dev/null || true
    echo "📤 Push..."
    if git status --porcelain | grep -q .; then
      git add -A
      git commit -m "📝 Sync Hermes → Obsidian $(date '+%Y-%m-%d %H:%M')"
      git push origin HEAD 2>/dev/null || git push origin main 2>/dev/null || git push origin master 2>/dev/null || true
      echo "✅ Sync concluído"
    else
      echo "ℹ️  Nada a sincronizar"
    fi
    ;;
esac
