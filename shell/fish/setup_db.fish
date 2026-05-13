function setup_db
	dropdb $argv[1]
	echo "DROPPED "$argv[1]
	createdb $argv[1]
	echo "CREATED "$argv[1]
	extract_db $argv[1] $argv[2]
	echo "EXTRACTED "$argv[2]
	psql $argv[1] < ~/ODOO/src/psae-data/$argv[1]/dump.sql
	echo "SET UP "$argv[1]
	rm -r ~/ODOO/src/psae-data/filestore/$argv[1]
	cp -r ~/ODOO/src/psae-data/$argv[1]/filestore ~/ODOO/src/psae-data/filestore/$argv[1]
	refresh_db $argv[1] 
	echo "DONE SETTING UP "$argv[1]
end
