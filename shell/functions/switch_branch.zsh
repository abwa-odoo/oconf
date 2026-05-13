switch_branch() {
    local branch=${@[-1]}
    cd /home/abwa/ODOO/"$branch"/odoo && git checkout "$branch" && git pull && find . -name '*.pyc' -delete && git clean -df
    cd /home/abwa/ODOO/"$branch"/enterprise && git checkout "$branch" && git pull && find . -name '*.pyc' -delete && git clean -df
    cd /home/abwa/ODOO/"$branch"/design-themes && git checkout "$branch" && git pull && find . -name '*.pyc' -delete && git clean -df
}
