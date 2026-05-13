function refresh_db --description 'Refreshes selected database refresh_db <db_name>'
	psql $argv[1] < ~/ODOO/scripts/clean_database.sql
	# odev clean $argv[1]
end
