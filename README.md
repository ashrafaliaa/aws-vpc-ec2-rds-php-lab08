# AWS VPC, EC2 & Private RDS MySQL Integration with PHP

![AWS](https://img.shields.io/badge/AWS-VPC%20%7C%20EC2%20%7C%20RDS-FF9900?style=flat-square&logo=amazon-aws&logoColor=white)
![OS](https://img.shields.io/badge/OS-Amazon%20Linux%202023-232F3E?style=flat-square&logo=linux&logoColor=white)
![Database](https://img.shields.io/badge/Database-MySQL%208.4-4479A1?style=flat-square&logo=mysql&logoColor=white)
![Backend](https://img.shields.io/badge/Stack-Apache%20%2B%20PHP%208.5-777BB4?style=flat-square&logo=php&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

A complete, production-structured reference implementation and deployment guide for **Cloud Computing Lab 08**: hosting a dynamic PHP web application (**Swat Valley Honey & Co.**) on a public **Amazon EC2** web server connected over private VPC networking to an isolated **Amazon RDS MySQL** database.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Repository Structure](#repository-structure)
3. [AWS Infrastructure Specifications](#aws-infrastructure-specifications)
4. [End-to-End Deployment Workflow](#end-to-end-deployment-workflow)
5. [Security Design & Credential Isolation](#security-design--credential-isolation)
6. [Documentation Index](#documentation-index)
7. [Author & Academic Metadata](#author--academic-metadata)

---

## Architecture Overview

The infrastructure enforces strict network segmentation inside a custom VPC (`10.0.0.0/16`) spanning two Availability Zones (`us-east-1a` and `us-east-1b`). The web tier resides in a public subnet, while the relational database tier is locked inside private subnets with **Public Access disabled** and inbound traffic restricted exclusively to the EC2 security group on TCP port `3306`.

```text
+-----------------------------------------------------------------------------------+
| AWS Cloud — Region: us-east-1 (N. Virginia)                                       |
| VPC: cs471-lab-vpc (10.0.0.0/16)                                                  |
|                                                                                   |
|   [ Internet User ]                                                               |
|          |                                                                        |
|          | HTTP (TCP Port 80)                                                     |
|          v                                                                        |
|  +---------------------------------------+                                        |
|  | Public Subnet (us-east-1a)            |                                        |
|  | cs471-lab-subnet-public1 (10.0.0.0/20)|                                        |
|  |                                       |                                        |
|  |  +---------------------------------+  |                                        |
|  |  | EC2: cs471-web-server (t3.micro)|  |                                        |
|  |  | OS: Amazon Linux 2023           |  |                                        |
|  |  | Stack: Apache + PHP + mysqli    |  |                                        |
|  |  | SG: cs471-ec2-web-sg (22, 80)   |  |                                        |
|  |  +---------------------------------+  |                                        |
|  +-------------------|-------------------+                                        |
|                      |                                                            |
|                      | MySQL Protocol (TCP Port 3306)                             |
|                      | Source restricted to SG: cs471-ec2-web-sg                  |
|                      v                                                            |
|  +-----------------------------------------------------------------------------+  |
|  | Private DB Subnet Group: cs471-private-db-subnet-group                      |  |
|  |  +-----------------------------------+   +-------------------------------+  |  |
|  |  | Private Subnet 1 (us-east-1a)     |   | Private Subnet 2 (us-east-1b) |  |  |
|  |  | 10.0.128.0/20                     |   | 10.0.144.0/20                 |  |  |
|  |  |                                   |   |                               |  |  |
|  |  | +-------------------------------+ |   |                               |  |  |
|  |  | | RDS: cs471-mysql-db           | |   |                               |  |  |
|  |  | | Engine: MySQL 8.4 (t4g.micro) | |   |                               |  |  |
|  |  | | Schema: companydb             | |   |                               |  |  |
|  |  | | Public Access: No             | |   |                               |  |  |
|  |  | | SG: cs471-rds-mysql-sg (3306) | |   |                               |  |  |
|  |  | +-------------------------------+ |   |                               |  |  |
|  |  +-----------------------------------+   +-------------------------------+  |  |
|  +-----------------------------------------------------------------------------+  |
+-----------------------------------------------------------------------------------+
```

---

## Repository Structure

```text
aws-vpc-ec2-rds-php-lab08/
├── README.md                          # Project overview, architecture diagram & quickstart workflow
├── LICENSE                            # MIT License
├── .gitignore                         # Excludes db.php credentials, .env files & PEM keys
├── docs/
│   ├── 01-aws-infrastructure-setup.md # Part A: VPC, Subnets, EC2, Security Groups & RDS setup (Steps 1–5)
│   ├── 02-ec2-rds-database-setup.md   # Part B: LAMP stack setup, MySQL connection & CRUD SQL (Steps 6–8)
│   ├── 03-php-webapp-deployment.md    # Part C: PHP deployment, file permissions & browser verification (Steps 9–11)
│   ├── 04-troubleshooting-guide.md    # Root-cause fixes for common Linux 2023, PHP-FPM & RDS issues
│   └── 05-cleanup-checklist.md        # Reverse-dependency teardown checklist to prevent AWS charges
├── app/
│   ├── config/
│   │   └── db.example.php             # Sanitized RDS MySQL connection template
│   └── public/
│       └── index.php                  # Frontend PHP inventory table (Swat Valley Honey & Co.)
├── sql/
│   ├── 01_schema.sql                  # Database (companydb) and products table schema
│   ├── 02_seed_data.sql               # Initial product inventory records
│   └── 03_crud_operations.sql         # Lab CRUD verification & live update queries
└── scripts/
    ├── setup_webserver.sh             # Automated Apache, PHP & MariaDB client setup script
    └── deploy_app.sh                  # Automated deployment & least-privilege permissions script
```

---

## AWS Infrastructure Specifications

| Component | Resource Name | Configuration Summary |
| :--- | :--- | :--- |
| **VPC** | `cs471-lab-vpc` | CIDR `10.0.0.0/16` in `us-east-1` with DNS hostnames & resolution enabled |
| **Subnets** | 2 Public + 2 Private | Public (`us-east-1a`, `us-east-1b`) for web tier; Private (`10.0.128.0/20`, `10.0.144.0/20`) for DB tier |
| **EC2 Instance** | `cs471-web-server` | `t3.micro`, Amazon Linux 2023, Public IP enabled, Security Group `cs471-ec2-web-sg` (Ports `22`, `80`) |
| **RDS Security Group** | `cs471-rds-mysql-sg` | Allows inbound TCP `3306` **only** from `cs471-ec2-web-sg`; blocks all public access |
| **DB Subnet Group** | `cs471-private-db-subnet-group` | Groups both private subnets across `us-east-1a` and `us-east-1b` |
| **RDS Instance** | `cs471-mysql-db` | MySQL 8.4, `db.t4g.micro`, `20 GiB` GP2, Single-AZ, Public Access `No`, initial DB `companydb` |

---

## End-to-End Deployment Workflow

### Phase 1: Provision AWS Infrastructure (Steps 1–5)
1. Verify `cs471-lab-vpc` and its 4 subnets across `us-east-1a` and `us-east-1b`.
2. Launch `cs471-web-server` (`t3.micro`, Amazon Linux 2023) in `cs471-lab-subnet-public1-us-east-1a` with HTTP (`80`) and SSH (`22`) open.
3. Create `cs471-rds-mysql-sg` allowing TCP `3306` exclusively from `cs471-ec2-web-sg`.
4. Create `cs471-private-db-subnet-group` containing both private subnets.
5. Launch `cs471-mysql-db` (MySQL 8.4, **Full configuration**, Public access **No**, initial database `companydb`) and copy its DNS endpoint.
> Detailed instructions: [`docs/01-aws-infrastructure-setup.md`](docs/01-aws-infrastructure-setup.md)

### Phase 2: Provision Web Server & Initialize Database (Steps 6–8)
1. Connect to EC2 via EC2 Instance Connect and run the setup script:
   ```bash
   bash scripts/setup_webserver.sh
   ```
2. Log in to the private RDS database from EC2:
   ```bash
   mysql -h <YOUR-RDS-ENDPOINT> -P 3306 -u dbadmin -p
   ```
3. Initialize the schema, seed inventory data, and verify CRUD operations using [`sql/01_schema.sql`](sql/01_schema.sql), [`sql/02_seed_data.sql`](sql/02_seed_data.sql), and [`sql/03_crud_operations.sql`](sql/03_crud_operations.sql).
> Detailed instructions: [`docs/02-ec2-rds-database-setup.md`](docs/02-ec2-rds-database-setup.md)

### Phase 3: Deploy PHP Application & Verify Live Updates (Steps 9–11)
1. Deploy `/var/www/config/db.php` and `/var/www/html/rds-demo/index.php` with hardened permissions:
   ```bash
   RDS_ENDPOINT="<YOUR-RDS-ENDPOINT>" RDS_PASSWORD="<YOUR-DB-PASSWORD>" bash scripts/deploy_app.sh
   ```
2. Open `http://<YOUR-EC2-PUBLIC-IP>/rds-demo/` in a browser to verify live inventory rendering.
3. Execute `UPDATE products SET quantity = 25 WHERE product_id = 2;` in RDS and refresh the browser to verify real-time synchronization.
> Detailed instructions: [`docs/03-php-webapp-deployment.md`](docs/03-php-webapp-deployment.md)

---

## Security Design & Credential Isolation

- **Zero Public Database Exposure:** `cs471-mysql-db` has no public IP address and resides solely in private subnets without an Internet Gateway route.
- **Security Group Chaining:** Inbound rule on `cs471-rds-mysql-sg` references the EC2 security group ID (`sg-0625c09d803de7f08`) rather than static IP addresses.
- **Out-of-Web-Root Secrets:** Database credentials live in `/var/www/config/db.php` (`root:apache`, `0640`), completely outside Apache's `/var/www/html` document root, and are excluded from version control via `.gitignore`.
- **XSS & Error Hardening:** `index.php` escapes all database output with `htmlspecialchars(..., ENT_QUOTES, 'UTF-8')`, while `db.php` logs internal connection diagnostics to server logs rather than exposing stack traces to end users.

---

## Documentation Index

- [`docs/01-aws-infrastructure-setup.md`](docs/01-aws-infrastructure-setup.md) — VPC, Subnets, EC2, Security Groups & Private RDS setup
- [`docs/02-ec2-rds-database-setup.md`](docs/02-ec2-rds-database-setup.md) — Apache/PHP/MariaDB installation & SQL CRUD walkthrough
- [`docs/03-php-webapp-deployment.md`](docs/03-php-webapp-deployment.md) — Secure PHP deployment, permissions & live browser testing
- [`docs/04-troubleshooting-guide.md`](docs/04-troubleshooting-guide.md) — Real-world troubleshooting log & resolutions
- [`docs/05-cleanup-checklist.md`](docs/05-cleanup-checklist.md) — Step-by-step AWS resource teardown guide

---

## Author & Academic Metadata

- **Student:** Ashraf Ali (`BSCS-B 2024` | NUtech ID: `F24605075`)
- **Institution:** National University of Technology (NUTECH)
- **Course:** Cloud Computing Lab — Lab 08
- **Instructor:** Lab Mam Memona Ijaz
