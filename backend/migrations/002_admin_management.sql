-- Migration: 002_admin_management.sql
-- Description: Create tables for super admin, admin management, and admin roles
-- Created: 2026-01-30

-- Admin Roles table
CREATE TABLE admin_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  permissions JSONB NOT NULL DEFAULT '[]'::jsonb,
  is_system_role BOOLEAN DEFAULT FALSE,
  is_editable BOOLEAN DEFAULT TRUE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_admin_roles_name ON admin_roles(name);
CREATE INDEX idx_admin_roles_active ON admin_roles(is_active);

-- Admin Users table (with Google Auth fields)
CREATE TABLE admin_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  role_id UUID NOT NULL REFERENCES admin_roles(id),
  is_super_admin BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  invited_by_admin_id UUID REFERENCES admin_users(id) ON DELETE SET NULL,
  invited_at TIMESTAMP,
  status VARCHAR(50) DEFAULT 'ACTIVE' CHECK (status IN ('PENDING_REGISTRATION', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED')),
  last_login_at TIMESTAMP,
  -- Google Auth fields
  google_id VARCHAR(255) UNIQUE,
  google_email VARCHAR(255),
  google_auth BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_admin_users_user_id ON admin_users(user_id);
CREATE INDEX idx_admin_users_role_id ON admin_users(role_id);
CREATE INDEX idx_admin_users_super_admin ON admin_users(is_super_admin);
CREATE INDEX idx_admin_users_active ON admin_users(is_active);
CREATE INDEX idx_admin_users_status ON admin_users(status);
CREATE INDEX idx_admin_users_google_id ON admin_users(google_id);
CREATE INDEX idx_admin_users_google_email ON admin_users(google_email);

-- Admin Invitations table
CREATE TABLE admin_invitations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) NOT NULL,
  role_id UUID NOT NULL REFERENCES admin_roles(id),
  invitation_code VARCHAR(255) NOT NULL UNIQUE,
  invited_by_admin_id UUID NOT NULL REFERENCES admin_users(id),
  status VARCHAR(50) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'ACCEPTED', 'EXPIRED', 'CANCELLED')),
  expires_at TIMESTAMP NOT NULL,
  accepted_at TIMESTAMP,
  accepted_by_admin_user_id UUID REFERENCES admin_users(id) ON DELETE SET NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_admin_invitations_email ON admin_invitations(email);
CREATE INDEX idx_admin_invitations_code ON admin_invitations(invitation_code);
CREATE INDEX idx_admin_invitations_status ON admin_invitations(status);
CREATE INDEX idx_admin_invitations_expires ON admin_invitations(expires_at);

-- Admin Sessions table
CREATE TABLE admin_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL REFERENCES admin_users(id) ON DELETE CASCADE,
  session_token VARCHAR(500) NOT NULL UNIQUE,
  ip_address VARCHAR(45),
  user_agent TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  last_activity TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expires_at TIMESTAMP NOT NULL
);

CREATE INDEX idx_admin_sessions_admin_id ON admin_sessions(admin_user_id);
CREATE INDEX idx_admin_sessions_token ON admin_sessions(session_token);
CREATE INDEX idx_admin_sessions_active ON admin_sessions(is_active);

-- Google Auth Tokens table (stores encrypted OAuth2 tokens)
CREATE TABLE google_auth_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL UNIQUE REFERENCES admin_users(id) ON DELETE CASCADE,
  access_token TEXT NOT NULL, -- Encrypted in database
  refresh_token TEXT NOT NULL, -- Encrypted in database
  token_type VARCHAR(50) DEFAULT 'Bearer',
  expires_in INTEGER,
  expires_at TIMESTAMP NOT NULL,
  scope TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_google_auth_tokens_admin_id ON google_auth_tokens(admin_user_id);
CREATE INDEX idx_google_auth_tokens_expires ON google_auth_tokens(expires_at);

-- Admin Activity Log table
CREATE TABLE admin_activity_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL REFERENCES admin_users(id) ON DELETE CASCADE,
  activity_type VARCHAR(100) NOT NULL,
  resource_type VARCHAR(100),
  resource_id UUID,
  description TEXT,
  details JSONB,
  ip_address VARCHAR(45),
  status VARCHAR(50) DEFAULT 'SUCCESS' CHECK (status IN ('SUCCESS', 'FAILURE', 'WARNING')),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_activity_log_admin_id ON admin_activity_log(admin_user_id);
CREATE INDEX idx_activity_log_type ON admin_activity_log(activity_type);
CREATE INDEX idx_activity_log_timestamp ON admin_activity_log(created_at);

-- Insert default admin roles
INSERT INTO admin_roles (name, description, permissions, is_system_role, is_active) VALUES
('SUPER_ADMIN', 'Super Admin with full system access', '[
  "admin.manage_admins",
  "admin.manage_roles",
  "admin.manage_sellers",
  "admin.manage_orders",
  "admin.manage_disputes",
  "admin.manage_documents",
  "admin.manage_payouts",
  "admin.view_audit_logs",
  "admin.view_analytics",
  "admin.system_settings"
]'::jsonb, TRUE, TRUE),
('SELLER_MANAGER', 'Manages seller onboarding and verification', '[
  "seller.view",
  "seller.manage_onboarding",
  "seller.verify_documents",
  "seller.suspend",
  "seller.view_payouts"
]'::jsonb, TRUE, TRUE),
('ORDER_MANAGER', 'Manages orders, disputes, and escrow', '[
  "order.view",
  "order.manage_disputes",
  "order.manage_escrow",
  "order.release_funds",
  "order.cancel"
]'::jsonb, TRUE, TRUE),
('CUSTOMER_SUPPORT', 'Handles customer support and inquiries', '[
  "customer.view",
  "order.view",
  "dispute.view",
  "dispute.respond"
]'::jsonb, TRUE, TRUE);

-- Update users table to add admin_level column if not exists
ALTER TABLE users ADD COLUMN IF NOT EXISTS admin_level VARCHAR(50) CHECK (admin_level IN ('SUPER_ADMIN', 'REGULAR_ADMIN', NULL));
