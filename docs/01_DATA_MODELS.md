# Nepali Bazzar - Data Models & Schema

## 1. User Entity

```sql
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  phone_number VARCHAR(20),
  role ENUM('CONSUMER', 'SELLER', 'ADMIN') NOT NULL,
  status ENUM('ACTIVE', 'SUSPENDED', 'DEACTIVATED') DEFAULT 'ACTIVE',
  preferred_language VARCHAR(10) DEFAULT 'en',
  
  -- Auth provider fields
  google_oauth_id VARCHAR(255) UNIQUE,
  firebase_uid VARCHAR(255) UNIQUE,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  last_login_at TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_google_oauth_id ON users(google_oauth_id);
```

## 2. Seller Profile Entity

```sql
CREATE TABLE sellers (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL UNIQUE,
  
  -- Onboarding Milestones (Progressive)
  -- MILESTONE 1: Account Creation (auto-complete when user.created_at)
  -- MILESTONE 2: Seller Profile Setup
  profile_setup_completed_at TIMESTAMP,
  
  -- MILESTONE 3: Identity & Business Document Upload
  identity_doc_submitted_at TIMESTAMP,
  identity_doc_verified_at TIMESTAMP,
  business_doc_submitted_at TIMESTAMP,
  business_doc_verified_at TIMESTAMP,
  
  -- MILESTONE 4: Product Proof Submission
  first_product_uploaded_at TIMESTAMP,
  product_verification_completed_at TIMESTAMP,
  
  -- MILESTONE 5: Provisional Approval
  provisionally_approved_at TIMESTAMP,
  provisional_approval_expiry TIMESTAMP,
  
  -- MILESTONE 6: Payout Setup
  payout_setup_completed_at TIMESTAMP,
  bank_account_verified_at TIMESTAMP,
  
  -- MILESTONE 7: Field Verification (Optional, Selective)
  field_verification_requested_at TIMESTAMP,
  field_verification_completed_at TIMESTAMP,
  field_verification_report_id UUID,
  
  -- MILESTONE 8: Fully Verified Seller
  fully_verified_at TIMESTAMP,
  
  -- Seller Details
  business_name VARCHAR(255),
  business_registration_number VARCHAR(100),
  business_region VARCHAR(100),
  business_type ENUM('INDIVIDUAL', 'PARTNERSHIP', 'REGISTERED_COMPANY'),
  
  -- Onboarding Status
  current_milestone INT DEFAULT 1,
  onboarding_status ENUM('IN_PROGRESS', 'PROVISIONALLY_APPROVED', 'FULLY_VERIFIED', 'REJECTED', 'SUSPENDED') DEFAULT 'IN_PROGRESS',
  rejection_reason TEXT,
  rejection_date TIMESTAMP,
  
  -- Account Status
  is_active BOOLEAN DEFAULT TRUE,
  total_earnings_npl DECIMAL(15,2) DEFAULT 0.00,
  rating DECIMAL(3,2) DEFAULT 0.00,
  verified_badge_enabled BOOLEAN DEFAULT FALSE,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (field_verification_report_id) REFERENCES admin_field_reports(id)
);

CREATE INDEX idx_sellers_user_id ON sellers(user_id);
CREATE INDEX idx_sellers_onboarding_status ON sellers(onboarding_status);
CREATE INDEX idx_sellers_current_milestone ON sellers(current_milestone);
CREATE INDEX idx_sellers_verified_badge ON sellers(verified_badge_enabled);
```

## 3. Seller Onboarding Documents

```sql
CREATE TABLE seller_onboarding_documents (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL,
  document_type ENUM('IDENTITY_PROOF', 'BUSINESS_REGISTRATION', 'TAX_ID', 'BANK_STATEMENT', 'PRODUCT_PHOTO', 'ARTISAN_CERTIFICATE') NOT NULL,
  storage_url VARCHAR(500) NOT NULL,
  
  -- Document verification
  status ENUM('SUBMITTED', 'UNDER_REVIEW', 'APPROVED', 'REJECTED', 'REVISION_REQUESTED') DEFAULT 'SUBMITTED',
  admin_notes TEXT,
  verified_by_admin_id UUID,
  verified_at TIMESTAMP,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
  FOREIGN KEY (verified_by_admin_id) REFERENCES users(id) SET NULL
);

CREATE INDEX idx_seller_documents_seller_id ON seller_onboarding_documents(seller_id);
CREATE INDEX idx_seller_documents_status ON seller_onboarding_documents(status);
CREATE INDEX idx_seller_documents_type ON seller_onboarding_documents(document_type);
```

## 4. Seller Payout Setup

```sql
CREATE TABLE seller_payout_accounts (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL UNIQUE,
  
  -- Bank Details
  account_holder_name VARCHAR(255) NOT NULL,
  account_number VARCHAR(50) NOT NULL,
  bank_code VARCHAR(10),
  bank_name VARCHAR(255),
  branch_name VARCHAR(255),
  
  -- Verification
  is_verified BOOLEAN DEFAULT FALSE,
  verification_method ENUM('MICRODEPOSIT', 'DOCUMENT_VERIFICATION', 'ADMIN_VERIFICATION') DEFAULT 'DOCUMENT_VERIFICATION',
  verified_at TIMESTAMP,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE
);

CREATE INDEX idx_payout_accounts_seller_id ON seller_payout_accounts(seller_id);
CREATE INDEX idx_payout_accounts_verified ON seller_payout_accounts(is_verified);
```

## 5. Curated Seller Profile (Editorial Control)

```sql
CREATE TABLE curated_seller_profiles (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL UNIQUE,
  
  -- Editorial Content (Admin-owned)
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
  
  -- Gallery (curated by admin)
  gallery_json LONGTEXT, -- Array of {photo_url, caption, verified}
  
  -- Verification & Trust
  verification_status ENUM('UNVERIFIED', 'VERIFIED', 'PREMIUM_VERIFIED') DEFAULT 'UNVERIFIED',
  verification_badges_json LONGTEXT, -- Array of trust signals
  
  -- Publishing Control
  is_published BOOLEAN DEFAULT FALSE,
  published_at TIMESTAMP,
  
  -- Lock sections from seller edits
  locked_sections JSON, -- ["origin_history", "craft_materials", ...] means seller cannot request edits
  
  -- Seller inputs (for admin reference)
  seller_submitted_content JSON,
  
  created_by_admin_id UUID NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_by_admin_id UUID,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
  FOREIGN KEY (created_by_admin_id) REFERENCES users(id),
  FOREIGN KEY (updated_by_admin_id) REFERENCES users(id) SET NULL
);

CREATE INDEX idx_curated_profile_seller_id ON curated_seller_profiles(seller_id);
CREATE INDEX idx_curated_profile_published ON curated_seller_profiles(is_published);
CREATE INDEX idx_curated_profile_verified ON curated_seller_profiles(verification_status);
```

## 6. Product Entity (Multi-Vendor)

```sql
CREATE TABLE products (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL,
  
  -- Basic Info
  title VARCHAR(500) NOT NULL,
  description TEXT NOT NULL,
  sku VARCHAR(100),
  
  -- Pricing
  base_price_npl DECIMAL(15,2) NOT NULL,
  currency ENUM('NPL', 'USD', 'EUR', 'GBP') DEFAULT 'NPL',
  
  -- Category & Tags
  primary_category_id UUID NOT NULL,
  secondary_category_id UUID,
  tags JSON, -- ["handmade", "wool", ...]
  
  -- Media
  thumbnail_url VARCHAR(500),
  media_json LONGTEXT, -- [{type: 'photo'|'video', url, order, caption}]
  
  -- Inventory
  quantity_available INT DEFAULT 0,
  is_limited_edition BOOLEAN DEFAULT FALSE,
  
  -- Customization & Options
  customization_options_json LONGTEXT, -- [{name, type, allowed_values}]
  
  -- Status
  status ENUM('DRAFT', 'ACTIVE', 'ARCHIVED', 'FLAGGED') DEFAULT 'DRAFT',
  is_featured BOOLEAN DEFAULT FALSE,
  
  -- Marketplace Metadata
  view_count INT DEFAULT 0,
  like_count INT DEFAULT 0,
  order_count INT DEFAULT 0,
  
  -- Multi-Vendor: Product Ownership
  ownership_type ENUM('NB_OWNED', 'SELLER_OWNED', 'NB_REPRESENTED') DEFAULT 'SELLER_OWNED',
  -- NB_OWNED: Nepal Bazzar brand products
  -- SELLER_OWNED: Seller created & manages their own products
  -- NB_REPRESENTED: Seller owns, but admin created/manages on their behalf
  
  -- Multi-Vendor: Admin Management
  admin_created_by UUID, -- Admin who created this product (for NB_OWNED or NB_REPRESENTED)
  admin_created_at TIMESTAMP, -- When admin created
  admin_notes TEXT, -- Internal admin notes
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
  FOREIGN KEY (primary_category_id) REFERENCES product_categories(id),
  FOREIGN KEY (admin_created_by) REFERENCES users(id) SET NULL
);

CREATE INDEX idx_products_seller_id ON products(seller_id);
CREATE INDEX idx_products_status ON products(status);
CREATE INDEX idx_products_category ON products(primary_category_id);
CREATE INDEX idx_products_featured ON products(is_featured);
CREATE INDEX idx_products_ownership_type ON products(ownership_type);
CREATE INDEX idx_products_admin_created ON products(admin_created_by);
CREATE FULLTEXT INDEX ft_products_search ON products(title, description);
```

## 7. Product Categories

```sql
CREATE TABLE product_categories (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL UNIQUE,
  description TEXT,
  slug VARCHAR(100) UNIQUE,
  icon_url VARCHAR(500),
  is_active BOOLEAN DEFAULT TRUE,
  sort_order INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_categories_active ON product_categories(is_active);
CREATE INDEX idx_categories_slug ON product_categories(slug);
```

## 8. Vendor Partnerships (Multi-Vendor)

```sql
CREATE TABLE vendor_partnerships (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL UNIQUE,
  
  -- Partnership Status
  partnership_status ENUM('ACTIVE', 'PAUSED', 'TERMINATED') DEFAULT 'ACTIVE',
  agreement_date TIMESTAMP NOT NULL,
  terminated_at TIMESTAMP,
  
  -- Admin Representation Permissions
  -- These define what the admin can do with this seller's products
  admin_can_create_products BOOLEAN DEFAULT FALSE,
  admin_can_edit_products BOOLEAN DEFAULT TRUE,
  admin_can_delete_products BOOLEAN DEFAULT FALSE,
  admin_can_manage_prices BOOLEAN DEFAULT FALSE,
  
  -- Commission & Payments
  commission_percentage DECIMAL(5,2) DEFAULT 15.00, -- Marketplace takes this %
  payment_frequency ENUM('WEEKLY', 'BIWEEKLY', 'MONTHLY') DEFAULT 'MONTHLY',
  
  -- Admin Notes & Details
  partnership_notes TEXT,
  
  -- Metadata
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE
);

CREATE INDEX idx_vendor_partnerships_seller_id ON vendor_partnerships(seller_id);
CREATE INDEX idx_vendor_partnerships_status ON vendor_partnerships(partnership_status);
```

## 9. Custom Request (Reverse Bidding)

```sql
CREATE TABLE custom_requests (
  id UUID PRIMARY KEY,
  buyer_id UUID NOT NULL,
  
  -- Request Details
  title VARCHAR(500) NOT NULL,
  description TEXT NOT NULL,
  budget_min_npl DECIMAL(15,2),
  budget_max_npl DECIMAL(15,2),
  
  -- Request Type
  request_type ENUM('ONE_OFF_CUSTOM', 'BULK_ORDER', 'MATERIAL_SOURCING') DEFAULT 'ONE_OFF_CUSTOM',
  
  -- Visibility
  visibility ENUM('PUBLIC', 'INVITED_SELLERS_ONLY', 'PRIVATE') DEFAULT 'PUBLIC',
  invited_seller_ids JSON, -- UUID array, used if visibility = INVITED
  
  -- Media/Attachments
  reference_images_json LONGTEXT, -- [{url, caption}]
  attachments_json LONGTEXT, -- [{filename, url}]
  
  -- Timeline
  bid_submission_deadline TIMESTAMP NOT NULL,
  delivery_timeline_days INT,
  preferred_delivery_date DATE,
  
  -- Status
  status ENUM('OPEN', 'IN_REVIEW', 'AWARDED', 'CANCELLED', 'COMPLETED') DEFAULT 'OPEN',
  winner_bid_id UUID,
  
  -- Auction Rules
  auto_close_at TIMESTAMP,
  requires_down_payment BOOLEAN DEFAULT FALSE,
  down_payment_percentage DECIMAL(5,2),
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (buyer_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (winner_bid_id) REFERENCES bids(id) SET NULL
);

CREATE INDEX idx_custom_requests_buyer_id ON custom_requests(buyer_id);
CREATE INDEX idx_custom_requests_status ON custom_requests(status);
CREATE INDEX idx_custom_requests_deadline ON custom_requests(bid_submission_deadline);
CREATE INDEX idx_custom_requests_visibility ON custom_requests(visibility);
CREATE FULLTEXT INDEX ft_custom_requests_search ON custom_requests(title, description);
```

## 9. Sealed Bids (Reverse Bidding)

```sql
CREATE TABLE bids (
  id UUID PRIMARY KEY,
  custom_request_id UUID NOT NULL,
  seller_id UUID NOT NULL,
  
  -- Bid Details
  bid_amount_npl DECIMAL(15,2) NOT NULL,
  currency ENUM('NPL', 'USD', 'EUR', 'GBP') DEFAULT 'NPL',
  
  -- Proposal
  proposal_summary TEXT,
  proposal_details TEXT,
  timeline_days INT,
  delivery_date_estimate DATE,
  
  -- Customization
  customization_approach TEXT,
  materials_to_use TEXT,
  
  -- Status
  status ENUM('SUBMITTED', 'REJECTED', 'ACCEPTED', 'CANCELLED') DEFAULT 'SUBMITTED',
  rejection_reason TEXT,
  
  -- Sealed Bid Rules
  is_sealed BOOLEAN DEFAULT TRUE, -- Seller cannot see other bids
  bid_visibility ENUM('SEALED', 'REVEALED_TO_BUYER_ONLY') DEFAULT 'SEALED',
  bid_expiry TIMESTAMP NOT NULL,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (custom_request_id) REFERENCES custom_requests(id) ON DELETE CASCADE,
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE
);

CREATE INDEX idx_bids_custom_request ON bids(custom_request_id);
CREATE INDEX idx_bids_seller_id ON bids(seller_id);
CREATE INDEX idx_bids_status ON bids(status);
CREATE INDEX idx_bids_expiry ON bids(bid_expiry);
CREATE UNIQUE INDEX idx_bids_unique_seller_per_request ON bids(custom_request_id, seller_id);
```

## 10. Order Entity

```sql
CREATE TABLE orders (
  id UUID PRIMARY KEY,
  order_number VARCHAR(50) UNIQUE NOT NULL,
  
  -- Parties
  buyer_id UUID NOT NULL,
  seller_id UUID NOT NULL,
  
  -- Source
  source_type ENUM('DIRECT_PURCHASE', 'CUSTOM_REQUEST') NOT NULL,
  source_product_id UUID, -- if DIRECT_PURCHASE
  source_bid_id UUID, -- if CUSTOM_REQUEST
  
  -- Order Details
  title VARCHAR(500) NOT NULL,
  description TEXT,
  
  -- Pricing & Payment
  subtotal_npl DECIMAL(15,2) NOT NULL,
  platform_fee_npl DECIMAL(15,2) DEFAULT 0.00,
  tax_npl DECIMAL(15,2) DEFAULT 0.00,
  total_npl DECIMAL(15,2) NOT NULL,
  
  currency ENUM('NPL', 'USD', 'EUR', 'GBP') DEFAULT 'NPL',
  
  -- Fulfillment
  status ENUM('PENDING_PAYMENT', 'PAYMENT_CONFIRMED', 'PREPARING', 'SHIPPED', 'DELIVERED', 'CANCELLED', 'DISPUTED') DEFAULT 'PENDING_PAYMENT',
  
  -- Dates
  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  payment_confirmed_at TIMESTAMP,
  shipped_at TIMESTAMP,
  delivery_date DATE,
  completed_at TIMESTAMP,
  
  -- Shipping Info
  shipping_address_json LONGTEXT,
  tracking_number VARCHAR(100),
  
  -- Notes
  buyer_notes TEXT,
  seller_notes TEXT,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (buyer_id) REFERENCES users(id),
  FOREIGN KEY (seller_id) REFERENCES sellers(id),
  FOREIGN KEY (source_product_id) REFERENCES products(id) SET NULL,
  FOREIGN KEY (source_bid_id) REFERENCES bids(id) SET NULL
);

CREATE INDEX idx_orders_buyer_id ON orders(buyer_id);
CREATE INDEX idx_orders_seller_id ON orders(seller_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_orders_number ON orders(order_number);
```

## 11. Escrow & Payment

```sql
CREATE TABLE escrow_accounts (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL UNIQUE,
  
  -- Parties
  buyer_id UUID NOT NULL,
  seller_id UUID NOT NULL,
  
  -- Funds
  amount_npl DECIMAL(15,2) NOT NULL,
  platform_fee_npl DECIMAL(15,2) DEFAULT 0.00,
  seller_payout_amount_npl DECIMAL(15,2),
  
  -- Status
  status ENUM('HELD', 'RELEASED_TO_SELLER', 'REFUNDED_TO_BUYER', 'DISPUTED') DEFAULT 'HELD',
  
  -- Timeline
  held_since TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  released_at TIMESTAMP,
  refunded_at TIMESTAMP,
  
  -- Admin Override
  released_by_admin_id UUID,
  admin_notes TEXT,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (buyer_id) REFERENCES users(id),
  FOREIGN KEY (seller_id) REFERENCES sellers(id),
  FOREIGN KEY (released_by_admin_id) REFERENCES users(id) SET NULL
);

CREATE INDEX idx_escrow_order_id ON escrow_accounts(order_id);
CREATE INDEX idx_escrow_seller_id ON escrow_accounts(seller_id);
CREATE INDEX idx_escrow_status ON escrow_accounts(status);
```

## 12. Payout Ledger

```sql
CREATE TABLE payout_ledger (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL,
  
  -- Transaction Type
  transaction_type ENUM('ORDER_COMPLETION', 'MANUAL_ADJUSTMENT', 'REVERSAL', 'PLATFORM_FEE_DEDUCTION') NOT NULL,
  
  -- Related Entity
  order_id UUID,
  escrow_id UUID,
  
  -- Amount
  amount_npl DECIMAL(15,2) NOT NULL,
  currency ENUM('NPL', 'USD', 'EUR', 'GBP') DEFAULT 'NPL',
  
  -- Status
  status ENUM('PENDING', 'CONFIRMED', 'PAID_OUT', 'FAILED') DEFAULT 'PENDING',
  
  -- Payout Batch
  payout_batch_id UUID,
  payout_date TIMESTAMP,
  
  -- Notes
  description TEXT,
  notes TEXT,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
  FOREIGN KEY (order_id) REFERENCES orders(id) SET NULL,
  FOREIGN KEY (escrow_id) REFERENCES escrow_accounts(id) SET NULL
);

CREATE INDEX idx_payout_seller_id ON payout_ledger(seller_id);
CREATE INDEX idx_payout_status ON payout_ledger(status);
CREATE INDEX idx_payout_batch_id ON payout_ledger(payout_batch_id);
CREATE INDEX idx_payout_transaction_date ON payout_ledger(created_at);
```

## 13. Admin Audit Trail

```sql
CREATE TABLE admin_actions (
  id UUID PRIMARY KEY,
  admin_user_id UUID NOT NULL,
  
  -- Action Details
  action_type ENUM(
    'SELLER_APPROVE',
    'SELLER_REJECT',
    'SELLER_SUSPEND',
    'SELLER_REACTIVATE',
    'DOCUMENT_APPROVE',
    'DOCUMENT_REJECT',
    'DOCUMENT_REQUEST_REVISION',
    'PAYOUT_RELEASE',
    'PAYOUT_REVERSAL',
    'DISPUTE_RESOLVE',
    'CONTENT_EDIT',
    'CUSTOM_REQUEST_CLOSE',
    'BID_FORCE_REJECT',
    'FRAUD_FLAG',
    'USER_SUSPEND',
    'USER_REACTIVATE'
  ) NOT NULL,
  
  -- Affected Entity
  seller_id UUID,
  user_id UUID,
  order_id UUID,
  custom_request_id UUID,
  bid_id UUID,
  document_id UUID,
  
  -- Details
  before_state JSON,
  after_state JSON,
  reason TEXT,
  notes TEXT,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  
  FOREIGN KEY (admin_user_id) REFERENCES users(id),
  FOREIGN KEY (seller_id) REFERENCES sellers(id) SET NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) SET NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) SET NULL,
  FOREIGN KEY (custom_request_id) REFERENCES custom_requests(id) SET NULL,
  FOREIGN KEY (bid_id) REFERENCES bids(id) SET NULL,
  FOREIGN KEY (document_id) REFERENCES seller_onboarding_documents(id) SET NULL
);

CREATE INDEX idx_admin_actions_admin_id ON admin_actions(admin_user_id);
CREATE INDEX idx_admin_actions_type ON admin_actions(action_type);
CREATE INDEX idx_admin_actions_seller ON admin_actions(seller_id);
CREATE INDEX idx_admin_actions_timestamp ON admin_actions(created_at);
```

## 14. Admin Field Verification Reports

```sql
CREATE TABLE admin_field_reports (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL,
  admin_user_id UUID NOT NULL,
  
  -- Report Details
  report_type ENUM('ARTISAN_VERIFICATION', 'WORKSHOP_INSPECTION', 'PRODUCT_AUTHENTICITY') DEFAULT 'ARTISAN_VERIFICATION',
  
  -- Findings
  is_verified BOOLEAN DEFAULT FALSE,
  verification_score INT, -- 0-100
  findings_summary TEXT,
  findings_detail TEXT,
  
  -- Photos & Evidence
  evidence_photos_json LONGTEXT, -- [{url, caption, timestamp}]
  
  -- Status
  status ENUM('DRAFT', 'COMPLETED', 'PUBLISHED') DEFAULT 'COMPLETED',
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE,
  FOREIGN KEY (admin_user_id) REFERENCES users(id)
);

CREATE INDEX idx_field_reports_seller ON admin_field_reports(seller_id);
CREATE INDEX idx_field_reports_admin ON admin_field_reports(admin_user_id);
CREATE INDEX idx_field_reports_verified ON admin_field_reports(is_verified);
```

## 15. Disputes

```sql
CREATE TABLE disputes (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL,
  initiator_user_id UUID NOT NULL,
  
  -- Dispute Details
  dispute_type ENUM('QUALITY_ISSUE', 'DELIVERY_DELAYED', 'ITEM_NOT_RECEIVED', 'MISREPRESENTATION', 'FRAUD', 'OTHER') NOT NULL,
  description TEXT NOT NULL,
  
  -- Evidence
  evidence_photos_json LONGTEXT,
  evidence_videos_json LONGTEXT,
  
  -- Status
  status ENUM('OPEN', 'IN_INVESTIGATION', 'RESOLVED', 'ESCALATED_TO_ADMIN') DEFAULT 'OPEN',
  resolution_type ENUM('REFUND', 'REPLACEMENT', 'PARTIAL_REFUND', 'SELLER_COMPENSATION') DEFAULT 'REFUND',
  
  -- Resolution
  admin_notes TEXT,
  resolved_by_admin_id UUID,
  resolved_at TIMESTAMP,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (initiator_user_id) REFERENCES users(id),
  FOREIGN KEY (resolved_by_admin_id) REFERENCES users(id) SET NULL
);

CREATE INDEX idx_disputes_order_id ON disputes(order_id);
CREATE INDEX idx_disputes_status ON disputes(status);
CREATE INDEX idx_disputes_initiator ON disputes(initiator_user_id);
```

## Key Design Decisions

1. **Cloud SQL** chosen over Firestore for:
   - Strong ACID transactions (critical for escrow/payments)
   - Complex queries (milestone tracking, audit logs)
   - Cost predictability at scale
   - Better enforcement of foreign key constraints

2. **Milestone-Based Seller Onboarding**: Progressive unlocking of features based on completion of specific steps, tracked via timestamps

3. **Sealed Bids**: Bids marked `is_sealed=true` ensure sellers can only view their own bid, not competitors'

4. **Editorial Control**: Admin fully owns curated seller profiles with ability to lock sections from seller edits

5. **Audit Trail**: Every admin action logged with before/after state for compliance

6. **Escrow Design**: Amount locked until manual admin release (MVP-safe approach, no automatic release)

7. **Currency Handling**: All prices stored in NPL with enum support for FX, platform absorbs FX risk
