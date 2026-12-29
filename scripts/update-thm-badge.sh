#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BADGE_REPO="${HOME}/.thm-badge"
VENV="${BADGE_REPO}/.venv"

if ! command -v git >/dev/null 2>&1; then
  echo "Git is required." >&2
  exit 1
fi

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js 20 or newer is required. Install it, then rerun this script." >&2
  exit 1
fi

NODE_MAJOR="$(node -p 'Number(process.versions.node.split(".")[0])')"
if [ "$NODE_MAJOR" -lt 20 ]; then
  echo "Node.js 20 or newer is required; found $(node --version)." >&2
  exit 1
fi

if [ ! -d "$BADGE_REPO/.git" ]; then
  git clone https://github.com/KeizerSec/Tryhackme-Badge.git "$BADGE_REPO"
else
  git -C "$BADGE_REPO" pull --ff-only
fi

if [ ! -x "$VENV/bin/python" ]; then
  python3 -m venv "$VENV"
fi
"$VENV/bin/python" -m pip install --upgrade pip curl_cffi

cd "$REPO_DIR"
mkdir -p assets
THM_USERNAME="Anuraj10" \
PYTHON_BIN="$VENV/bin/python" \
THEME="rotate" \
OUTPUT_PATH="assets/thm_badge.svg" \
node "$BADGE_REPO/src/generate.js"

git add assets/thm_badge.svg
if git diff --cached --quiet; then
  echo "Badge is already up to date; no commit needed."
else
  git commit -m "chore: refresh TryHackMe badge"
  git push
fi
