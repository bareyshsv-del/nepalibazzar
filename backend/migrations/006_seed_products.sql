-- Nepali Bazzar Product Seed Data
-- This migration loads the initial products into the database
-- Creates "Nepali Bazzar" as the default system seller

-- Create Nepali Bazzar seller and assign products to it
DO $$
DECLARE
    nb_user_id UUID;
    nb_seller_id UUID;
    pashmina_cat_id UUID;
    dhaka_cat_id UUID;
    carpet_cat_id UUID;
    copper_cat_id UUID;
    pillow_cat_id UUID;
    indigo_cat_id UUID;
    mask_cat_id UUID;
    jewelry_cat_id UUID;
BEGIN
    -- Create Nepali Bazzar system user if it doesn't exist
    INSERT INTO users (id, email, phone, first_name, last_name, user_type, is_active, created_at, updated_at)
    VALUES (
        '00000000-0000-0000-0000-000000000001'::UUID,
        'system@nepalibazzar.com',
        '+977-1-4000000',
        'Nepali',
        'Bazzar',
        'ADMIN',
        true,
        NOW(),
        NOW()
    )
    ON CONFLICT (email) DO NOTHING;
    
    -- Get the Nepali Bazzar user ID
    SELECT id INTO nb_user_id
    FROM users
    WHERE email = 'system@nepalibazzar.com'
    LIMIT 1;
    
    -- Create Nepali Bazzar seller if it doesn't exist
    INSERT INTO sellers (id, user_id, business_name, business_type, onboarding_status, is_active, verified_badge_enabled, created_at, updated_at)
    VALUES (
        '00000000-0000-0000-0000-000000000002'::UUID,
        nb_user_id,
        'Nepali Bazzar',
        'REGISTERED_COMPANY',
        'FULLY_VERIFIED',
        true,
        true,
        NOW(),
        NOW()
    )
    ON CONFLICT (user_id) DO NOTHING;
    
    -- Get the Nepali Bazzar seller ID
    SELECT id INTO nb_seller_id
    FROM sellers
    WHERE business_name = 'Nepali Bazzar'
    LIMIT 1;
    LIMIT 1;
    
    -- Get category IDs from the seeded categories
    SELECT id INTO pashmina_cat_id FROM product_categories WHERE slug = 'pashmina-shawls' LIMIT 1;
    SELECT id INTO dhaka_cat_id FROM product_categories WHERE slug = 'dhaka-shawls' LIMIT 1;
    SELECT id INTO carpet_cat_id FROM product_categories WHERE slug = 'hand-knotted-carpets' LIMIT 1;
    SELECT id INTO copper_cat_id FROM product_categories WHERE slug = 'brass-copper' LIMIT 1;
    SELECT id INTO pillow_cat_id FROM product_categories WHERE slug = 'embroidered-cushions' LIMIT 1;
    SELECT id INTO indigo_cat_id FROM product_categories WHERE slug = 'cotton-scarves' LIMIT 1;
    SELECT id INTO mask_cat_id FROM product_categories WHERE slug = 'wooden-masks' LIMIT 1;
    SELECT id INTO jewelry_cat_id FROM product_categories WHERE slug = 'beaded-necklaces' LIMIT 1;
    
    -- Use fallback category IDs if specific ones don't exist
    IF pashmina_cat_id IS NULL THEN
        SELECT id INTO pashmina_cat_id FROM product_categories LIMIT 1;
    END IF;
    IF dhaka_cat_id IS NULL THEN
        SELECT id INTO dhaka_cat_id FROM product_categories LIMIT 1;
    END IF;
    IF carpet_cat_id IS NULL THEN
        SELECT id INTO carpet_cat_id FROM product_categories LIMIT 1;
    END IF;
    IF copper_cat_id IS NULL THEN
        SELECT id INTO copper_cat_id FROM product_categories LIMIT 1;
    END IF;
    IF pillow_cat_id IS NULL THEN
        SELECT id INTO pillow_cat_id FROM product_categories LIMIT 1;
    END IF;
    IF indigo_cat_id IS NULL THEN
        SELECT id INTO indigo_cat_id FROM product_categories LIMIT 1;
    END IF;
    IF mask_cat_id IS NULL THEN
        SELECT id INTO mask_cat_id FROM product_categories LIMIT 1;
    END IF;
    IF jewelry_cat_id IS NULL THEN
        SELECT id INTO jewelry_cat_id FROM product_categories LIMIT 1;
    END IF;
    
    -- Insert products with Nepali Bazzar as the seller
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Handwoven Pashmina Shawl',
        'Authentic handwoven pashmina shawl crafted using traditional looms and natural vegetable dyes. Each piece takes weeks to complete with hand-stitched embroidery patterns. Perfect for formal occasions or as a collectible piece.',
        65.00,
        'USD',
        pashmina_cat_id,
        '["handwoven", "pashmina", "luxury", "traditional"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_1/photo_0.jpg',
        45,
        true,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Traditional Dhaka Hat',
        'Classic Nepali Dhaka fabric hat, hand-stitched with traditional geometric patterns. Made from pure cotton with colorful dyed threads. Comfortable fit for all head sizes.',
        20.00,
        'USD',
        dhaka_cat_id,
        '["hat", "dhaka", "traditional", "cotton"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_2/photo_0.jpg',
        120,
        false,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Natural Wool Carpet',
        'Handknotted wool carpet with intricate traditional designs. Made from 100% natural sheep wool, naturally dyed with plant-based colors. Adds warmth and elegance to any room.',
        120.00,
        'USD',
        carpet_cat_id,
        '["carpet", "wool", "handmade", "luxury"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_3/photo_0.jpg',
        12,
        true,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Copper Engraved Bowl Set',
        'Set of 3 traditional copper bowls with intricate hand-engraved designs. Each bowl is individually crafted and polished to a beautiful shine. Perfect for serving or as decorative pieces.',
        50.00,
        'USD',
        copper_cat_id,
        '["copper", "engraved", "dinnerware", "traditional"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_4/photo_0.jpg',
        35,
        false,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Silk Thread Embroidered Pillow',
        'Decorative pillow cover with silk thread embroidery featuring traditional Nepali motifs. Soft cotton base with intricate needlework. Insert not included.',
        30.00,
        'USD',
        pillow_cat_id,
        '["pillow", "embroidery", "silk", "home-decor"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_5/photo_0.jpg',
        67,
        false,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Natural Indigo Dyed Scarf',
        'Pure cotton scarf dyed naturally with indigo. Hand-dyed using traditional methods to achieve unique color variations. Soft and versatile for any season.',
        15.00,
        'USD',
        indigo_cat_id,
        '["scarf", "indigo", "natural-dye", "cotton"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_6/photo_0.jpg',
        156,
        false,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Wooden Mask Sculpture',
        'Hand-carved wooden mask featuring traditional Nepali design. Made from local wood with natural finish. Each mask is unique with slight variations in carving details.',
        35.00,
        'USD',
        mask_cat_id,
        '["mask", "wood", "sculpture", "art"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_7/photo_0.jpg',
        28,
        true,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
    INSERT INTO products (
        seller_id, title, description, base_price_npl, currency,
        primary_category_id, tags, thumbnail_url, quantity_available,
        is_featured, status, created_at, updated_at
    ) VALUES
    (
        nb_seller_id,
        'Beaded Necklace Set',
        'Set of 2 necklaces made with semi-precious stones and traditional beads. Each piece is strung on sturdy wire with secure clasps. Makes a perfect gift set.',
        25.00,
        'USD',
        jewelry_cat_id,
        '["jewelry", "necklace", "beads", "semi-precious"]'::JSONB,
        'https://storage.googleapis.com/nepalibazzar-yorleek-dev.appspot.com/products/prod_8/photo_0.jpg',
        89,
        false,
        'ACTIVE',
        NOW(),
        NOW()
    )
    ON CONFLICT DO NOTHING;
    
END $$;
