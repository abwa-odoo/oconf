function switch_branch --description 'Switch ODOO Branch'
    cd /home/abwa/ODOO/$argv[(count $argv)]/enterprise && git checkout $argv[(count $argv)] && git pull && find . -name \*.pyc -delete && git clean -df
    cd /home/abwa/ODOO/$argv[(count $argv)]/design-themes && git checkout $argv[(count $argv)] && git pull && find . -name \*.pyc -delete && git clean -df
    cd /home/abwa/ODOO/$argv[(count $argv)]/odoo && git checkout $argv[(count $argv)] && git pull && find . -name \*.pyc -delete && git clean -df
    return
end
