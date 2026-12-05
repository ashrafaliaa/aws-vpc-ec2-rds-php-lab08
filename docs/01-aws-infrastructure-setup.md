# Part A — AWS Network, Compute & Private RDS MySQL Setup (Steps 1–5)

This guide walks through provisioning a two-tier AWS architecture inside a custom VPC (`us-east-1`), isolating the Amazon RDS MySQL database inside private subnets while exposing only the Apache/PHP web server to HTTP traffic.

---

## Step 1: VPC & Multi-AZ Subnet Verification

Verify that your custom VPC spans two Availability Zones (`us-east-1a` and `us-east-1b`) with dedicated public and private subnets:

| Resource | Name | Identifier / CIDR | Availability Zone |
| :--- | :--- | :--- | :--- |
| **VPC** | `cs471-lab-vpc` | `vpc-0552b8c809d94be99` (`10.0.0.0/16`) | Regional (`us-east-1`) |
| **Public Subnet 1** | `cs471-lab-subnet-public1-us-east-1a` | `subnet-00bb5c50911a1e6e7` (`10.0.0.0/20`) | `us-east-1a` |
| **Public Subnet 2** | `cs471-lab-subnet-public2-us-east-1b` | `subnet-02a890bc701146fb0` | `us-east-1b` |
| **Private Subnet 1** | `cs471-lab-subnet-private1-us-east-1a` | `subnet-0b09b8de268565bc8` (`10.0.128.0/20`) | `us-east-1a` |
| **Private Subnet 2** | `cs471-lab-subnet-private2-us-east-1b` | `subnet-00f5e719e6cce4da6` (`10.0.144.0/20`) | `us-east-1b` |

**Verification Checkpoint:** All four subnets report `Available` state and map to `cs471-lab-vpc`.

---

## Step 2: Launch the Public EC2 Web Server

Launch an Amazon Linux 2023 web server in the public subnet:

1. **Name:** `cs471-web-server`
2. **AMI:** Amazon Linux 2023 (`ami-03131b864b200af53`, 64-bit x86)
3. **Instance Type:** `t3.micro` (Free tier eligible)
4. **Network Settings:**
   - **VPC:** `cs471-lab-vpc`
   - **Subnet:** `cs471-lab-subnet-public1-us-east-1a`
   - **Auto-assign public IP:** `Enable`
5. **Security Group (`cs471-ec2-web-sg` / `sg-0625c09d803de7f08`):**
   - **Rule 1:** `SSH` (TCP `22`) — Source `0.0.0.0/0` (or restricted to your workstation IP)
   - **Rule 2:** `HTTP` (TCP `80`) — Source `0.0.0.0/0`

**Verification Checkpoint:** Instance `i-0f1207ed566abebbe` reaches `Running` state and receives a Public IPv4 address (e.g., `32.192.193.9`).

---

## Step 3: Create the Private RDS Security Group

Create a dedicated database firewall that rejects all internet traffic and accepts MySQL connections **only** from the EC2 web server security group:

1. Navigate to **EC2 → Security Groups → Create security group**.
2. **Security group name:** `cs471-rds-mysql-sg`
3. **Description:** `Allow MySQL from CS471 EC2 web server only`
4. **VPC:** `cs471-lab-vpc` (`vpc-0552b8c809d94be99`)
5. **Inbound Rules:**
   - **Type:** `MYSQL/Aurora` (TCP Port `3306`)
   - **Source:** Custom → `sg-0625c09d803de7f08` (`cs471-ec2-web-sg`)
6. **Outbound Rules:** All traffic (`0.0.0.0/0`).

**Verification Checkpoint:** Security group `sg-043bdcfe63ad515b3` (`cs471-rds-mysql-sg`) lists exactly one inbound rule referencing `sg-0625c09d803de7f08` on port `3306`.

---

## Step 4: Create the Private DB Subnet Group

Amazon RDS requires a subnet group spanning at least two Availability Zones:

1. Navigate to **Amazon RDS → Subnet groups → Create DB subnet group**.
2. **Name:** `cs471-private-db-subnet-group`
3. **Description:** `Private subnets for CS471 lab`
4. **VPC:** `cs471-lab-vpc` (`vpc-0552b8c809d94be99`)
5. **Availability Zones:** `us-east-1a` and `us-east-1b`
6. **Subnets:** Select **only** the two private subnets:
   - `subnet-0b09b8de268565bc8` (`10.0.128.0/20`)
   - `subnet-00f5e719e6cce4da6` (`10.0.144.0/20`)

**Verification Checkpoint:** `cs471-private-db-subnet-group` shows `Complete` status with 2 private subnets across 2 AZs.

---

## Step 5: Provision the Private RDS MySQL Instance

Launch the managed MySQL database using **Full configuration** (do not use *Express configuration*, which defaults to Aurora PostgreSQL):

| Setting | Configured Value |
| :--- | :--- |
| **Creation Method** | Full configuration (`Standard create`) |
| **Engine Type** | `MySQL` (MySQL 8.4) |
| **Template** | `Free tier` / `Dev/Test` |
| **Deployment Option** | `Single-AZ DB instance deployment (1 instance)` |
| **DB Instance Identifier** | `cs471-mysql-db` |
| **Master Username** | `dbadmin` (Self-managed credentials) |
| **DB Instance Class** | `db.t4g.micro` (2 vCPUs, 1 GiB RAM) |
| **Storage** | General Purpose SSD (`gp2`), `20 GiB` |
| **VPC & Subnet Group** | `cs471-lab-vpc` / `cs471-private-db-subnet-group` |
| **Public Access** | `No` |
| **VPC Security Group** | `cs471-rds-mysql-sg` (`default` removed) |
| **Initial Database Name** | `companydb` |
| **Backup Retention** | `1 day` (Encryption enabled via `aws/rds`) |

**Verification Checkpoint:** Once status transitions from `Creating` to `Available`, copy the DNS endpoint from **Connectivity & security → Endpoint & port** (format: `cs471-mysql-db.xxxxxxxxxxxx.us-east-1.rds.amazonaws.com`).
