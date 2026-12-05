<?php
/**
 * Amazon RDS MySQL Database Configuration Template
 *
 * Deployment Instructions:
 * 1. Copy this file to /var/www/config/db.php on your EC2 web server.
 * 2. Replace $host and $pass with your private RDS endpoint and master password.
 * 3. Enforce strict ownership and permissions:
 *      sudo chown root:apache /var/www/config/db.php
 *      sudo chmod 640 /var/www/config/db.php
 *      sudo chmod 750 /var/www/config
 */

$host = 'cs471-mysql-db.xxxxxxxxxxxx.us-east-1.rds.amazonaws.com';
$db   = 'companydb';
$user = 'dbadmin';
$pass = 'CHANGE_ME_STRONG_PASSWORD';
$port = 3306;

$conn = new mysqli($host, $user, $pass, $db, $port);
if ($conn->connect_error) {
    error_log('Database connection failed: ' . $conn->connect_error);
    http_response_code(500);
    exit('Database connection failed. Contact administrator.');
}

$conn->set_charset('utf8mb4');
?>
