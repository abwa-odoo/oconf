function extract_db
	rm -r ~/ODOO/src/psae-data/$argv[1]
	unzip $argv[2] -d ~/ODOO/src/psae-data/$argv[1]
	mv $argv[2] ~/ODOO/src/psae-data/dump/
end
