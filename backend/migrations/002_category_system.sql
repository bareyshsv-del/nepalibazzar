-- Migration: 002_category_system.sql
-- Description: Create category hierarchy system for product management
-- Created: 2026-01-31

-- ============================================================================
-- CATEGORIES TABLE
-- ============================================================================
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) NOT NULL UNIQUE,
  parent_category_id UUID REFERENCES categories(id) ON DELETE RESTRICT,
  level INT NOT NULL CHECK (level >= 1 AND level <= 3),
  is_active BOOLEAN DEFAULT true,
  display_order INT NOT NULL DEFAULT 0,
  description TEXT,
  icon_name VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT no_circular_reference CHECK (parent_category_id != id)
);

CREATE UNIQUE INDEX idx_categories_name_per_parent ON categories(COALESCE(parent_category_id::text, 'NULL'), LOWER(name));

CREATE INDEX idx_categories_parent ON categories(parent_category_id);
CREATE INDEX idx_categories_is_active ON categories(is_active);
CREATE INDEX idx_categories_level ON categories(level);
CREATE INDEX idx_categories_slug ON categories(slug);
CREATE INDEX idx_categories_display_order ON categories(display_order);

-- ============================================================================
-- CATEGORY AUDIT LOG TABLE
-- ============================================================================
CREATE TABLE category_audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  admin_user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  action VARCHAR(50) NOT NULL CHECK (action IN ('CREATE', 'UPDATE', 'ACTIVATE', 'DEACTIVATE', 'REORDER', 'DELETE_ATTEMPTED')),
  old_values JSONB,
  new_values JSONB,
  reason VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_category_audit_logs_category_id ON category_audit_logs(category_id);
CREATE INDEX idx_category_audit_logs_admin_user_id ON category_audit_logs(admin_user_id);
CREATE INDEX idx_category_audit_logs_created_at ON category_audit_logs(created_at);
CREATE INDEX idx_category_audit_logs_action ON category_audit_logs(action);

-- ============================================================================
-- PRODUCT CATEGORY ASSIGNMENT
-- ============================================================================
-- Add category_id to products table if not exists
ALTER TABLE products ADD COLUMN category_id UUID REFERENCES categories(id) ON DELETE RESTRICT;
ALTER TABLE products ADD COLUMN category_path TEXT; -- Full path: "Parent > Child > GrandChild" for fast querying

CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_category_path ON products USING gin(to_tsvector('english', category_path));

-- ============================================================================
-- CATEGORY STATISTICS VIEW
-- ============================================================================
CREATE VIEW category_product_count AS
SELECT 
  c.id,
  c.name,
  COUNT(p.id) as product_count,
  COUNT(CASE WHEN p.status = 'ACTIVE' THEN 1 END) as active_product_count
FROM categories c
LEFT JOIN products p ON c.id = p.category_id
GROUP BY c.id, c.name;

-- ============================================================================
-- CATEGORY HIERARCHY VIEW (for tree queries)
-- ============================================================================
CREATE VIEW category_hierarchy AS
WITH RECURSIVE hierarchy AS (
  -- Base case: top-level categories (level 1)
  SELECT 
    id,
    name,
    slug,
    parent_category_id,
    level,
    is_active,
    display_order,
    description,
    icon_name,
    created_at,
    updated_at,
    ARRAY[id] as path,
    name::TEXT as full_path,
    1 as depth
  FROM categories
  WHERE parent_category_id IS NULL AND level = 1
  
  UNION ALL
  
  -- Recursive case: children
  SELECT 
    c.id,
    c.name,
    c.slug,
    c.parent_category_id,
    c.level,
    c.is_active,
    c.display_order,
    c.description,
    c.icon_name,
    c.created_at,
    c.updated_at,
    hierarchy.path || c.id,
    hierarchy.full_path || ' > ' || c.name,
    hierarchy.depth + 1
  FROM categories c
  JOIN hierarchy ON c.parent_category_id = hierarchy.id
  WHERE hierarchy.depth < 3 -- Max depth of 3
)
SELECT * FROM hierarchy;
