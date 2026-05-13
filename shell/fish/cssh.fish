function cssh --description 'Open Cursor on a remote folder via VS Code Remote SSH'
    # Usage: cssh <user@host|host> [remote_path]
    if test (count $argv) -lt 1
        echo "Usage: cssh <user@host|host> [remote_path]" >&2
        return 1
    end

    set -l target $argv[1]
    set -l remote_path "/home/odoo/src"
    if test (count $argv) -ge 2
        set remote_path $argv[2]
    end

    # VS Code Remote URI uses the SSH 'host' label (no user@)
    set -l host $target
    if string match -rq '^[^@]+@.+$' -- $target
        set host (string replace -r '^[^@]+@' '' -- $target)
    end

    # Build the vscode-remote URI
    set -l uri "vscode-remote://ssh-remote+$host$remote_path"

    # Fire up Cursor
    command cursor --folder-uri $uri
end
