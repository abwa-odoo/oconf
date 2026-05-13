function codoo
    # Usage: codoo [-d DB_NAME] [-v VERSION] [-h]
    # Example: codoo -d mydb -v 17.0 -h
    # -h: Hide (exclude) the psae-internal addons path
    argparse 'd=' 'v=' 'h' -- $argv
    or begin
        echo "codoo: invalid arguments" >&2
        return 2
    end

    # Default base directory
    set -l base_dir "/home/abwa/ODOO/src"

    # If version flag is set, update base directory
    if set -q _flag_v
        set base_dir "/home/abwa/ODOO/$_flag_v"
    end

    # tweak these if your paths change
    set -l dirA "$base_dir/odoo"
    set -l dirB "$base_dir/enterprise"
    set -l dirThemes "$base_dir/design-themes"
    
    # Hardcoded internal path (assumed constant, change if needed)
    set -l dirInternal "/home/abwa/ODOO/src/odoo-psae/psae-internal"

    for d in $dirA $dirB $PWD
        if not test -d $d
            echo "codoo: missing folder: $d" >&2
            return 1
        end
    end

    set -l proj (basename $PWD)
    set -l db $proj
    if set -q _flag_d
        set db $_flag_d
    end

    # Construct the addons path dynamically based on flags
    # Standard paths
    set -l addons_path "\${workspaceFolder:odoo}/addons,\${workspaceFolder:enterprise},$dirThemes"
    
    # Add internal path only if -h (hide) flag is NOT set
    if not set -q _flag_h
        set addons_path "$addons_path,$dirInternal"
    end
    
    # Add current project
    set addons_path "$addons_path,\${workspaceFolder:project}"

    set -l ws "/tmp/$proj.codoo.code-workspace"

    # Write workspace with debug config
    # We dynamically insert the constructed addons_path
    printf '{
  "folders": [
    { "path": "%s", "name": "project" },
    { "path": "%s", "name": "odoo" },
    { "path": "%s", "name": "enterprise" }
  ],
  "settings": {
    "python.defaultInterpreterPath": "/home/abwa/.pyenv/versions/3.12.8/bin/python"
  },
  "launch": {
    "configurations": [
      {
        "name": "Odoo %s",
        "type": "debugpy",
        "request": "launch",
        "program": "${workspaceFolder:odoo}/odoo-bin",
        "python": "/home/abwa/.pyenv/versions/3.12.8/bin/python",
        "cwd": "${workspaceFolder:project}",
        "args": [
          "-d", "%s",
          "--addons-path",
          "%s",
          "--dev", "xml",
        ],
        "console": "integratedTerminal",
        "justMyCode": false
      }
    ]
  }
}
' $PWD $dirA $dirB $db $db $addons_path > $ws

    # if type -q cursor
    #     cursor "$ws"
    # else 
    if type -q code
        code "$ws"
    else
        echo "codoo: neither 'cursor' nor 'code' on PATH. Workspace saved to $ws" >&2
        return 3
    end
end
