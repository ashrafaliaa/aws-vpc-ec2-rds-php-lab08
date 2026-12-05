#!/usr/bin/env bash
# ============================================================================
# Lab 08 — Step 9: Deploy PHP Application & Harden File Permissions
# Usage:
#   RDS_ENDPOINT="cs471-mysql-db.xxxx.us-east-1.rds.amazonaws.com" \
#   RDS_PASSWORD="YourStrongPassword" \
#   bash scripts/deploy_app.sh
# ============================================================================
set -euo pipefail

RDS_ENDPOINT="${RDS_ENDPOINT:?Error: Set RDS_ENDPOINT environment variable first}"
RDS_PASSWORD="${RDS_PASSWORD:?Error: Set RDS_PASSWORD environment variable first}"
RDS_DB="${RDS_DB:-companydb}"
RDS_USER="${RDS_USER:-dbadmin}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo "[1/5] Creating secure configuration directory and public web root..."
sudo mkdir -p /var/www/config /var/www/html/rds-demo

echo "[2/5] Writing database credentials to /var/www/config/db.php..."
sudo tee /var/www/config/db.php > /dev/null <<EOF
<?php
\$host = '${RDS_ENDPOINT}';
\$db   = '${RDS_DB}';
\$user = '${RDS_USER}';
\$pass = '${RDS_PASSWORD}';
\$port = 3306;

\$conn = new mysqli(\$host, \$user, \$pass, \$db, \$port);
if (\$conn->connect_error) {
    error_log('Database connection failed: ' . \$conn->connect_error);
    http_response_code(500);
    exit('Database connection failed. Contact administrator.');
}
\$conn->set_charset('utf8mb4');
?>
EOF

echo "[3/5] Deploying index.php to /var/www/html/rds-demo/index.php..."
sudo cp "${REPO_ROOT}/app/public/index.php" /var/www/html/rds-demo/index.php

echo "[4/5] Applying least-privilege ownership and permissions..."
sudo chown -R root:apache /var/www/config
sudo chmod 750 /var/www/config
sudo chmod 640 /var/www/config/db.php

sudo chown -R root:apache /var/www/html/rds-demo
sudo find /var/www/html/rds-demo -type d -exec chmod 755 {} \;
sudo find /var/www/html/rds-demo -type f -exec chmod 644 {} \;

echo "[5/5] Restarting PHP-FPM and Apache services..."
if systemctl list-unit-files | grep -q '^php-fpm.service'; then
    sudo systemctl restart php-fpm
fi
sudo systemctl restart httpd

echo "Deployment complete. Test URL: http://$(curl -s http://checkip.amazonaws.com)/rds-demo/"
