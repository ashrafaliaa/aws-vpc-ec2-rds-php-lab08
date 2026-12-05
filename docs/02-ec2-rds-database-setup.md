# Part B — EC2 Web Server Provisioning & RDS SQL Operations (Steps 6–8)

This guide covers installing the web/database software stack on Amazon Linux 2023, verifying private network connectivity to RDS on port `3306`, and executing SQL CRUD operations.

---

## Step 6: Prepare the EC2 Web Server

Connect to `cs471-web-server` via **EC2 Instance Connect** (or SSH) and install Apache (`httpd`), PHP, the native MySQL driver (`php-mysqlnd`), and the MariaDB command-line client:

```bash
sudo dnf update -y
sudo dnf install -y httpd php php-mysqlnd mariadb105
sudo systemctl enable --now httpd
```

Verify the installed runtime versions and service health:

```bash
php -v
mysql --version
sudo systemctl status httpd --no-pager
```

*(Alternatively, run `bash scripts/setup_webserver.sh` from this repository.)*

---

## Step 7: Test Connectivity & Authenticate into RDS MySQL

1. **(Optional) Verify TCP port `3306` reachability:**
   ```bash
   nc -vz <YOUR-RDS-ENDPOINT> 3306
   ```

2. **Connect to the private RDS MySQL instance:**
   ```bash
   mysql -h <YOUR-RDS-ENDPOINT> -P 3306 -u dbadmin -p
   ```
   Enter your `dbadmin` master password when prompted.

> **Note on Amazon Linux 2023 Client:** The `mariadb105` client uses `--ssl-verify-server-cert` rather than Oracle MySQL's `--ssl-mode=VERIFY_IDENTITY`. Standard connections over private VPC subnets work directly with the command above.

---

## Step 8: Create Schema, Seed Data & Run CRUD Operations

Execute the SQL scripts in `sql/` (or paste directly into the `MySQL>` prompt):

```sql
CREATE DATABASE IF NOT EXISTS companydb;
USE companydb;

CREATE TABLE products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  category VARCHAR(50),
  price DECIMAL(10,2) NOT NULL,
  quantity INT NOT NULL
);

INSERT INTO products (product_name, category, price, quantity) VALUES
  ('Wildflower Honey 500g', 'Honey', 1850.00, 12),
  ('Acacia Honey 250g', 'Honey', 1100.00, 8),
  ('Gift Box', 'Packaging', 250.00, 20);

-- Read all records
SELECT * FROM products;

-- Update product quantity
UPDATE products SET quantity = 15 WHERE product_id = 1;

-- Conditional read
SELECT product_name, price, quantity FROM products WHERE quantity > 10;

-- Delete test row
DELETE FROM products WHERE product_id = 3;

-- Exit session
EXIT;
```
