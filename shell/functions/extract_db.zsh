extract_db() {
    rm -r ~/ODOO/src/psae-data/"$1"
    unzip "$2" -d ~/ODOO/src/psae-data/"$1"
    mv "$2" ~/ODOO/src/psae-data/dump/
}
