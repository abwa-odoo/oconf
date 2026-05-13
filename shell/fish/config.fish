if status is-interactive
    # Commands to run in interactive sessions can go here
end

alias TRIGRAM="ABWA"
alias odoo-bin="/home/abwa/ODOO/src/odoo/odoo-bin"
alias odoo-export="cd /home/abwa/ODOO/scripts/psbe-ps-tech-tools && ./export.py"
alias cb="cd /home/abwa/ODOO/scripts/oconf && ./clean-change-branch.sh"
bass source ~/.nvm/nvm.sh --no-use

# pyenv init
if command -v pyenv 1>/dev/null 2>&1
  pyenv init - | source
end


# pyenv init
if command -v pyenv 1>/dev/null 2>&1
  pyenv init --path | source
end

zoxide init fish | source

