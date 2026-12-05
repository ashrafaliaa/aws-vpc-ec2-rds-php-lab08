-- ============================================================================
-- Lab 08: Amazon RDS MySQL Schema Definition
-- Database: companydb
-- ============================================================================

CREATE DATABASE IF NOT EXISTS companydb
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE companydb;

CREATE TABLE IF NOT EXISTS products (
  product_id   INT AUTO_INCREMENT PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  category     VARCHAR(50),
  price        DECIMAL(10, 2) NOT NULL,
  quantity     INT NOT NULL
);
