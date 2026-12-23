#!/bin/bash
# Run on the NEW Mac: streams keys, agent state and projects from the old one over SSH.
# Old Mac first: System Settings > General > Sharing > Remote Login, with
# "Allow full disk access for remote users" on. Quit Claude Code and Codex there.
set -euo pipefail
old=${1:?usage: $0 robertmccrary@OLD-MAC-NAME.local}
cd "$HOME"

# /bin/sh -s because the old Mac's login shell is nushell.
ssh "$old" /bin/sh -s <<'EOF' | tar xpzf - -C "$HOME"
cd "$HOME"
set --
for p in .ssh .gnupg .config/sops nudox-release nudox-release.pub \
  bootstrap-ilo-dev-new bootstrap-ilo-prod-fsn \
  .claude .claude.json .codex .loom .d2l go/bin .npmrc \
  .config/nvim .config/doom .config/helix .config/zed .config/rex \
  .config/nushell/history.sqlite3* .zsh_history \
  Code School SecondBrain Projects Documents Desktop hackathon \
  "IO Game" "My project" RobloxDev MCreatorWorkspaces mlink; do
  [ -e "$p" ] && set -- "$@" "$p"
done
# node_modules and target are rebuildable.
exec tar czf - --exclude=node_modules --exclude=target \
  --exclude='.ssh/agent' --exclude='.claude/daemon*' "$@"
EOF

echo "Done. Next: cd ~/nix-config && make darwin-bootstrap"
