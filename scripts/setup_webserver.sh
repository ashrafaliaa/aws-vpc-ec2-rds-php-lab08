#!/usr/bin/env bash
# ============================================================================
# Lab 08 — Step 6: Provision Apache, PHP, and MariaDB Client on Amazon Linux 2023
# Usage: bash scripts/setup_webserver.sh
# ============================================================================
set -euo pipefail

echo "[1/4] Updating system packages..."
sudo dnf update -y

echo "[2/4] Installing Apache (httpd), PHP, php-mysqlnd, and MariaDB client..."
sudo dnf install -y httpd php php-mysqlnd mariadb105

echo "[3/4] Enabling and starting Apache and PHP-FPM services..."
sudo systemctl enable --now httpd
if systemctl list-unit-files | grep -q '^php-fpm.service'; then
    sudo systemctl enable --now php-fpm
fi

echo "[4/4] Verifying installed versions and Apache status..."
php -v
mysql --version
sudo systemctl status httpd --no-pager

echo "Web server provisioning completed successfully."
