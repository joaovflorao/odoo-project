#!/bin/bash

until pg_isready -h db -p 5432 -U odoo; do
  echo "Waiting Postgres..."
  sleep 2
done

if psql -h db -U odoo -d devel -c "SELECT 1 FROM ir_module_module LIMIT 1" > /dev/null 2>&1; then
    echo ">>> Database already initialized. Skipping."
else
    echo ">>> Database not initialized. Installing base module...."
    /opt/odoo/custom/src/odoo/odoo-bin -d devel -i base --stop-after-init --db_host=db --db_user=odoo --db_password=odoopassword
    echo ">>> Installation completed successfully."
fi
