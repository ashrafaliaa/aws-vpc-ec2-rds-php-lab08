-- ============================================================================
-- Lab 08: CRUD Verification & Real-Time Web Refresh Queries
-- ============================================================================

USE companydb;

-- 1. READ all records
SELECT * FROM products;

-- 2. UPDATE stock quantity for product_id = 1
UPDATE products
SET quantity = 15
WHERE product_id = 1;

-- 3. READ with filter condition
SELECT product_name, price, quantity
FROM products
WHERE quantity > 10;

-- 4. DELETE test record (Gift Box)
DELETE FROM products
WHERE product_id = 3;

-- 5. Verify table state prior to web deployment
SELECT * FROM products;

-- 6. Step 11 Live Database Update Verification (reflected immediately in browser)
UPDATE products
SET quantity = 25
WHERE product_id = 2;

SELECT * FROM products;
