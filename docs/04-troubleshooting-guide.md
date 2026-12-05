# Troubleshooting Log & Lessons Learned

During deployment on Amazon Linux 2023 and AWS RDS, several real-world configuration issues were encountered and resolved:

| Issue / Error Message | Root Cause | Resolution |
| :--- | :--- | :--- |
| **RDS Console defaulted to Aurora PostgreSQL (`Serverless*`)** | Clicking **Express configuration** under *Create database* launches an Aurora PostgreSQL cluster instead of MySQL. | Exit the Express wizard, click the **Create database** dropdown, and select **Full configuration** → **MySQL**. |
| `mysql: unknown variable 'ssl-mode=VERIFY_IDENTITY'` | Amazon Linux 2023's `mariadb105` package installs the MariaDB client, which does not support Oracle MySQL's `--ssl-mode` option. | Connect directly with `mysql -h <endpoint> -P 3306 -u dbadmin -p` (or use `--ssl-verify-server-cert` if validating the RDS CA bundle). |
| **HTTP `500 Internal Server Error` on `/rds-demo/`** | Placeholder password in `/var/www/config/db.php` caused `mysqli` authentication to fail; Amazon Linux 2023 runs PHP via `php-fpm`. | Update `$pass` in `/var/www/config/db.php`, check `/var/log/php-fpm/www-error.log`, and restart both `php-fpm` and `httpd`. |
| `-bash: !': event not found` | Bash interprets `!` inside double-quoted strings (`"..."`) as interactive history expansion. | Wrap passwords containing `!` in single quotes (`'...'`) or avoid `!` inside double-quoted `php -r "..."` test commands. |
| `Failed to open stream: Permission denied` for `db.php` | `/var/www/config` or `db.php` remained owned by `root:root` with restrictive permissions, blocking the `apache` worker user. | Run `sudo chown -R root:apache /var/www/config && sudo chmod 750 /var/www/config && sudo chmod 640 /var/www/config/db.php`. |
| **Browser shows "This site can't be reached"** | Browser automatically upgraded the address to `https://` (port `443`), whereas only HTTP port `80` is configured. | Explicitly enter `http://<EC2-PUBLIC-IP>/rds-demo/` in the address bar. |
