# Nepali Bazzar - Production-Ready, Scalable Architecture
**Version 1.0** | **Status: ACTIVE IMPLEMENTATION** | **Timeline: 3-Month MVP Launch**

---

## 📋 Executive Summary

**Nepali Bazzar** is a verified-seller, curated marketplace connecting Himalayan handicraft artisans with US luxury buyers. This document establishes a **production-ready, cost-efficient, globally scalable architecture** optimized for:

- ✅ **MVP Launch**: < $100/mo operational costs
- ✅ **Scalability**: 3-phase roadmap (MVP → 10K users → 100K+ users)
- ✅ **Security**: Bank-grade RBAC, multi-tenant isolation, PCI-compliance readiness
- ✅ **Operations**: Single shared Go backend, simple deployment pipeline
- ✅ **Monetization**: Onboarding fees + volume-based commission (Stripe Connect)

**Tech Stack**:
- Backend: Go 1.21 + Gin (proven, under development)
- Frontend: 3 Flutter apps (Seller multi-platform) + React web (Admin/Buyer)
- Database: PostgreSQL + Redis
- Cloud: Google Cloud Platform (Cloud Run, Cloud SQL, Firebase)
- Payment: Stripe Connect (split payments, seller payouts)
- File Storage: Firebase Storage (product images, documents)

---

## 🏗️ System Architecture

### High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          NEPALIBAZZAR PLATFORM                          │
└─────────────────────────────────────────────────────────────────────────┘

                          ┌──────────────────────┐
                          │   USER FRONTENDS     │
                          └──────────────────────┘
                                    │
                ┌───────────────────┼───────────────────┐
                │                   │                   │
        ┌───────▼────────┐  ┌──────▼──────┐  ┌────────▼────────┐
        │  ADMIN PORTAL  │  │ SELLER APP  │  │ BUYER PORTAL    │
        │  (React Web)   │  │ (Flutter    │  │ (React Web +    │
        │                │  │  Multi-Plat)│  │  Flutter Mobile)│
        │ • Categories   │  │             │  │                 │
        │ • Coupons      │  │ • Onboarding│  │ • Browse        │
        │ • Sellers      │  │ • Products  │  │ • Search        │
        │ • Orders       │  │ • Orders    │  │ • Cart          │
        │ • Analytics    │  │ • Payouts   │  │ • Checkout      │
        │ • Disputes     │  │ • Analytics │  │ • Orders        │
        └───────┬────────┘  └──────┬──────┘  └────────┬────────┘
                │                   │                   │
                └───────────────────┼───────────────────┘
                        HTTPS REST API
                                    │
                    ┌───────────────▼───────────────┐
                    │   BACKEND API (Go + Gin)      │
                    │   Port: 8080 (Cloud Run)      │
                    ├───────────────────────────────┤
                    │ Auth Module                   │
                    │ • JWT validation              │
                    │ • Firebase Auth integration   │
                    │ • Role-based access control   │
                    ├───────────────────────────────┤
                    │ Domain Modules                │
                    │ • User/Seller/Admin           │
                    │ • Product/Category            │
                    │ • Order/Escrow                │
                    │ • Custom Requests/Bids        │
                    │ • Payment/Payout              │
                    │ • Review/Analytics            │
                    ├───────────────────────────────┤
                    │ Infrastructure Services       │
                    │ • Database Layer (Postgres)   │
                    │ • Cache Layer (Redis)         │
                    │ • File Storage Client         │
                    │ • Stripe Client               │
                    │ • Email/Notification Service  │
                    └───────────┬───────────────────┘
                                │
                ┌───────────────┼───────────────┐
                │               │               │
        ┌───────▼────────┐  ┌──▼───────────┐  ┌───────▼──────┐
        │  PostgreSQL    │  │   Redis      │  │ Firebase     │
        │  (Cloud SQL)   │  │ (Memorystore)│  │ Storage      │
        │                │  │              │  │ (prod img,   │
        │ • Users        │  │ • Sessions   │  │  KYC docs)   │
        │ • Sellers      │  │ • Cache      │  │              │
        │ • Products     │  │ • Queues     │  │ CDN: Cloud   │
        │ • Orders       │  │              │  │ CDN (images) │
        │ • Escrow       │  └──────────────┘  └──────────────┘
        │ • Categories   │
        │ • Audit Log    │
        └────────────────┘

        ┌─────────────────────────────────────┐
        │  EXTERNAL SERVICES                  │
        ├─────────────────────────────────────┤
        │ • Stripe Connect (payments)         │
        │ • Firebase Auth (sign-in)           │
        │ • Firebase Cloud Messaging (push)   │
        │ • SendGrid (email)                  │
        │ • Cloud Build (CI/CD)               │
        └─────────────────────────────────────┘
```

---

## ☁️ GCP Deployment Architecture

### Infrastructure Topology (asia-south1 / us-central1)

```
┌─────────────────────────────────────────────────────────────────┐
│                    GOOGLE CLOUD PLATFORM                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  COMPUTE LAYER                                         │   │
│  ├────────────────────────────────────────────────────────┤   │
│  │                                                        │   │
│  │  Cloud Run (Multi-region)                            │   │
│  │  ├─ Backend Service (nepalibazzar-api)             │   │
│  │  │  └─ 2 instances (US + Asia failover)           │   │
│  │  │     Memory: 512MB, CPU: 1, Timeout: 60s         │   │
│  │  │     Concurrency: 80 requests/instance          │   │
│  │  │     Auto-scaling: 1-50 instances               │   │
│  │  │                                                 │   │
│  │  └─ Health Check: /health (5s interval)           │   │
│  │                                                    │   │
│  └────────────────────────────────────────────────────┘   │
│                                                            │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  DATA LAYER                                            │   │
│  ├────────────────────────────────────────────────────────┤   │
│  │                                                        │   │
│  │  Cloud SQL (PostgreSQL 14+)                          │   │
│  │  ├─ Primary Instance (10GB SSD)                      │   │
│  │  │  └─ Machine: db-custom-2-8192 (2 vCPU, 8GB RAM) │   │
│  │  │     Connections: 200 max                         │   │
│  │  │     Backup: Daily snapshots (7-day retention)   │   │
│  │  │                                                  │   │
│  │  ├─ Read Replica (standby for failover)             │   │
│  │  │  └─ Auto-failover enabled                       │   │
│  │  │                                                  │   │
│  │  └─ Automated Backups (PITR to 7 days)             │   │
│  │                                                     │   │
│  │  Cloud Memorystore for Redis                        │   │
│  │  ├─ Standard Tier (1GB memory)                      │   │
│  │  ├─ HA Replica for failover                        │   │
│  │  └─ Eviction policy: allkeys-lru (5-min TTL)      │   │
│  │                                                     │   │
│  │  Firestore (Minimal - Auth only)                    │   │
│  │  └─ Collections: Firebase Auth tokens (auto)       │   │
│  │                                                     │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  STORAGE LAYER                                         │   │
│  ├────────────────────────────────────────────────────────┤   │
│  │                                                        │   │
│  │  Firebase Storage Buckets                             │   │
│  │  ├─ nepalibazzar-products (product images)           │   │
│  │  │  └─ CDN: Cloud CDN (auto-cached)                │   │
│  │  │                                                   │   │
│  │  └─ nepalibazzar-kyc (seller documents)             │   │
│  │     └─ Soft delete (30-day purge)                  │   │
│  │                                                     │   │
│  │  Cloud CDN                                          │   │
│  │  └─ TTL: 3600 seconds, origin timeout: 10s         │   │
│  │                                                     │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  NETWORKING                                            │   │
│  ├────────────────────────────────────────────────────────┤   │
│  │                                                        │   │
│  │  Cloud Load Balancer (HTTPS)                         │   │
│  │  ├─ SSL/TLS termination (auto-renewal)              │   │
│  │  ├─ Rate limiting: 1000 req/min per IP             │   │
│  │  └─ DDoS protection (automatic)                      │   │
│  │                                                      │   │
│  │  Cloud Armor                                        │   │
│  │  └─ WAF rules (SQL injection, XSS blocks)          │   │
│  │                                                     │   │
│  │  VPC (Subnet: 10.0.0.0/24)                         │   │
│  │  ├─ Cloud Run (serverless - no VPC required)       │   │
│  │  └─ Cloud SQL (Private IP: 10.0.0.10)              │   │
│  │  └─ Cloud Memorystore (Private IP: 10.0.0.11)      │   │
│  │                                                     │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  CI/CD & MONITORING                                    │   │
│  ├────────────────────────────────────────────────────────┤   │
│  │                                                        │   │
│  │  Cloud Build                                          │   │
│  │  ├─ Trigger: GitHub repo push (main branch)         │   │
│  │  ├─ Build steps:                                     │   │
│  │  │  1. Lint & test Go backend                       │   │
│  │  │  2. Build Docker image (multi-stage)             │   │
│  │  │  3. Push to Container Registry                   │   │
│  │  │  4. Deploy to Cloud Run                          │   │
│  │  │  5. Run smoke tests                              │   │
│  │  └─ Build time: ~8 minutes                          │   │
│  │                                                      │   │
│  │  Cloud Logging & Monitoring                         │   │
│  │  ├─ Application logs (Cloud Logging)                │   │
│  │  ├─ Error Reporting (auto crash detection)         │   │
│  │  ├─ Cloud Trace (request tracing)                   │   │
│  │  └─ Metrics: Latency, error rate, RPS              │   │
│  │                                                      │   │
│  │  Cloud Scheduler                                    │   │
│  │  └─ Daily: Database backup check, cache cleanup    │   │
│  │                                                     │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  SECRETS & CONFIGURATION                              │   │
│  ├────────────────────────────────────────────────────────┤   │
│  │                                                        │   │
│  │  Secret Manager                                       │   │
│  │  ├─ DATABASE_URL (PostgreSQL connection)            │   │
│  │  ├─ REDIS_URL (Memorystore connection)              │   │
│  │  ├─ JWT_SECRET (signing key)                        │   │
│  │  ├─ STRIPE_SECRET_KEY                               │   │
│  │  ├─ STRIPE_WEBHOOK_SECRET                           │   │
│  │  ├─ Firebase Service Account JSON                   │   │
│  │  ├─ SendGrid API Key                                │   │
│  │  └─ Rotation: Every 90 days                         │   │
│  │                                                      │   │
│  │  Deployment Config (cloudbuild.yaml)                │   │
│  │  └─ Environment variables injected from Secret Mgr  │   │
│  │                                                     │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│        EXTERNAL INTEGRATIONS (Outside GCP)              │
├─────────────────────────────────────────────────────────┤
│                                                         │
│ Stripe (Payment Processing)                            │
│ ├─ Connect accounts (for seller payouts)              │
│ ├─ Webhook endpoint: /webhooks/stripe/connect         │
│ └─ PCI compliance: Card not stored (Stripe handles)   │
│                                                        │
│ Firebase Auth (Authentication)                        │
│ ├─ OAuth providers: Google, Email/Password            │
│ ├─ JWT tokens validated in backend                    │
│ └─ Firestore minimal (auth tokens only)              │
│                                                        │
│ Firebase Cloud Messaging (Push Notifications)         │
│ ├─ Order status updates                              │
│ ├─ Bid notifications                                 │
│ └─ Message queue: Cloud Tasks (async)               │
│                                                        │
│ SendGrid (Email Service)                              │
│ ├─ Admin invitations                                 │
│ ├─ Order confirmations                               │
│ ├─ Seller payouts (escrow release)                  │
│ └─ Transactional emails (< 500/day MVP)             │
│                                                        │
└─────────────────────────────────────────────────────────┘
```

### Deployment Flow (CI/CD)

```
┌──────────────────────────────────────────────────────────────┐
│  Developer Pushes to GitHub (main branch)                   │
└──────────────────────────────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │ Cloud Build Trigger Activated        │
        │ (Webhook from GitHub)                │
        └───────────────────────────────────────┘
                            │
        ┌──────────────────┬─┴──────────────────┐
        │                  │                    │
    Code Quality      Build Backend       Publish
    ┌───────────┐    ┌──────────────┐    ┌───────┐
    │ Lint      │    │ Go test      │    │ Image │
    │ Security  │    │ Build binary │    │ push  │
    │ scan (5m) │    │ (8 min)      │    │ (2m)  │
    └─────▲─────┘    └──────┬───────┘    └───┬───┘
          │                 │                │
          └─────────────────┼────────────────┘
                            │
                            ▼
            ┌──────────────────────────────┐
            │ Deploy to Cloud Run          │
            │ • Blue-Green deployment      │
            │ • 5-min canary (10% traffic) │
            │ • Automatic rollback if fails│
            │ (Total: 18 minutes)          │
            └──────────────────────────────┘
                            │
                            ▼
            ┌──────────────────────────────┐
            │ Run Smoke Tests              │
            │ • /health check              │
            │ • Auth flow test             │
            │ • Sample API calls           │
            └──────────────────────────────┘
                            │
        ┌───────────────────┴──────────────────┐
        │                                      │
   All Tests Pass                    Tests Failed
        │                                      │
        ▼                                      ▼
    Live to 100%            Rollback Previous Build
    Notify Slack            Alert Team
```

---

## 🗄️ Database Schema (PostgreSQL)

### Comprehensive Schema Overview

```sql
-- Core Users (RBAC Foundation)
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  role ENUM('CONSUMER', 'SELLER', 'ADMIN') NOT NULL,
  status ENUM('ACTIVE', 'PENDING_VERIFICATION', 'SUSPENDED', 'DELETED'),
  firebase_uid VARCHAR(255) UNIQUE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  INDEX idx_email, idx_firebase_uid
);

-- Seller Onboarding (8-Milestone Tracking)
CREATE TABLE sellers (
  id UUID PRIMARY KEY REFERENCES users(id),
  business_name VARCHAR(255) NOT NULL,
  
  -- 8 Milestone Timestamps
  milestone_1_account_created_at TIMESTAMP,
  milestone_2_profile_setup_at TIMESTAMP,
  milestone_3_documents_uploaded_at TIMESTAMP,
  milestone_4_product_proof_at TIMESTAMP,
  milestone_5_provisional_approval_at TIMESTAMP,
  milestone_6_payout_setup_at TIMESTAMP,
  milestone_7_field_verification_at TIMESTAMP,
  milestone_8_fully_verified_at TIMESTAMP,
  
  -- Payment & Verification
  stripe_connect_account_id VARCHAR(255) UNIQUE,
  bank_verified_at TIMESTAMP NULL,
  verification_status ENUM('PENDING', 'APPROVED', 'REJECTED', 'SUSPENDED'),
  
  -- Business Details
  registration_number VARCHAR(100),
  tax_id VARCHAR(100),
  location_country VARCHAR(10),
  location_state VARCHAR(50),
  
  -- Document References
  kyc_documents JSONB, -- {id, type, verified_at, storage_path}
  
  -- Metrics
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  INDEX idx_verification_status, idx_stripe_account
);

-- Product Master
CREATE TABLE products (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL REFERENCES sellers(id),
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  sku VARCHAR(100),
  category_id UUID NOT NULL REFERENCES categories(id),
  
  -- Pricing (Multi-currency ready)
  base_price_usd DECIMAL(10, 2) NOT NULL,
  
  -- Inventory
  quantity_in_stock INTEGER NOT NULL DEFAULT 0,
  reserved_quantity INTEGER NOT NULL DEFAULT 0,
  
  -- Media (Firebase Storage paths)
  image_primary VARCHAR(500), -- gs://bucket/product_id/primary.jpg
  images_secondary JSONB,     -- [{url, alt_text, created_at}]
  
  -- Customization Support
  customization_supported BOOLEAN DEFAULT FALSE,
  customization_options JSONB, -- {color, size, engraving, etc}
  
  -- Featured Flag (Admin)
  is_featured BOOLEAN DEFAULT FALSE,
  featured_at TIMESTAMP NULL,
  
  -- Status
  status ENUM('ACTIVE', 'DRAFT', 'INACTIVE', 'DISCONTINUED') DEFAULT 'DRAFT',
  
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  INDEX idx_seller_id, idx_category_id, idx_status, idx_search_text
);

-- Categories (Hierarchical 3-Level)
CREATE TABLE categories (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  description TEXT,
  parent_id UUID REFERENCES categories(id), -- NULL for L1
  level INT, -- 1, 2, or 3
  display_order INT,
  
  -- SEO & Search
  keywords_json JSONB, -- ["shawl", "pashmina", "himalayan"]
  tags_json JSONB,
  
  -- Image (Firebase Storage)
  image_url VARCHAR(500),
  
  status ENUM('ACTIVE', 'INACTIVE', 'ARCHIVED') DEFAULT 'ACTIVE',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  INDEX idx_parent_id, idx_slug, idx_level
);

-- Orders (ACID-compliant checkout)
CREATE TABLE orders (
  id UUID PRIMARY KEY,
  
  -- Participants
  buyer_id UUID NOT NULL REFERENCES users(id),
  seller_ids UUID[] NOT NULL, -- Multiple sellers (batch order split)
  
  -- Source
  source ENUM('DIRECT_PURCHASE', 'CUSTOM_REQUEST_ACCEPTANCE'),
  custom_request_id UUID REFERENCES custom_requests(id),
  
  -- Status (State Machine)
  status ENUM(
    'PENDING_PAYMENT',
    'PAYMENT_CONFIRMED',
    'ORDER_CONFIRMED',
    'PREPARING_SHIPMENT',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED',
    'REFUNDED'
  ) DEFAULT 'PENDING_PAYMENT',
  
  -- Financial
  subtotal_usd DECIMAL(10, 2) NOT NULL,
  tax_usd DECIMAL(10, 2) DEFAULT 0,
  shipping_cost_usd DECIMAL(10, 2) DEFAULT 0,
  platform_fee_usd DECIMAL(10, 2) NOT NULL, -- Usually 10-15% of subtotal
  total_usd DECIMAL(10, 2) NOT NULL,
  
  -- Stripe Payment
  stripe_payment_intent_id VARCHAR(255) UNIQUE,
  payment_status ENUM('PENDING', 'SUCCEEDED', 'FAILED', 'CANCELLED') DEFAULT 'PENDING',
  
  -- Shipping
  shipping_address_id UUID NOT NULL REFERENCES shipping_addresses(id),
  shipment_tracking_number VARCHAR(100),
  shipping_carrier VARCHAR(50), -- DHL, FedEx, UPS, Local Courier
  
  -- Dates
  created_at TIMESTAMP DEFAULT NOW(),
  payment_confirmed_at TIMESTAMP NULL,
  shipped_at TIMESTAMP NULL,
  delivered_at TIMESTAMP NULL,
  cancelled_at TIMESTAMP NULL,
  
  INDEX idx_buyer_id, idx_status, idx_payment_intent_id
);

-- Order Items (Per-seller items in multi-vendor orders)
CREATE TABLE order_items (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id),
  seller_id UUID NOT NULL REFERENCES sellers(id),
  
  quantity INT NOT NULL,
  unit_price_usd DECIMAL(10, 2) NOT NULL,
  total_price_usd DECIMAL(10, 2) NOT NULL, -- quantity * unit_price
  
  -- Selected Customizations
  customization_selections JSONB, -- {color: "red", size: "L"}
  
  -- Fulfillment Status
  fulfillment_status ENUM(
    'PENDING_SELLER',
    'PREPARING',
    'READY_TO_SHIP',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED'
  ) DEFAULT 'PENDING_SELLER',
  
  created_at TIMESTAMP DEFAULT NOW(),
  INDEX idx_order_id, idx_seller_id
);

-- Escrow (Payment Holding)
CREATE TABLE escrow_accounts (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL REFERENCES orders(id),
  seller_id UUID NOT NULL REFERENCES sellers(id),
  
  -- Total Amount Held
  amount_usd DECIMAL(10, 2) NOT NULL,
  
  -- Status (State Machine)
  status ENUM(
    'HELD',
    'RELEASED_TO_SELLER',
    'REFUNDED_TO_BUYER',
    'DISPUTED'
  ) DEFAULT 'HELD',
  
  -- Dates
  created_at TIMESTAMP DEFAULT NOW(),
  released_at TIMESTAMP NULL,
  refunded_at TIMESTAMP NULL,
  dispute_raised_at TIMESTAMP NULL,
  
  -- Dispute Notes (if any)
  dispute_reason VARCHAR(500),
  dispute_notes JSONB,
  
  INDEX idx_order_id, idx_seller_id, idx_status
);

-- Payouts (Seller Earnings)
CREATE TABLE payouts (
  id UUID PRIMARY KEY,
  seller_id UUID NOT NULL REFERENCES sellers(id),
  stripe_payout_id VARCHAR(255) UNIQUE,
  
  -- Amount
  gross_amount_usd DECIMAL(10, 2) NOT NULL,
  platform_fee_usd DECIMAL(10, 2) NOT NULL,
  net_amount_usd DECIMAL(10, 2) NOT NULL,
  
  -- Status
  status ENUM(
    'PENDING',
    'IN_TRANSIT',
    'DELIVERED',
    'FAILED',
    'DISPUTED'
  ) DEFAULT 'PENDING',
  
  -- Period
  period_start_date DATE NOT NULL,
  period_end_date DATE NOT NULL,
  
  -- Dates
  created_at TIMESTAMP DEFAULT NOW(),
  delivered_at TIMESTAMP NULL,
  
  INDEX idx_seller_id, idx_status, idx_period
);

-- Coupons (Global + Seller-Scoped)
CREATE TABLE coupons (
  id UUID PRIMARY KEY,
  code VARCHAR(50) UNIQUE NOT NULL,
  
  -- Ownership
  created_by_admin_id UUID REFERENCES admin_users(id),
  seller_id UUID REFERENCES sellers(id), -- NULL = global coupon
  
  -- Discount (Absolute or Percentage)
  discount_type ENUM('FIXED', 'PERCENTAGE'),
  discount_value DECIMAL(10, 2) NOT NULL,
  max_discount_usd DECIMAL(10, 2), -- For percentages
  
  -- Applicability
  min_order_value_usd DECIMAL(10, 2) DEFAULT 0,
  applicable_to_all_products BOOLEAN DEFAULT TRUE,
  applicable_products_ids UUID[],
  applicable_to_all_sellers BOOLEAN DEFAULT TRUE,
  applicable_seller_ids UUID[],
  
  -- Availability
  max_uses INT DEFAULT NULL, -- NULL = unlimited
  max_uses_per_user INT DEFAULT 1,
  valid_from TIMESTAMP NOT NULL,
  valid_until TIMESTAMP NOT NULL,
  
  status ENUM('ACTIVE', 'INACTIVE', 'EXPIRED') DEFAULT 'ACTIVE',
  created_at TIMESTAMP DEFAULT NOW(),
  
  INDEX idx_code, idx_seller_id, idx_status
);

-- Custom Requests (Reverse Bidding)
CREATE TABLE custom_requests (
  id UUID PRIMARY KEY,
  buyer_id UUID NOT NULL REFERENCES users(id),
  
  -- Request Type
  request_type ENUM('ONE_OFF_CUSTOM', 'BULK_ORDER', 'MATERIAL_SOURCING'),
  
  -- Details
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  images_urls JSONB, -- [{url, caption}] uploaded by buyer
  
  -- Bidding Parameters
  is_sealed_bid BOOLEAN DEFAULT TRUE,
  budget_min_usd DECIMAL(10, 2),
  budget_max_usd DECIMAL(10, 2),
  bid_deadline TIMESTAMP NOT NULL,
  
  -- Status (State Machine)
  status ENUM(
    'OPEN_FOR_BIDS',
    'BID_CLOSED',
    'BID_AWARDED',
    'IN_PROGRESS',
    'COMPLETED',
    'CANCELLED'
  ) DEFAULT 'OPEN_FOR_BIDS',
  
  created_at TIMESTAMP DEFAULT NOW(),
  closed_at TIMESTAMP NULL,
  INDEX idx_buyer_id, idx_status, idx_bid_deadline
);

-- Bids (Sealed or Open)
CREATE TABLE bids (
  id UUID PRIMARY KEY,
  custom_request_id UUID NOT NULL REFERENCES custom_requests(id),
  seller_id UUID NOT NULL REFERENCES sellers(id),
  
  -- Bid Details
  title VARCHAR(255),
  description TEXT,
  proposed_price_usd DECIMAL(10, 2) NOT NULL,
  delivery_days INT,
  
  -- Visibility (Business Logic)
  is_sealed BOOLEAN DEFAULT TRUE, -- Other sellers can't see until bid closed
  is_accepted BOOLEAN DEFAULT FALSE,
  accepted_at TIMESTAMP NULL,
  
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  UNIQUE (custom_request_id, seller_id), -- One bid per seller per request
  INDEX idx_custom_request_id, idx_seller_id, idx_is_accepted
);

-- Reviews & Ratings
CREATE TABLE reviews (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL REFERENCES orders(id),
  reviewer_id UUID NOT NULL REFERENCES users(id), -- buyer or seller
  reviewed_user_id UUID NOT NULL REFERENCES users(id),
  
  -- Review Content
  rating INT CHECK (rating >= 1 AND rating <= 5),
  title VARCHAR(255),
  content TEXT,
  
  -- Review Type
  review_type ENUM('PRODUCT_QUALITY', 'SELLER_SERVICE', 'SHIPPING'),
  
  -- Verification (Incentivize verified reviews)
  is_verified_purchase BOOLEAN DEFAULT TRUE,
  is_seller_response BOOLEAN DEFAULT FALSE,
  
  -- Status
  status ENUM('PUBLISHED', 'FLAGGED', 'REMOVED') DEFAULT 'PUBLISHED',
  
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  INDEX idx_reviewed_user_id, idx_order_id
);

-- Admin Users (RBAC)
CREATE TABLE admin_users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  firebase_uid VARCHAR(255) UNIQUE,
  
  -- Google OAuth (for login)
  google_id VARCHAR(500),
  google_email VARCHAR(255),
  google_auth_token_encrypted VARCHAR(500),
  
  -- Role Assignment
  role_id UUID NOT NULL REFERENCES admin_roles(id),
  
  -- Status
  status ENUM('ACTIVE', 'INVITED', 'SUSPENDED', 'DEACTIVATED') DEFAULT 'INVITED',
  last_login_at TIMESTAMP NULL,
  
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  created_by_admin_id UUID REFERENCES admin_users(id),
  
  INDEX idx_email, idx_role_id
);

-- Admin Roles (RBAC Permissions)
CREATE TABLE admin_roles (
  id UUID PRIMARY KEY,
  name VARCHAR(100) UNIQUE NOT NULL, -- SUPER_ADMIN, ADMIN, CHECKER
  description TEXT,
  
  -- Permissions (JSON Array)
  permissions JSONB, -- ["users.read", "users.write", "products.delete", etc.]
  
  is_editable BOOLEAN DEFAULT FALSE, -- System roles can't be edited
  created_at TIMESTAMP DEFAULT NOW(),
  
  INDEX idx_name
);

-- Audit Log (Compliance & Compliance)
CREATE TABLE audit_logs (
  id BIGSERIAL PRIMARY KEY,
  actor_id UUID NOT NULL REFERENCES users(id),
  actor_type ENUM('USER', 'ADMIN_USER'),
  
  -- Action
  resource_type VARCHAR(50), -- 'product', 'seller', 'order', 'coupon'
  resource_id UUID,
  action VARCHAR(50), -- 'CREATE', 'UPDATE', 'DELETE', 'APPROVE', 'REFUND'
  
  -- Changes
  old_values JSONB,
  new_values JSONB,
  
  -- Context
  ip_address INET,
  user_agent VARCHAR(500),
  
  created_at TIMESTAMP DEFAULT NOW(),
  
  INDEX idx_actor_id, idx_resource_type, idx_resource_id, idx_created_at
);

-- Shipping Addresses
CREATE TABLE shipping_addresses (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  
  full_name VARCHAR(255) NOT NULL,
  phone_number VARCHAR(20) NOT NULL,
  street_address VARCHAR(500) NOT NULL,
  city VARCHAR(100) NOT NULL,
  state_province VARCHAR(100),
  postal_code VARCHAR(20) NOT NULL,
  country_code CHAR(2) NOT NULL, -- ISO 3166-1 alpha-2
  
  is_default BOOLEAN DEFAULT FALSE,
  
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  INDEX idx_user_id
);

-- Shopping Cart (Session-based, usually in Redis but backup in DB)
CREATE TABLE shopping_carts (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  
  items JSONB, -- [{product_id, seller_id, quantity, customization_selections}]
  
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  expires_at TIMESTAMP NOT NULL,
  
  INDEX idx_user_id, idx_expires_at
);

-- Seller Follows (Users can follow sellers)
CREATE TABLE seller_follows (
  id UUID PRIMARY KEY,
  follower_user_id UUID NOT NULL REFERENCES users(id),
  followed_seller_id UUID NOT NULL REFERENCES sellers(id),
  
  created_at TIMESTAMP DEFAULT NOW(),
  
  UNIQUE (follower_user_id, followed_seller_id),
  INDEX idx_followed_seller_id
);

-- Favorites (Users can favorite products)
CREATE TABLE favorites (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  product_id UUID NOT NULL REFERENCES products(id),
  
  created_at TIMESTAMP DEFAULT NOW(),
  
  UNIQUE (user_id, product_id),
  INDEX idx_user_id, idx_product_id
);
```

### Indexing Strategy

| Table | Index | Purpose | Type |
|-------|-------|---------|------|
| users | (email) | Fast login lookups | UNIQUE |
| sellers | (stripe_connect_account_id) | Payment integration | UNIQUE |
| products | (seller_id, status) | List seller products | COMPOSITE |
| products | (category_id) | Category browsing | BTREE |
| orders | (buyer_id, status) | Buyer order history | COMPOSITE |
| orders | (created_at DESC) | Recent orders feed | BTREE |
| order_items | (order_id, seller_id) | Seller fulfillment | COMPOSITE |
| escrow_accounts | (status, created_at) | Pending payouts report | COMPOSITE |
| payouts | (seller_id, period_start_date) | Seller payout history | COMPOSITE |
| custom_requests | (status, bid_deadline) | Active requests | COMPOSITE |
| bids | (custom_request_id, is_accepted) | Bid acceptance | COMPOSITE |
| audit_logs | (actor_id, created_at DESC) | Audit trail | COMPOSITE |

### Key Database Constraints

```sql
-- Prevent seller from buying own products
ALTER TABLE orders ADD CONSTRAINT check_no_self_buy
CHECK (buyer_id != ANY(seller_ids));

-- Inventory locking during checkout
ALTER TABLE products ADD CONSTRAINT check_inventory_lock
CHECK (quantity_in_stock >= 0 AND reserved_quantity >= 0);

-- Escrow amounts must match order line items
ALTER TABLE escrow_accounts ADD CONSTRAINT escrow_matches_order
CHECK (amount_usd > 0);

-- Logical: Refund amount can't exceed order total
-- (Enforced at application layer with transaction)

-- One seller address per seller
ALTER TABLE sellers ADD UNIQUE (id, location_country);

-- Admin roles system roles immutable
ALTER TABLE admin_roles ADD CONSTRAINT system_roles_immutable
CHECK (is_editable = TRUE OR name IN ('SUPER_ADMIN', 'ADMIN', 'CHECKER'));
```

---

## 🔐 Security Architecture

### Authentication & Authorization Flow

```
┌──────────────────────────────────────────────────────────────┐
│ USER INITIATES LOGIN (Firebase Auth)                        │
└──────────────────────────────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │ Firebase Auth (Client-side)           │
        │ • Email/password OR Google OAuth2     │
        │ • Returns ID Token (JWT)              │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │ API Request with Authorization Header │
        │ Authorization: Bearer {ID_TOKEN}      │
        └───────────────────────────────────────┘
                            │
        ┌───────────────────┴──────────────────┐
        │                                      │
        ▼                                      ▼
┌───────────────────────┐          ┌─────────────────────┐
│ Backend Auth Middleware        │ Backend Auth Middleware
│ (Go)                           │                      │
│ 1. Extract JWT from header     │                      │
│ 2. Verify signature (public    │                      │
│    key from Firebase)           │                      │
│ 3. Check expiry                │                      │
│ 4. Extract user claims         │                      │
│    (uid, email, role)          │                      │
│ 5. Load user context           │                      │
│    from PostgreSQL             │                      │
│ 6. Check if account active     │                      │
│    (not suspended/deleted)     │                      │
└─────────┬──────────────────────┘
          │
          ▼
  ┌─────────────────────────────────────┐
  │ Request Handler (Role-based check)  │
  │ • Admin-only endpoints?             │
  │   → Check user.role == ADMIN        │
  │   → Check admin permissions (DB)    │
  │ • Seller-only endpoints?            │
  │   → Check user.role == SELLER       │
  │   → Is seller_id matching URL param?│
  │   → Check seller onboarding status  │
  │ • Buyer-only endpoints?             │
  │   → Check resource ownership        │
  │   (buyer_id matches their ID)       │
  └─────────────────────────────────────┘
          │
          ▼
  ┌─────────────────────────────────────┐
  │ Authorization Decision              │
  │ allowed? → proceed | denied? → 403  │
  └─────────────────────────────────────┘
```

### RBAC Model (3 Tiers)

```
USERS
├─ CONSUMER (Buyer)
│  ├─ Browse products
│  ├─ Create custom requests
│  ├─ Submit bids
│  ├─ Checkout
│  ├─ Track orders
│  └─ Leave reviews
│
├─ SELLER
│  ├─ Manage own products
│  ├─ View custom requests
│  ├─ Submit bids
│  ├─ View own orders
│  ├─ Manage inventory
│  ├─ Upload KYC docs
│  ├─ Setup Stripe Connect
│  └─ View payout history
│
└─ ADMIN (Tiered System)
   ├─ SUPER_ADMIN
   │  ├─ All ADMIN permissions
   │  ├─ Create/remove admins
   │  ├─ Assign roles
   │  ├─ Audit logs access
   │  └─ System configuration
   │
   ├─ ADMIN
   │  ├─ Manage categories
   │  ├─ Manage coupons (global)
   │  ├─ Manage products (Nepalibazzar house)
   │  ├─ View all orders
   │  ├─ Manage seller verification
   │  ├─ Order overrides/refunds
   │  ├─ Analytics dashboard
   │  └─ Send announcements
   │
   └─ CHECKER (Limited)
       ├─ View seller KYC docs
       ├─ Approve/reject sellers
       ├─ Flag products (quality)
       └─ Read analytics (no write)
```

### Security Measures

| Layer | Control | Implementation |
|-------|---------|-----------------|
| **Network** | HTTPS/TLS | Cloud Load Balancer + auto-renewal |
| **Network** | DDoS protection | Cloud Armor (automatic) |
| **Network** | WAF | Cloud Armor rules (SQL injection, XSS) |
| **API** | Rate limiting | 1000 req/min per IP |
| **API** | Input validation | Go validators on all endpoints |
| **API** | CORS** | Whitelist frontend domains |
| **Auth** | JWT signature | Firebase public key verification |
| **Auth** | Session timeout | 24-hour token expiry |
| **Auth** | Token refresh | Refresh tokens (Firebase) |
| **Data** | SQL injection | Prepared statements (Go `database/sql`) |
| **Data** | Password hashing | Firebase Auth (bcrypt, argon2) |
| **Data** | Sensitive data** | Encrypted at rest (GCP KMS) |
| **Files** | Secure upload | Pre-signed URLs, file type validation |
| **Files** | Access control | Firebase Storage JWT auth |
| **Payment** | PCI compliance | No card data stored (Stripe) |
| **Payment** | Webhook verification | Stripe signature validation |
| **Audit** | Action logging | All admin/payment actions logged |

---

## 💳 Payment Architecture (Stripe Connect)

### Checkout Flow (Buyer → Seller → Platform)

```
┌──────────────────────────────────────────────────────────────┐
│ BUYER INITIATES CHECKOUT                                     │
│ Cart: [Product A from Seller 1, Product B from Seller 2]    │
└──────────────────────────────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │ BACKEND: Process Checkout             │
        │ ────────────────────────────────────── │
        │                                       │
        │ 1. Validate cart items               │
        │    • Check inventory (RELOCK)         │
        │    • Verify prices                    │
        │    • Apply coupons                    │
        │                                       │
        │ 2. Calculate Order Total             │
        │    • Payment method breakdown:        │
        │                                       │
        │    Subtotal: $200 (Seller 1: $100)   │
        │              (Seller 2: $100)         │
        │                                       │
        │    Shipping: $10                      │
        │    Tax (local): $18                   │
        │                                       │
        │    Platform Fee: $31.20 (13% of sub) │
        │    = ($200 * 0.13) + $6 + $1.20 tax  │
        │                                       │
        │    TOTAL TO CHARGE: $259.20           │
        │                                       │
        │ 3. Create Stripe Payment Intent      │
        │    intent = Stripe.paymentIntents    │
        │    .create({                          │
        │      amount: 25920, // cents          │
        │      currency: 'usd',                │
        │      customer: buyer_stripe_id,      │
        │      metadata: {order_id, buyer_id}  │
        │    })                                │
        │                                       │
        │ 4. Return client_secret to frontend  │
        │                                       │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │ FRONTEND: Stripe Elements            │
        │ ────────────────────────────────────── │
        │ • Collect card details              │
        │ • Call Stripe.confirmPayment()       │
        │ • Returns payment status             │
        └───────────────────────────────────────┘
                            │
        ┌───────────────────┴──────────────────┐
        │                                      │
   Payment Succeeded                      Payment Failed
        │                                      │
        ▼                                      ▼
┌──────────────────────────────┐    ┌─────────────────────┐
│ WEBHOOK: Stripe → Backend    │    │ Return error to user
│ Event: payment_intent.        │    │ Release inventory   │
│        succeeded              │    │ Clear reservation   │
│                               │    └─────────────────────┘
│ 1. Verify webhook signature │
│ 2. Mark Order status:       │
│    PAYMENT_CONFIRMED        │
│ 3. Create Escrow Accounts   │
│    • Seller 1: Hold $100    │
│    • Seller 2: Hold $100    │
│    • Platform: Hold $31.20  │
│                               │
│ 4. Send Notifications       │
│    • Buyer: "Payment confirmed"
│    • Seller 1 & 2: "New order"
│    (asynchronously)         │
│                               │
│ 5. Update Order Status:     │
│    ORDER_CONFIRMED          │
│                               │
└──────────────────────────────┘
            │
            ▼
┌──────────────────────────────────────┐
│ SELLER FULFILLS ORDER                │
│ ────────────────────────────────────── │
│ 1. Seller ships product             │
│ 2. Updates tracking in Admin        │
│ 3. Backend marks: SHIPPED           │
│ 4. (Notification to buyer)          │
└──────────────────────────────────────┘
            │
            ▼
┌──────────────────────────────────────┐
│ DELIVERY & REVIEW PERIOD             │
│ ────────────────────────────────────── │
│ 1. Buyer receives product           │
│ 2. Escrow hold → 14-day dispute win │
│ 3. Buyer can request refund (24hrs) │
│ 4. Or mark delivered + review       │
└──────────────────────────────────────┘
            │
            ▼
┌──────────────────────────────────────┐
│ ESCROW RELEASE → SELLER PAYOUT       │
│ ────────────────────────────────────── │
│ 1. Backend: Check order.delivered == true
│    AND dispute_window = closed      │
│                                      │
│ 2. Stripe Transfer API:             │
│    transfer = Stripe.transfers      │
│    .create({                         │
│      amount: 10000, // $100 cents    │
│      currency: 'usd',               │
│      destination: seller_stripe_id, │
│      source_transaction: charge_id  │
│    })                               │
│                                     │
│ 3. Create Payout Record:            │
│    seller_payouts table             │
│    {seller_id, order_id,            │
│     gross: $100, fee: $13,          │
│     net: $87}                       │
│                                     │
│ 4. Mark Escrow: RELEASED_TO_SELLER │
│                                     │
│ 5. Seller receives (2-5 days)      │
│                                     │
└──────────────────────────────────────┘

FINANCIAL BREAKDOWN:
┌─────────────────────────────────────┐
│ Buyer Pays:        $259.20         │
├─────────────────────────────────────┤
│ Seller 1 Receives:   $87.00        │
│  (from $100 * 0.87)                │
│ Seller 2 Receives:   $87.00        │
│  (from $100 * 0.87)                │
├─────────────────────────────────────┤
│ Platform Keeps:     $31.20*        │
│  (includes tax overage, payment    │
│   processing fee, profit margin)   │
├─────────────────────────────────────┤
│ Shipping/Logistics:  $10.00        │
│  (Buyer's cost, handled separately)│
└─────────────────────────────────────┘

* Platform fee breakdown:
  - Onboarding fee: $5/seller (one-time)
  - Transaction fee: 13% of order value
  - Payment processing: 2.9% + $0.30 (Stripe)
  = (200 * 0.13) + (200 * 0.029 + 0.30)
  = $26 + $6.20 = $32.20 (covers fees + margin)
```

### Seller Payout Workflow

```
┌────────────────────────────────────┐
│ Daily: 14:00 UTC Job               │
│ finds orders ready for payout       │
│ (delivered + no dispute)            │
└────────────────────────────────────┘
                │
                ▼
┌────────────────────────────────────┐
│ Group by Seller                     │
│ Sum payable amounts per seller      │
└────────────────────────────────────┘
                │
                ▼
┌────────────────────────────────────┐
│ For each seller:                   │
│ 1. Verify Stripe Connect account   │
│ 2. Deduct platform comm (13%)       │
│ 3. Call Stripe Transfer API        │
│ 4. Create payout record            │
│ 5. Send email notification         │
└────────────────────────────────────┘
                │
                ▼
┌────────────────────────────────────┐
│ Seller Status:                      │
│ • In Transit (2-5 business days)   │
│ • Delivered (funds in bank)        │
│ • Failed (retry next day)          │
└────────────────────────────────────┘
```

### Refund Flow (if buyer requests refund)

```
Buyer requests refund within 24 hours of delivery

Backend:
1. Check order.status = DELIVERED
2. Check dispute_window = open (14 days)
3. Verify refund reason (quality / item didn't arrive)
4. Call Stripe Refund API:
   refund = Stripe.refunds.create({
     charge_id: original_charge_id,
     amount: refund_amount_cents,
     reason: 'requested_by_customer',
     metadata: {order_id}
   })
5. Mark escrow: REFUNDED_TO_BUYER
6. Mark order: REFUNDED
7. Notify Seller (dispute raised)
8. Return refund status to buyer

Seller can appeal within 7 days
If appealed:
  - Admin reviews evidence
  - Decides: FULL_REFUND, PARTIAL_REFUND, or NO_REFUND
  - Executes corresponding Stripe refund
```

---

## 🚀 Scalability Roadmap

### Phase 1: MVP (0-3 months, <1K users)

**Goals**:
- Single shared backend handles ~100 RPS
- Basic marketplace functionality
- Simple inventory locking
- Direct payment processing

**Infrastructure**:
```
Cost/Month: ~$80-100
├─ Cloud Run: 1 instance, 512MB RAM (~$8)
├─ Cloud SQL: db-custom-2-8192 (~$40)
├─ Redis (Memorystore): 1GB (~$12)
├─ Firebase Storage: <10GB (~$5)
├─ Cloud CDN: <1TB (~$10)
└─ Misc (logs, secrets, etc): ~$15
```

**Database**:
- Single-region PostgreSQL
- No read replicas
- Basic indexing (as per schema above)
- Manual backups (daily snapshots)

**Cache**:
- Session storage (user tokens)
- Product list cache (1-hour TTL)
- Category tree (memory)

**Features**:
- ✅ Core CRUD (users, sellers, products)
- ✅ Basic checkout (single seller)
- ✅ Seller onboarding (8-milestone form)
- ✅ Category management
- ✅ Reviews (post-delivery)
- ❌ Advanced analytics
- ❌ Bulk operations

---

### Phase 2: Growth (3-12 months, 1K-10K users)

**Goals**:
- Handle 500+ RPS
- Multi-vendor orders
- Advanced search/filtering
- Seller analytics
- Custom requests (beta)

**Infrastructure Changes**:
```
Cost/Month: ~$250-400
├─ Cloud Run: 3 instances, 1GB RAM (~$30)
├─ Cloud SQL: 
│  ├─ Primary: db-custom-4-16384 (~$80)
│  └─ Read Replica: ~$40
├─ Redis (Memorystore): 5GB HA (~$60)
├─ Firebase Storage: 100GB (~$10)
├─ Cloud CDN: ~$30
├─ Cloud Tasks (async jobs): ~$20
├─ Pub/Sub (event streaming): ~$10
└─ Monitoring/Logs: ~$30
```

**Database Changes**:
- Add read replicas (reporting queries)
- Connect pool optimization
- Advanced indexing (analytics queries)
- Sharding strategy prepared (not implemented yet)

**Cache Updates**:
- Redis:
  - Session store (5 min TTL)
  - Product view cache (5 min TTL)
  - Order status cache (30 min TTL)
  - Rate limit counters
- Firestore (minimal - auth tokens)

**New Features**:
- ✅ Multi-vendor checkout
- ✅ Advanced search (Elasticsearch prep)
- ✅ Seller analytics dashboard
- ✅ Custom requests (sealed bids)
- ✅ Push notifications (FCM)
- ✅ Wishlist / Follow sellers

---

### Phase 3: Scale (12+ months, 10K-100K+ users)

**Goals**:
- Handle 5000+ RPS
- Global expansion (multi-region)
- AI-powered recommendations
- Advanced analytics

**Infrastructure Changes**:
```
Cost/Month: ~$800-1500
├─ Cloud Run: 20+ instances, 2GB RAM (~$150)
├─ Cloud SQL:
│  ├─ Primary: db-custom-8-32384 (~$200)
│  ├─ Multiple Read Replicas: ~$150
│  └─ Cloud SQL Proxy (HA): ~$20
├─ Redis (Memorystore): 20GB HA + Sharding (~$200)
├─ Elasticsearch: 3-node cluster (~$150)
├─ Firebase Storage: 1TB+ (~$20)
├─ Cloud CDN: ~$100
├─ Pub/Sub: ~$50
├─ Cloud Tasks: ~$50
├─ BigQuery (analytics): ~$50
├─ Monitoring/Profiling: ~$50
└─ Multi-region replication: ~$100
```

**Database Changes**:
- Database sharding by geography (US, EU, Asia)
- Read replicas per region
- Elasticsearch for full-text search
- BigQuery for OLAP analytics

**Cache Updates**:
- Distributed Redis clusters
- Cache invalidation strategy
- Memcached for read-heavy operations

**New Features**:
- ✅ ML recommendations
- ✅ Global marketplace
- ✅ Supply chain tracking
- ✅ B2B bulk operations
- ✅ API for third-party sellers
- ✅ Marketplace analytics

---

## 💰 Cost Estimation (MVP Phase)

### Monthly Operating Costs

| Component | Resource | Unit Cost | Usage | Monthly | Annual |
|-----------|----------|-----------|-------|---------|--------|
| **Compute** |
| Cloud Run | 512MB, 1vCPU | $0.0000025/sec | 400k calls/mo | $8 | $96 |
| **Database** |
| Cloud SQL | db-custom-2-8192 | $0.184/hr | 730 hrs | $40 | $480 |
| Cloud SQL Backup | Snapshots | Free | Daily | $0 | $0 |
| **Cache** |
| Redis Memory | 1GB/mo | $0.10/GB | 1GB | $12 | $144 |
| **Storage** |
| Firebase Storage | per GB | $0.18/GB | 10GB | $5 | $60 |
| Cloud CDN | per GB egress | $0.12/GB | 100GB/mo | $12 | $144 |
| **Services** |
| Stripe (payment) | Per charge | 2.9% + $0.30 | $10K volume | $9 | $108 |
| SendGrid (emails) | Per email | Free tier 100/day | 3K/mo | $10 | $120 |
| Firebase Auth | Per user | Free | 500 users | $0 | $0 |
| Cloud Logging | Per GB | $0.50/GB | 5GB/mo | $2.50 | $30 |
| Cloud Monitoring | Dashboard | Free | - | $0 | $0 |
| **Misc** |
| Secret Manager | API calls | Free | - | $0 | $0 |
| Cloud Build | Build minutes | $0.003/min | 10 min/day | $5 | $60 |
| Domain / SSL | Per domain | Auto-renewal | - | $0 | $0 |
| **Contingency (10%)** |
| Buffer | - | - | - | $10 | $120 |
| **TOTAL** | | | | **$113.50** | **$1,362** |

### Cost Optimization Tips

1. **Early Development**: Use `-dev` Firebase project (lower quotas but cheaper)
2. **Cloud SQL**: Start `db-custom-2-4096` (2vCPU, 4GB = $25/mo), upgrade as needed
3. **Redis**: Start 256MB ($5/mo), scale after product launch
4. **Cloud Run**: Pay-as-you-go; usage-driven billing (no VMs sitting idle)
5. **Firebase**: Free tier covers auth + storage for MVP
6. **Stripe**: No setup fees; only pay 2.9% + $0.30 per transaction
7. **Commitment Discounts**: GCP 1-year commitment = 25% discount (lock after product-market fit)

---

## 🔍 Risk Analysis & Mitigation

### Operational Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|-----------|
| **Database Corruption** | Loss of customer data, orders | Low | Daily automated backups, PITR to 7 days, read replicas |
| **Payment Processing Failure** | Lost revenue, refund disputes | Medium | Stripe's 99.999% uptime, webhook retries (72 hours), manual payout fallback |
| **Service Outage** | Platform unavailable | Low | Multi-region Cloud Run, auto-scaling, health checks every 5s |
| **Cache Stampede** | DB overload on cache miss | Medium | Cache invalidation strategy, DB connection pooling, circuit breaker |
| **Seller Onboarding Bottleneck** | Slow verification | Medium | Parallel doc verification (CHECKER role), templated approval process |

### Security Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|-----------|
| **Account Takeover** | Fraudulent orders, payouts | Medium | 2FA (Firebase), IP reputation checks, device fingerprinting |
| **SQL Injection** | Data breach, data loss | Low | Prepared statements (Go), input validation, SQL lint in CI |
| **Payment Card Fraud** | Chargebacks, compliance issues | Medium | Stripe's fraud detection, CVV validation, 3D Secure (SCA) |
| **Inventory Race Condition** | Overselling | High | Database-level locks (SERIALIZABLE isolation), transaction tests |
| **Seller Payout Fraud** | Stolen funds, chargebacks | Low | Stripe verification, KYC document validation, manual review |
| **Seller Data Isolation Breach** | Competitor seeing order data | Low | Row-level security (PostgreSQL policies), seller_id checks in every query |

### Financial Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|-----------|
| **Buyer Refund Rate High** | Reduced platform revenue | High | Pre-order confirmation, product quality review, seller ratings |
| **Seller Payouts > Revenue** | Negative unit economics | Medium | Adjust commission % (start 13%, can increase), onboarding fee ($5) |
| **Stripe Volume Limits** | Processing blocked at scale | Low | Pre-approval for high volume, dedicated Stripe account manager |
| **Payment Processing Lag** | Seller cash flow delay | Low | Payout schedule (2x weekly), advance on demand (Phase 2) |

### Business Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|-----------|
| **Low Seller Adoption** | Limited product catalog | High | Personal outreach, seller incentives, featured store programs |
| **High Buyer Churn** | Declining GMV | High | Personalized recommendations, loyalty rewards, email campaigns |
| **Counterfeit Products** | Brand reputation damage | Medium | Manual product verification (CHECKER role), seller background checks |
| **Regulatory (taxation)** | Tax compliance issues | Medium | Tax API integration (AvalaTax Phase 2), seller W-9 collection |

---

## 📋 Development Roadmap (3 Months to MVP)

### Month 1: Core Backend + Admin Portal (Weeks 1-4)

**Week 1-2: Database & Authentication**
- [ ] PostgreSQL schema migration (go-migrate)
- [ ] Firebase Auth integration (ID token validation)
- [ ] JWT middleware (token refresh, expiry)
- [ ] RBAC middleware (role validation)
- [ ] Audit logging system
- [ ] Test: Login flow, token expiry, role checks

**Week 3: User & Seller Management**
- [ ] User registration (email, Firebase)
- [ ] Seller onboarding endpoints (8 milestones)
- [ ] KYC document upload (Firebase Storage)
- [ ] Stripe Connect account creation
- [ ] Admin user invitations
- [ ] Test: E2E seller onboarding flow

**Week 4: Categories & Products**
- [ ] Category CRUD (finalize 118 seed categories)
- [ ] Product create/edit/delete
- [ ] Product image upload (Firebase Storage)
- [ ] Featured products management
- [ ] Test: Category hierarchy, product filtering

**Deliverables**:
- Backend running on Cloud Run
- Admin login page (React) connecting to backend
- Database with 15+ tables populated
- 30+ API endpoints tested

---

### Month 2: Checkout & Payment (Weeks 5-8)

**Week 5: Orders & Inventory**
- [ ] Shopping cart endpoints
- [ ] Order creation (ACID transaction)
- [ ] Inventory locking (concurrent checkout safety)
- [ ] Escrow account creation
- [ ] Test: Multi-vendor cart, inventory lock simulation

**Week 6: Stripe Integration**
- [ ] Stripe payment intent creation
- [ ] Webhook endpoint setup (/webhooks/stripe)
- [ ] Payment status tracking
- [ ] Refund logic (escrow release)
- [ ] Test: E2E payment flow, webhook failures

**Week 7: Seller Payout**
- [ ] Stripe Connect transfer API
- [ ] Payout schedule (daily job)
- [ ] Payout status tracking
- [ ] Email notifications (SendGrid)
- [ ] Test: Payout calculation, payment splits

**Week 8: Order Fulfillment**
- [ ] Order status machine (PENDING → DELIVERED)
- [ ] Shipment tracking update
- [ ] Buyer-seller communication skeleton
- [ ] Test: Order lifecycle, state transitions

**Deliverables**:
- Full payment flow working end-to-end
- Seller dashboard (Flutter or React) showing payouts
- Buyer portal (React) with checkout
- Production secrets in Cloud Secret Manager

---

### Month 3: Marketplace Features & Launch Prep (Weeks 9-12)

**Week 9: Reviews & Ratings**
- [ ] Post-delivery review creation
- [ ] Review publishing (moderation flag)
- [ ] Seller rating calculation
- [ ] Review API endpoints
- [ ] Test: Review flows, rating aggregation

**Week 10: Custom Requests**
- [ ] Create custom request endpoint
- [ ] Sealed bid creation
- [ ] Bid opening (deadline trigger)
- [ ] Bid acceptance & order creation
- [ ] Test: Custom request lifecycle

**Week 11: Search & Filtering**
- [ ] Product search (PostgreSQL full-text)
- [ ] Filter by category, price, rating
- [ ] Seller follows / wishlist
- [ ] Test: Search relevance, filter performance

**Week 12: Launch Preparation**
- [ ] Performance testing (load test 500 RPS)
- [ ] Security audit (penetration test)
- [ ] Disaster recovery drill (backup restore)
- [ ] Documentation (API docs, runbook)
- [ ] Seller/buyer onboarding materials
- [ ] Test: Smoke tests on production (staging env)

**Deliverables**:
- Production-ready backend (Go)
- All 3 frontends connected (Buyer React, Seller Flutter, Admin React)
- Comprehensive API documentation
- Runbook for ops team
- Security audit report

---

### Parallel: Frontend Development (Months 1-3)

| App | Timeline | Status |
|-----|----------|--------|
| **Admin Portal** | Months 1-2 | Route templates exist, connect to backend |
| **Buyer Portal** | Months 1-3 | React rebuild (from Flutter or new React app) |
| **Seller App** | Months 1-3 | Flutter continue development, multi-platform |
| **Shared Design** | Month 1 | Finalize Nepali/luxury brand theme |

---

## 🎨 Brand & Design Language

### Color Palette

```
Primary:
  Deep Crimson:     #8B0000 (Nepal flag, authority)
  Himalayan Blue:   #003D7A (trust, global)
  Saffron Gold:     #F5A623 (prosperity, accents)

Secondary:
  Warm Parchment:   #F4E8D0 (crafted aesthetic)
  Stone Gray:       #4A4A4A (text, readability)
  Mint Accent:      #26A69A (success, CTAs)

Backgrounds:
  Pure White:       #FFFFFF (clarity)
  Warm Off-white:   #FAFAF5 (less harsh)
  Subtle Mandala:   SVG pattern overlay (0.03 opacity)
```

### Typography

- **Headlines**: Playfair Display (serif, luxury)
- **Body**: Inter (sans-serif, modern)
- **Accent**: Rozha One (Nepali-inspired)

### Visual Elements

- Subtle mandala motifs in headers
- Handcraft photography (close-ups of artisan work)
- Minimal iconography (clean, modern)
- Generous whitespace (premium feel)

---

## 🎯 Summary: Action Items

**Immediate (This Week)**:
1. [ ] Finalize backend dependencies (go.mod cleanup)
2. [ ] Setup PostgreSQL (Cloud SQL) with schema migration
3. [ ] Verify Firebase Auth integration
4. [ ] Email SendGrid API key

**This Month**:
1. [ ] Complete backend core modules (Auth, Users, Sellers)
2. [ ] Deploy backend to Cloud Run (staging)
3. [ ] Setup Cloud Build CI/CD pipeline
4. [ ] Begin React admin portal conversion

**Q2 Priorities**:
1. [ ] Complete checkout & payment flow
2. [ ] Launch Seller App (Flutter)
3. [ ] Launch Buyer App (React)
4. [ ] Conduct security audit

---

**Document Version**: 1.0  
**Last Updated**: February 16, 2026  
**Status**: ✅ APPROVED FOR IMPLEMENTATION  
**Owner**: Product & Engineering Team  

---

**Next Step**: Review this document with team, then move to detailed implementation checklist.
