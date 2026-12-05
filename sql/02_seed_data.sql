-- ============================================================================
-- Lab 08: Sample Inventory Data (Swat Valley Honey & Co.)
-- ============================================================================

USE companydb;

INSERT INTO products (product_name, category, price, quantity) VALUES
  ('Wildflower Honey 500g', 'Honey',     1850.00, 12),
  ('Acacia Honey 250g',     'Honey',     1100.00,  8),
  ('Gift Box',              'Packaging',  250.00, 20);
