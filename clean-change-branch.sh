#! /bin/bash
# Switch odoo version
cd /home/abwa/ODOO/src/enterprise && git stash && git checkout $1 && git pull && find . -name \*.pyc -delete && git clean -df
cd /home/abwa/ODOO/src/odoo && git stash && git checkout $1 && git pull && find . -name \*.pyc -delete && git clean -df
cd /home/abwa/ODOO/src/odoo-psae/psae-internal && git stash && git checkout $1 && git pull && find . -name \*.pyc -delete && git clean -df
