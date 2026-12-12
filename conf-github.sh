#!/usr/bin/env bash
set -euo pipefail

# Evita rodar como root (volta para o usuário original se veio via sudo)
if (( EUID == 0 )); then
  if [[ -n "${SUDO_USER:-}" ]]; then
    exec sudo -H -u "$SUDO_USER" bash "$0" "$@"
  else
    echo "Não execute este script diretamente como root." >&2
    exit 1
  fi
fi

# Garante que estamos dentro de um repositório Git
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Execute este script dentro de um repositório Git." >&2
  exit 1
fi

# Descobre a branch atual e o remote origin
BRANCH="$(git symbolic-ref --short HEAD)"
REMOTE_URL="$(git remote get-url --push origin 2>/dev/null || true)"

if [[ -z "$REMOTE_URL" ]]; then
  echo "Nenhum remote 'origin' configurado neste repositório." >&2
  exit 1
fi

# Instala o GitHub CLI apenas se não existir
if ! command -v gh >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y gh
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y gh
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm github-cli
  elif command -v brew >/dev/null 2>&1; then
    brew install gh
  else
    echo "Instale o GitHub CLI (gh) manualmente: https://cli.github.com/" >&2
    exit 1
  fi
fi

# Só pede login se ainda não estiver autenticado
if ! gh auth status --hostname github.com >/dev/null 2>&1; then
  gh auth login --hostname github.com --git-protocol https --web
fi

gh auth setup-git --hostname github.com

echo "Enviando branch '$BRANCH' para '$REMOTE_URL'..."
git push -u origin "$BRANCH"

