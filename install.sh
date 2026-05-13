#!/usr/bin/env bash
# Install oconf shell config for zsh. Idempotent.
set -euo pipefail

OCONF_DIR="$(cd "$(dirname "$0")" && pwd)"
ZSHRC="$HOME/.zshrc"
MARKER="# >>> oconf >>>"
END_MARKER="# <<< oconf <<<"

if [[ -f "$ZSHRC" ]] && grep -qF "$MARKER" "$ZSHRC"; then
    echo "oconf: ~/.zshrc already sources oconf, skipping"
else
    touch "$ZSHRC"
    {
        echo ""
        echo "$MARKER"
        echo "export OCONF_DIR=\"$OCONF_DIR\""
        echo "source \"\$OCONF_DIR/shell/env.sh\""
        echo "source \"\$OCONF_DIR/shell/aliases.sh\""
        echo "source \"\$OCONF_DIR/shell/init.zsh\""
        echo "$END_MARKER"
    } >> "$ZSHRC"
    echo "oconf: appended source block to ~/.zshrc"
fi

chmod +x "$OCONF_DIR/bin/codoo"

cat <<'EOF'

oconf install complete.

Required dependencies (install via pacman / your package manager):
  zsh starship zoxide pyenv python git postgresql unzip
  + Python 3.12.8 via: pyenv install 3.12.8

Next steps:
  1. Verify in current shell:  exec zsh
  2. Make zsh default:         chsh -s "$(which zsh)"
  3. Re-clone Odoo sources:    see odoo-psae-rehydrate branch on this repo
EOF
