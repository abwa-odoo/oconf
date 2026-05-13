cssh() {
    if (( $# < 1 )); then
        echo "Usage: cssh <user@host|host> [remote_path]" >&2
        return 1
    fi
    local target=$1
    local remote_path=${2:-/home/odoo/src}
    local host=${target#*@}
    command cursor --folder-uri "vscode-remote://ssh-remote+${host}${remote_path}"
}
