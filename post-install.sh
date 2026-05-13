#!/usr/bin/env bash
# Post-install setup for a fresh Debian 12 (bookworm) → Odoo dev environment.
# Idempotent: each step checks current state and skips if already done.
#
# Assumes:
#   - This repo is already cloned (you're running this script from inside it)
#   - Optional backup tarballs live under $BACKUP_DIR (default: ~/backup)
#       * ssh.tar.gz       — your ~/.ssh dir
#       * claude.tar.gz    — your ~/.claude dir
#
# Usage:
#   ./post-install.sh                  # run all steps
#   ./post-install.sh apt pyenv shell  # run only the named steps
#   BACKUP_DIR=/mnt/usb/backup ./post-install.sh
#
# Steps (in run order): apt, zoxide, starship, ssh, pyenv, nvm, claude, shell, summary
set -euo pipefail

OCONF_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backup}"

log()  { printf '\n\033[1;34m▶\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*" >&2; }
fail() { printf '\033[1;31m✖\033[0m %s\n' "$*" >&2; exit 1; }

step_apt() {
    log "apt: installing Debian packages"
    sudo apt update
    sudo apt install -y \
        git curl wget ca-certificates build-essential \
        zsh \
        postgresql postgresql-contrib \
        unzip vim \
        libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev \
        libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev \
        libffi-dev liblzma-dev \
        libldap2-dev libsasl2-dev libpq-dev libjpeg-dev \
        node-less
}

step_zoxide() {
    if command -v zoxide >/dev/null 2>&1; then
        log "zoxide: already installed, skipping"
        return
    fi
    log "zoxide: installing from upstream"
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
}

step_starship() {
    if command -v starship >/dev/null 2>&1; then
        log "starship: already installed, skipping"
        return
    fi
    log "starship: installing from upstream"
    curl -sS https://starship.rs/install.sh | sh -s -- --yes
}

step_ssh() {
    if [[ -f "$HOME/.ssh/id_ed25519" ]] || [[ -f "$HOME/.ssh/id_rsa" ]]; then
        log "ssh: key already present, skipping"
        return
    fi
    if [[ -f "$BACKUP_DIR/ssh.tar.gz" ]]; then
        log "ssh: restoring keys from $BACKUP_DIR/ssh.tar.gz"
        tar xzf "$BACKUP_DIR/ssh.tar.gz" -C "$HOME"
        chmod 700 "$HOME/.ssh"
        chmod 600 "$HOME/.ssh"/id_* 2>/dev/null || true
    else
        warn "ssh: no backup at $BACKUP_DIR/ssh.tar.gz"
        warn "ssh: generate a new key with:"
        warn "       ssh-keygen -t ed25519 -C 'your-email@example.com'"
        warn "     then add ~/.ssh/id_ed25519.pub at https://github.com/settings/keys"
    fi
}

step_pyenv() {
    if [[ -d "$HOME/.pyenv" ]]; then
        log "pyenv: already installed, skipping installer"
    else
        log "pyenv: installing"
        curl -fsSL https://pyenv.run | bash
    fi

    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"

    if "$PYENV_ROOT/bin/pyenv" versions 2>/dev/null | grep -q '3\.12\.8'; then
        log "pyenv: Python 3.12.8 already present"
    else
        log "pyenv: installing Python 3.12.8 (slow, compiles from source)"
        "$PYENV_ROOT/bin/pyenv" install 3.12.8
    fi
    "$PYENV_ROOT/bin/pyenv" global 3.12.8
}

step_nvm() {
    if [[ -d "$HOME/.nvm" ]]; then
        log "nvm: already installed, skipping"
        return
    fi
    log "nvm: installing"
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
    export NVM_DIR="$HOME/.nvm"
    # shellcheck disable=SC1091
    [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
    nvm install --lts
}

step_claude() {
    if [[ -d "$HOME/.claude" ]]; then
        log "claude: ~/.claude already exists, skipping (rm it first to re-restore)"
        return
    fi
    if [[ -f "$BACKUP_DIR/claude.tar.gz" ]]; then
        log "claude: restoring ~/.claude from $BACKUP_DIR/claude.tar.gz"
        tar xzf "$BACKUP_DIR/claude.tar.gz" -C "$HOME"
    else
        warn "claude: no backup at $BACKUP_DIR/claude.tar.gz, skipping"
    fi
}

step_shell() {
    log "shell: running oconf install.sh (wires ~/.zshrc to source oconf)"
    "$OCONF_DIR/install.sh"
}

step_summary() {
    cat <<EOF

═══════════════════════════════════════════════════════════════
 post-install complete.

 Next manual steps:

   1. Make zsh your default shell (only takes effect on next login):
        chsh -s "\$(which zsh)"
      Then log out and back in.

   2. In a NEW terminal, verify:
        type codoo                 # python script, on PATH via oconf/bin
        which odoo-bin             # alias from oconf/shell/aliases.sh
        starship --version
        pyenv version              # 3.12.8

   3. Verify GitHub SSH:
        ssh -T git@github.com

   4. Rehydrate odoo-psae repos (377 customer/project clones):
        $OCONF_DIR/odoo-psae-rehydrate/rehydrate.sh

   5. Re-clone main Odoo repos (in a zsh shell so 'pull_odoo_git' is loaded):
        mkdir -p ~/ODOO/src && cd ~/ODOO/src
        pull_odoo_git
        cd odoo          && git checkout 19.0
        cd ../enterprise && git checkout 19.0
        cd ../design-themes && git checkout 19.0

   6. Restore Postgres + Odoo filestore (not handled here):
        sudo -u postgres createuser -s "\$USER"
        psql postgres < $BACKUP_DIR/pg_dumpall_*.sql
        tar xzf $BACKUP_DIR/filestore.tar.gz -C ~/

   7. Install Odoo Python deps:
        cd ~/ODOO/src/odoo && pip install -r requirements.txt

═══════════════════════════════════════════════════════════════
EOF
}

ALL_STEPS=(apt zoxide starship ssh pyenv nvm claude shell summary)

main() {
    local steps=("${ALL_STEPS[@]}")
    if (( $# > 0 )); then
        steps=("$@")
    fi
    for s in "${steps[@]}"; do
        case "$s" in
            apt|zoxide|starship|ssh|pyenv|nvm|claude|shell|summary) "step_$s" ;;
            *) fail "Unknown step: $s (valid: ${ALL_STEPS[*]})" ;;
        esac
    done
}

main "$@"
