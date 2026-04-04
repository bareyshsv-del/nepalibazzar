-- Migration: 001_initial_schema.sql
-- Description: Create initial database schema for Nepali Bazzar
-- Created: 2026-01-17

-- Users table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  phone_number VARCHAR(20),
  role VARCHAR(50) NOT NULL CHECK (role IN ('CONSUMER', 'SELLER', 'ADMIN')),
  status VARCHAR(50) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'SUSPENDED', 'DEACTIVATED')),
  preferred_language VARCHAR(10) DEFAULT 'en',
  google_oauth_id VARCHAR(255) UNIQUE,
  firebase_uid VARCHAR(255) UNIQUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_login_at TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_google_oauth_id ON users(google_oauth_id);

-- Sellers table
CREATE TABLE sellers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  business_name VARCHAR(255),
  business_registration_number VARCHAR(100),
  business_region VARCHAR(100),
  business_type VARCHAR(50) CHECK (business_type IN ('INDIVIDUAL', 'PARTNERSHIP', 'REGISTERED_COMPANY')),
  current_milestone INT DEFAULT 1,
  onboarding_status VARCHAR(50) DEFAULT 'IN_PROGRESS' CHECK (onboarding_status IN ('IN_PROGRESS', 'PROVISIONALLY_APPROVED', 'FULLY_VERIFIED', 'REJECTED', 'SUSPENDED')),
  profile_setup_completed_at TIMESTAMP,
  identity_doc_submitted_at TIMESTAMP,
  identity_doc_verified_at TIMESTAMP,
  business_doc_submitted_at TIMESTAMP,
  business_doc_verified_at TIMESTAMP,
  first_product_uploaded_at TIMESTAMP,
  product_verification_completed_at TIMESTAMP,
  provisionally_approved_at TIMESTAMP,
  provisional_approval_expiry TIMESTAMP,
  payout_setup_completed_at TIMESTAMP,
  bank_account_verified_at TIMESTAMP,
  field_verification_requested_at TIMESTAMP,
  field_verification_completed_at TIMESTAMP,
  field_verification_report_id UUID,
  fully_verified_at TIMESTAMP,
  rejection_reason TEXT,
  rejection_date TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE,
  total_earnings_npl DECIMAL(15,2) DEFAULT 0.00,
  rating DECIMAL(3,2) DEFAULT 0.00,
  verified_badge_enabled BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_sellers_user_id ON sellers(user_id);
CREATE INDEX idx_sellers_onboarding_status ON sellers(onboarding_status);
CREATE INDEX idx_sellers_current_milestone ON sellers(current_milestone);
CREATE INDEX idx_sellers_verified_badge ON sellers(verified_badge_enabled);

-- Product categories table
CREATE TABLE product_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) UNIQUE NOT NULL,
  description TEXT,
  slug VARCHAR(100) UNIQUE,
  icon_url VARCHAR(500),
  is_active BOOLEAN DEFAULT TRUE,
  sort_order INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_categories_active ON product_categories(is_active);
CREATE INDEX idx_categories_slug ON product_categories(slug);

-- Products table
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  seller_id UUID NOT NULL REFERENCES sellers(id) ON DELETE CASCADE,
  title VARCHAR(500) NOT NULL,
  description TEXT NOT NULL,
  sku VARCHAR(100),
  base_price_npl DECIMAL(15,2) NOT NULL,
  currency VARCHAR(10) DEFAULT 'NPL',
  primary_category_id UUID NOT NULL REFERENCES product_categories(id),
  secondary_category_id UUID REFERENCES product_categories(id),
  tags JSONB,
  thumbnail_url VARCHAR(500),
  media JSONB,
  quantity_available INT DEFAULT 0,
  is_limited_edition BOOLEAN DEFAULT FALSE,
  customization_options JSONB,
  status VARCHAR(50) DEFAULT 'DRAFT' CHECK (status IN ('DRAFT', 'ACTIVE', 'ARCHIVED', 'FLAGGED')),
  is_featured BOOLEAN DEFAULT FALSE,
  view_count INT DEFAULT 0,
  like_count INT DEFAULT 0,
  order_count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_products_seller_id ON products(seller_id);
CREATE INDEX idx_products_status ON products(status);
CREATE INDEX idx_products_category ON products(primary_category_id);
CREATE INDEX idx_products_featured ON products(is_featured);

-- Custom Requests table (Reverse Bidding)
CREATE TABLE custom_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  buyer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title VARCHAR(500) NOT NULL,
  description TEXT NOT NULL,
  budget_min_npl DECIMAL(15,2),
  budget_max_npl DECIMAL(15,2),
  request_type VARCHAR(50) DEFAULT 'ONE_OFF_CUSTOM',
  visibility VARCHAR(50) DEFAULT 'PUBLIC',
  invited_seller_ids JSONB,
  reference_images JSONB,
  attachments JSONB,
  bid_submission_deadline TIMESTAMP NOT NULL,
  delivery_timeline_days INT,
  preferred_delivery_date DATE,
  status VARCHAR(50) DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'IN_REVIEW', 'AWARDED', 'CANCELLED', 'COMPLETED')),
  winner_bid_id UUID,
  auto_close_at TIMESTAMP,
  requires_down_payment BOOLEAN DEFAULT FALSE,
  down_payment_percentage DECIMAL(5,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_custom_requests_buyer_id ON custom_requests(buyer_id);
CREATE INDEX idx_custom_requests_status ON custom_requests(status);
CREATE INDEX idx_custom_requests_deadline ON custom_requests(bid_submission_deadline);

-- Bids table (Sealed bids)
CREATE TABLE bids (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  custom_request_id UUID NOT NULL REFERENCES custom_requests(id) ON DELETE CASCADE,
  seller_id UUID NOT NULL REFERENCES sellers(id) ON DELETE CASCADE,
  bid_amount_npl DECIMAL(15,2) NOT NULL,
  currency VARCHAR(10) DEFAULT 'NPL',
  proposal_summary TEXT,
  proposal_details TEXT,
  timeline_days INT,
  delivery_date_estimate DATE,
  customization_approach TEXT,
  materials_to_use TEXT,
  status VARCHAR(50) DEFAULT 'SUBMITTED' CHECK (status IN ('SUBMITTED', 'REJECTED', 'ACCEPTED', 'CANCELLED')),
  rejection_reason TEXT,
  is_sealed BOOLEAN DEFAULT TRUE,
  bid_visibility VARCHAR(50) DEFAULT 'SEALED',
  bid_expiry TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(custom_request_id, seller_id)
);

CREATE INDEX idx_bids_custom_request ON bids(custom_request_id);
CREATE INDEX idx_bids_seller_id ON bids(seller_id);
CREATE INDEX idx_bids_status ON bids(status);
CREATE INDEX idx_bids_expiry ON bids(bid_expiry);

-- Orders table
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number VARCHAR(50) UNIQUE NOT NULL,
  buyer_id UUID NOT NULL REFERENCES users(id),
  seller_id UUID NOT NULL REFERENCES sellers(id),
  source_type VARCHAR(50) NOT NULL CHECK (source_type IN ('DIRECT_PURCHASE', 'CUSTOM_REQUEST')),
  source_product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  source_bid_id UUID REFERENCES bids(id) ON DELETE SET NULL,
  title VARCHAR(500) NOT NULL,
  description TEXT,
  subtotal_npl DECIMAL(15,2) NOT NULL,
  platform_fee_npl DECIMAL(15,2) DEFAULT 0.00,
  tax_npl DECIMAL(15,2) DEFAULT 0.00,
  total_npl DECIMAL(15,2) NOT NULL,
  currency VARCHAR(10) DEFAULT 'NPL',
  status VARCHAR(50) DEFAULT 'PENDING_PAYMENT' CHECK (status IN ('PENDING_PAYMENT', 'PAYMENT_CONFIRMED', 'PREPARING', 'SHIPPED', 'DELIVERED', 'CANCELLED', 'DISPUTED')),
  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  payment_confirmed_at TIMESTAMP,
  shipped_at TIMESTAMP,
  delivery_date DATE,
  completed_at TIMESTAMP,
  shipping_address JSONB,
  tracking_number VARCHAR(100),
  buyer_notes TEXT,
  seller_notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_orders_buyer_id ON orders(buyer_id);
CREATE INDEX idx_orders_seller_id ON orders(seller_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_order_number ON orders(order_number);

-- Escrow Accounts table
CREATE TABLE escrow_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL UNIQUE REFERENCES orders(id) ON DELETE CASCADE,
  buyer_id UUID NOT NULL REFERENCES users(id),
  seller_id UUID NOT NULL REFERENCES sellers(id),
  amount_npl DECIMAL(15,2) NOT NULL,
  platform_fee_npl DECIMAL(15,2) DEFAULT 0.00,
  seller_payout_amount_npl DECIMAL(15,2),
  status VARCHAR(50) DEFAULT 'HELD' CHECK (status IN ('HELD', 'RELEASED_TO_SELLER', 'REFUNDED_TO_BUYER', 'DISPUTED')),
  held_since TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  released_at TIMESTAMP,
  refunded_at TIMESTAMP,
  released_by_admin_id UUID REFERENCES users(id) ON DELETE SET NULL,
  admin_notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_escrow_order_id ON escrow_accounts(order_id);
CREATE INDEX idx_escrow_seller_id ON escrow_accounts(seller_id);
CREATE INDEX idx_escrow_status ON escrow_accounts(status);

-- Payout Ledger table
CREATE TABLE payout_ledger (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  seller_id UUID NOT NULL REFERENCES sellers(id) ON DELETE CASCADE,
  transaction_type VARCHAR(50) NOT NULL,
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  escrow_id UUID REFERENCES escrow_accounts(id) ON DELETE SET NULL,
  amount_npl DECIMAL(15,2) NOT NULL,
  currency VARCHAR(10) DEFAULT 'NPL',
  status VARCHAR(50) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'CONFIRMED', 'PAID_OUT', 'FAILED')),
  payout_batch_id UUID,
  payout_date TIMESTAMP,
  description TEXT,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payout_seller_id ON payout_ledger(seller_id);
CREATE INDEX idx_payout_status ON payout_ledger(status);
CREATE INDEX idx_payout_batch_id ON payout_ledger(payout_batch_id);

-- Admin Actions (Audit Trail) table
CREATE TABLE admin_actions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL REFERENCES users(id),
  action_type VARCHAR(100) NOT NULL,
  seller_id UUID REFERENCES sellers(id) ON DELETE SET NULL,
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  custom_request_id UUID REFERENCES custom_requests(id) ON DELETE SET NULL,
  bid_id UUID REFERENCES bids(id) ON DELETE SET NULL,
  document_id UUID,
  before_state JSONB,
  after_state JSONB,
  reason TEXT,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_admin_actions_admin_id ON admin_actions(admin_user_id);
CREATE INDEX idx_admin_actions_type ON admin_actions(action_type);
CREATE INDEX idx_admin_actions_seller ON admin_actions(seller_id);
CREATE INDEX idx_admin_actions_timestamp ON admin_actions(created_at);

-- Curated Seller Profiles table
CREATE TABLE curated_seller_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  seller_id UUID NOT NULL UNIQUE REFERENCES sellers(id) ON DELETE CASCADE,
  hero_image_url VARCHAR(500),
  location_text VARCHAR(500),
  origin_history_title VARCHAR(255),
  origin_history_content TEXT,
  craft_materials_title VARCHAR(255),
  craft_materials_content TEXT,
  philosophy_title VARCHAR(255),
  philosophy_content TEXT,
  people_behind_work_title VARCHAR(255),
  people_behind_work_content TEXT,
  gallery_json JSONB,
  verification_status VARCHAR(50) DEFAULT 'UNVERIFIED',
  verification_badges_json JSONB,
  is_published BOOLEAN DEFAULT FALSE,
  published_at TIMESTAMP,
  locked_sections JSONB,
  seller_submitted_content JSONB,
  created_by_admin_id UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_by_admin_id UUID REFERENCES users(id) ON DELETE SET NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_curated_profile_seller_id ON curated_seller_profiles(seller_id);
CREATE INDEX idx_curated_profile_published ON curated_seller_profiles(is_published);

-- Seller Onboarding Documents table
CREATE TABLE seller_onboarding_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  seller_id UUID NOT NULL REFERENCES sellers(id) ON DELETE CASCADE,
  document_type VARCHAR(100) NOT NULL,
  storage_url VARCHAR(500) NOT NULL,
  status VARCHAR(50) DEFAULT 'SUBMITTED',
  admin_notes TEXT,
  verified_by_admin_id UUID REFERENCES users(id) ON DELETE SET NULL,
  verified_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_seller_documents_seller_id ON seller_onboarding_documents(seller_id);
CREATE INDEX idx_seller_documents_status ON seller_onboarding_documents(status);
CREATE INDEX idx_seller_documents_type ON seller_onboarding_documents(document_type);

-- Seller Payout Accounts table
CREATE TABLE seller_payout_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  seller_id UUID NOT NULL UNIQUE REFERENCES sellers(id) ON DELETE CASCADE,
  account_holder_name VARCHAR(255) NOT NULL,
  account_number VARCHAR(50) NOT NULL,
  bank_code VARCHAR(10),
  bank_name VARCHAR(255),
  branch_name VARCHAR(255),
  is_verified BOOLEAN DEFAULT FALSE,
  verification_method VARCHAR(50) DEFAULT 'DOCUMENT_VERIFICATION',
  verified_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payout_accounts_seller_id ON seller_payout_accounts(seller_id);
CREATE INDEX idx_payout_accounts_verified ON seller_payout_accounts(is_verified);

-- Disputes table
CREATE TABLE disputes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  initiator_user_id UUID NOT NULL REFERENCES users(id),
  dispute_type VARCHAR(50) NOT NULL,
  description TEXT NOT NULL,
  evidence_photos_json JSONB,
  evidence_videos_json JSONB,
  status VARCHAR(50) DEFAULT 'OPEN',
  resolution_type VARCHAR(50) DEFAULT 'REFUND',
  admin_notes TEXT,
  resolved_by_admin_id UUID REFERENCES users(id) ON DELETE SET NULL,
  resolved_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_disputes_order_id ON disputes(order_id);
CREATE INDEX idx_disputes_status ON disputes(status);
CREATE INDEX idx_disputes_initiator ON disputes(initiator_user_id);
