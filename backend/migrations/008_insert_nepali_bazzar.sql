-- Insert Nepali Bazzar seller directly
DO $$
DECLARE
    nb_user_id UUID;
BEGIN
    -- Create or get the system user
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
    
    -- Get the user ID
    SELECT id INTO nb_user_id
    FROM users
    WHERE email = 'system@nepalibazzar.com'
    LIMIT 1;
    
    -- Insert Nepali Bazzar seller
    INSERT INTO sellers (
        id, user_id, business_name, business_type, onboarding_status, 
        is_active, verified_badge_enabled, created_at, updated_at
    )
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
    ON CONFLICT (id) DO UPDATE SET updated_at = NOW();
    
    RAISE NOTICE 'Nepali Bazzar seller inserted/updated successfully';

END $$;

-- Verify
SELECT * FROM sellers WHERE business_name = 'Nepali Bazzar';
