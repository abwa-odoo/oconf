function pull_odoo_git --description 'Fetch ODOO Git'
    git clone git@github.com:odoo/odoo.git
    git clone git@github.com:odoo/enterprise.git
    git clone git@github.com:odoo/design-themes.git
    return
end
