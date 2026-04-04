-- Add discount and seller association fields to products table
-- This migration adds support for product-specific discounts and better seller tracking

ALTER TABLE products ADD COLUMN IF NOT EXISTS discount_percentage DECIMAL(5,2) DEFAULT 0 CHECK (discount_percentage >= 0 AND discount_percentage <= 100);
ALTER TABLE products ADD COLUMN IF NOT EXISTS discount_start_date TIMESTAMP;
ALTER TABLE products ADD COLUMN IF NOT EXISTS discount_end_date TIMESTAMP;

-- Create index for querying discounted products
CREATE INDEX IF NOT EXISTS idx_products_discount_active ON products(discount_percentage, discount_start_date, discount_end_date) WHERE discount_percentage > 0;
