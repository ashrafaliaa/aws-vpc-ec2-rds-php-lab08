# Part C — Secure PHP Web Application Deployment & Live Verification (Steps 9–11)

This guide covers deploying the PHP frontend on EC2, isolating database credentials outside the Apache public web root, and verifying real-time updates from RDS.

---

## Step 9: Configure Server-Side Connection & PHP Frontend

### 1. Security Isolation Architecture
Database credentials are stored in `/var/www/config/db.php`—**outside** `/var/www/html`—so Apache never serves raw source code or credentials over HTTP even if PHP processing is interrupted.

| Path | Owner : Group | Permissions | Purpose |
| :--- | :--- | :--- | :--- |
| `/var/www/config` | `root:apache` | `750` (`drwxr-x---`) | Restricted configuration directory |
| `/var/www/config/db.php` | `root:apache` | `640` (`-rw-r-----`) | RDS connection credentials (`mysqli`) |
| `/var/www/html/rds-demo` | `root:apache` | `755` (`drwxr-xr-x`) | Public web application directory |
| `/var/www/html/rds-demo/index.php` | `root:apache` | `644` (`-rw-r--r--`) | Inventory HTML/PHP frontend |

### 2. Deploy Configuration & Application Files

```bash
sudo mkdir -p /var/www/config /var/www/html/rds-demo
```

1. Copy `app/config/db.example.php` to `/var/www/config/db.php` and populate your `$host` endpoint and `$pass` password.
2. Copy `app/public/index.php` to `/var/www/html/rds-demo/index.php`.
3. Enforce permissions and restart services:

```bash
sudo chown -R root:apache /var/www/config
sudo chmod 750 /var/www/config
sudo chmod 640 /var/www/config/db.php

sudo chown -R root:apache /var/www/html/rds-demo
sudo find /var/www/html/rds-demo -type d -exec chmod 755 {} \;
sudo find /var/www/html/rds-demo -type f -exec chmod 644 {} \;

sudo systemctl restart php-fpm httpd
```

4. Verify that the `apache` user can execute `db.php` cleanly:

```bash
sudo -u apache php -r "require '/var/www/config/db.php'; echo 'Connected successfully';"
```

---

## Step 10: Test Live Website in Browser

Open a web browser and navigate to your EC2 instance's Public IPv4 address over HTTP:

```text
http://<YOUR-EC2-PUBLIC-IP>/rds-demo/
```

**Verification Checkpoint:** The browser renders **Swat Valley Honey & Co. — Inventory from Amazon RDS** with live rows queried from `companydb.products`.

---

## Step 11: Live Database Update Verification

1. Update the stock quantity for `Acacia Honey 250g` (`product_id = 2`) directly inside Amazon RDS:
   ```bash
   mysql -h <YOUR-RDS-ENDPOINT> -P 3306 -u dbadmin -p \
     -e "USE companydb; UPDATE products SET quantity = 25 WHERE product_id = 2; SELECT * FROM products;"
   ```
2. Refresh `http://<YOUR-EC2-PUBLIC-IP>/rds-demo/` in your browser (`F5`).

**Verification Checkpoint:** The **Quantity** cell for `Acacia Honey 250g` updates immediately from `8` to **`25`**, proving dynamic end-to-end database connectivity.
