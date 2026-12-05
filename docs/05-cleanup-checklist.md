# AWS Resource Teardown & Cleanup Checklist

To avoid ongoing hourly charges after completing Lab 08, delete AWS resources in **reverse dependency order**:

1. **Delete the Amazon RDS Instance (`cs471-mysql-db`):**
   - Open **RDS → Databases**, select `cs471-mysql-db`, and click **Actions → Delete**.
   - Uncheck **Create final snapshot** and **Retain automated backups**.
   - Type `delete me` and confirm. Wait 3–5 minutes until the instance disappears.
2. **Terminate the EC2 Web Server (`cs471-web-server`):**
   - Open **EC2 → Instances**, select `cs471-web-server`, and click **Instance state → Terminate (delete) instance**.
3. **Delete the DB Subnet Group (`cs471-private-db-subnet-group`):**
   - Open **RDS → Subnet groups**, select `cs471-private-db-subnet-group`, and click **Delete**.
4. **Delete Security Groups (`cs471-rds-mysql-sg` then `cs471-ec2-web-sg`):**
   - Open **EC2 → Security Groups**, delete `cs471-rds-mysql-sg` first (since it references `cs471-ec2-web-sg`), then delete `cs471-ec2-web-sg`.
5. **Delete the Custom VPC (`cs471-lab-vpc`):**
   - Open **VPC → Your VPCs**, select `cs471-lab-vpc`, and click **Actions → Delete VPC** (automatically removes associated subnets, route tables, and Internet Gateway).
