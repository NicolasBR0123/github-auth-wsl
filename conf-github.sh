#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
  exec sudo -H -u nicolas022 bash "$0"
fi

cd /home/nicolas022/git_projects/Localstack
git rev-parse --verify --quiet refs/heads/main >/dev/null
if [[ "$(git remote get-url --push origin)" != "https://github.com/NicolasBR0123/Localstack.git" ]]; then
  echo "Confira o destino de origin antes de enviar o commit." >&2
  exit 1
fi

if ! command -v gh >/dev/null; then
  sudo apt-get update
  sudo apt-get install -y gh
fi
gh auth login --hostname github.com --git-protocol https --web
if [[ "$(gh api user --jq .login)" != NicolasBR0123 ]]; then
  echo "Entre com a conta NicolasBR0123 para enviar este commit." >&2
  exit 1
fi
gh auth setup-git --hostname github.com
git push -u origin main

