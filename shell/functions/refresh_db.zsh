refresh_db() {
    psql "$1" < ~/ODOO/scripts/clean_database.sql
}
