#!/usr/bin/env bash
# Install this tmux config on any machine:
#   curl -fsSL https://raw.githubusercontent.com/WilliamYKZ/tmux-config/main/install.sh | bash
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/WilliamYKZ/tmux-config/main"
DEST="$HOME/.tmux.conf"

if [ -f "$DEST" ]; then
  BACKUP="$DEST.bak.$(date +%Y%m%d%H%M%S)"
  cp "$DEST" "$BACKUP"
  echo "Backed up existing config to $BACKUP"
fi

curl -fsSL "$REPO_RAW/.tmux.conf" -o "$DEST"
echo "Installed $DEST"

if tmux info &>/dev/null; then
  tmux source-file "$DEST"
  echo "Reloaded running tmux server"
fi

echo "Done. Run 'tmux new -s work' to start a session, or 'tmux attach' to resume one."
