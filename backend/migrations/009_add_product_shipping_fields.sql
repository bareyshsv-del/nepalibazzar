-- Migration: 009_add_product_shipping_fields.sql
-- Description: Add minimum order quantity and shipping weight fields to products
-- Created: 2026-02-24

ALTER TABLE products ADD COLUMN IF NOT EXISTS minimum_order_qty INT DEFAULT 1;
ALTER TABLE products ADD COLUMN IF NOT EXISTS shipping_weight_kg DECIMAL(10,3) DEFAULT 0;

-- Create index for querying by minimum order quantity
CREATE INDEX IF NOT EXISTS idx_products_min_order_qty ON products(minimum_order_qty);
CREATE INDEX IF NOT EXISTS idx_products_weight ON products(shipping_weight_kg);
