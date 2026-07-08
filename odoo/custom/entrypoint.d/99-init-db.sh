#!/bin/bash
set -e

MODULES="${INITDB_MODULES:-base}"

echo ">>> Checking if database needs initialization..."
click-odoo-initdb -m ${MODULES} --no-demo --unless-initialized -n "${PGDATABASE:-devel}" --no-cache
echo ">>> Database initialization check complete."
