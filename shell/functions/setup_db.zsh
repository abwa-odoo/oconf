setup_db() {
    dropdb "$1"
    echo "DROPPED $1"
    createdb "$1"
    echo "CREATED $1"
    extract_db "$1" "$2"
    echo "EXTRACTED $2"
    psql "$1" < ~/ODOO/src/psae-data/"$1"/dump.sql
    echo "SET UP $1"
    rm -r ~/ODOO/src/psae-data/filestore/"$1"
    cp -r ~/ODOO/src/psae-data/"$1"/filestore ~/ODOO/src/psae-data/filestore/"$1"
    refresh_db "$1"
    echo "DONE SETTING UP $1"
}
