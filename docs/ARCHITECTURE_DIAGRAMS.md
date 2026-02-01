# Nepali Bazzar - Architecture Diagrams & Flows

## System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                      EXTERNAL CLIENTS                           │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐       │
│  │  Web App    │  │ Mobile Web   │  │ Admin Dashboard  │       │
│  │  (Flutter)  │  │  (Flutter)   │  │   (Flutter Web)  │       │
│  └────────┬────┘  └──────┬───────┘  └────────┬─────────┘       │
└───────────┼───────────────┼──────────────────┼─────────────────┘
            │               │                  │
            │    HTTPS/TLS  │                  │
            └───────────────┼──────────────────┘
                            │
            ┌───────────────▼────────────────┐
            │   Google Cloud Load Balancer   │
            │  (Global, SSL Termination,     │
            │   Cloud Armor DDoS Protection) │
            └───────────────┬────────────────┘
                            │
          ┌─────────────────┼──────────────────┐
          │                 │                  │
    ┌─────▼────┐      ┌────▼────────┐   ┌────▼──────────┐
    │ Region A │      │  Region B   │   │ Cloud Storage │
    │          │      │             │   │ + Cloud CDN   │
    │ Cloud Run│      │  Cloud Run  │   │               │
    │ (Standby)│      │ (Primary)   │   │ Flutter Web   │
    │          │      │             │   │ Assets        │
    └──────────┘      └────┬────────┘   └───────────────┘
                           │
                ┌──────────┴──────────┐
                │                     │
        ┌───────▼──────────┐  ┌──────▼───────────┐
        │  Cloud SQL       │  │ Memorystore      │
        │  PostgreSQL 15   │  │ Redis 7.2        │
        │                  │  │                  │
        │ - Primary Zone   │  │ - 2GB cache      │
        │ - Replica Zone   │  │ - Sessions       │
        │ - Backups 7-day  │  │ - Product cache  │
        │                  │  │ - Rate limiting  │
        └──────────────────┘  └──────────────────┘
        
        ┌──────────────────────────────────────┐
        │   Cloud Storage Buckets              │
        │ - Products (NEARLINE, auto-archive)  │
        │ - Documents (versioned)              │
        │ - Admin Reports (private)            │
        └──────────────────────────────────────┘
```

---

## Request Flow: Consumer Browsing Products

```
┌─────────────────┐
│ Consumer Opens  │
│ App in Browser  │
└────────┬────────┘
         │
         ▼
┌──────────────────────────┐
│ Flutter Web loads         │
│ - Gets cached product list │
│ - Renders category filters │
└────────┬─────────────────┘
         │
         ▼
┌──────────────────────────┐     ┌──────────────────┐
│ GET /products?           │────▶│  Cloud Run API   │
│ - category=uuid          │     │  (Load Balancer) │
│ - search=shawl           │     └────────┬─────────┘
│ - sort=newest            │              │
│ - limit=20               │         ┌────▼────────┐
└──────────────────────────┘         │ Middleware  │
                                     │ - Auth      │
                    ┌────────────────┤ - Logging   │
                    │                │ - RateLimit │
                    │                └────┬───────┘
                    │                     │
                    │         ┌───────────▼──────┐
                    │         │  ProductHandler  │
                    │         │  - Query service │
                    │         └───────────┬──────┘
                    │                     │
                    │    ┌────────────────▼────┐
                    │    │ ProductService      │
                    │    │ - Cache check       │
                    │    │ - Query repository  │
                    │    └────────────┬────────┘
                    │                 │
                    │    ┌────────────▼──────────┐
                    │    │ ProductRepository     │
                    │    │ - Query database      │
                    │    └────────────┬──────────┘
                    │                 │
                    └─────────────────▼──────────┐
                                                 │
                    ┌─────────────────────────────┘
                    │
         ┌──────────▼──────────┐
         │  Cloud SQL          │
         │  SELECT * FROM      │
         │  products WHERE...  │
         │  LIMIT 20           │
         └──────────┬──────────┘
                    │
         ┌──────────▼────────────────────┐
         │ [200] Product List JSON       │
         │ - 20 products                 │
         │ - Seller names & ratings      │
         │ - Thumbnails                  │
         │ - Prices                      │
         │ - Tags                        │
         │ - Total count: 1250           │
         └──────────┬───────────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │ Flutter renders grid │
         │ - Lazy load images   │
         │ - Cache in Memorystore
         └──────────────────────┘
```

---

## Request Flow: Seller Submitting Sealed Bid

```
┌──────────────────────────┐
│ Seller views custom      │
│ request details          │
│ (only if milestone ≥ 3)  │
└────────┬─────────────────┘
         │
         ▼
┌──────────────────────────┐
│ Seller fills bid form    │
│ - Amount (e.g., 18000)   │
│ - Proposal               │
│ - Timeline               │
│ - Materials              │
└────────┬─────────────────┘
         │
         ▼
┌──────────────────────────────┐
│ POST /custom-requests/       │
│       {id}/submit-bid        │
│ + JWT token                  │
│ + bid payload                │
└────────┬─────────────────────┘
         │
         ▼
┌──────────────────────────┐
│ Cloud Run (Load Balancer)│
└────────┬─────────────────┘
         │
    ┌────▼────────────────┐
    │ AuthMiddleware      │
    │ - Validate JWT      │
    │ - Extract seller_id │
    └────┬───────────────┘
         │
    ┌────▼────────────────────┐
    │ RBACMiddleware          │
    │ - Check role = SELLER   │
    │ - Check milestone ≥ 4   │
    └────┬──────────────────┘
         │
    ┌────▼──────────────────┐
    │ BidHandler            │
    │ - Validate payload    │
    │ - Check bid_expiry    │
    │ - Call bid service    │
    └────┬─────────────────┘
         │
    ┌────▼──────────────────┐
    │ BidService           │
    │ - Create bid object  │
    │ - Save to repo       │
    │ - is_sealed=true     │
    │ - seller_id included │
    └────┬─────────────────┘
         │
    ┌────▼─────────────────────┐
    │ BidRepository            │
    │ - Insert into bids table │
    │ - Enforce unique         │
    │   (custom_request_id,    │
    │    seller_id)            │
    └────┬────────────────────┘
         │
    ┌────▼──────────────┐
    │ Cloud SQL         │
    │ BEGIN TRANSACTION │
    │ INSERT bids...    │
    │ UPDATE custom_req │
    │   (bid_count++)   │
    │ COMMIT            │
    └────┬──────────────┘
         │
    ┌────▼────────────────────────────┐
    │ [201] Bid Created                │
    │ {                                │
    │   "bid_id": "uuid",              │
    │   "status": "SUBMITTED",         │
    │   "is_sealed": true,             │
    │   "created_at": "2026-01-17..." │
    │ }                                │
    └────┬───────────────────────────┘
         │
         ▼
    ┌──────────────────────────────┐
    │ Flutter shows success        │
    │ "Bid submitted successfully" │
    │                              │
    │ Seller CANNOT:               │
    │ - Edit bid                   │
    │ - See other bids             │
    │ - Know if winning            │
    └──────────────────────────────┘
```

---

## Request Flow: Buyer Accepts Bid → Order Created → Escrow Held

```
┌────────────────────────────┐
│ Buyer reviews bids on      │
│ custom request             │
│ (Only buyer can see all)   │
└────────┬───────────────────┘
         │
         ▼
┌────────────────────────────┐
│ GET /custom-requests/      │
│     {id}/bids              │
│ + JWT (buyer_id only)      │
└────────┬───────────────────┘
         │
         ▼
┌────────────────────────┐
│ [200] All Bids Listed  │
│ - Seller 1: 18000 NPL  │
│ - Seller 2: 16000 NPL  │
│ - Seller 3: 20000 NPL  │
└────────┬───────────────┘
         │
         ▼
┌────────────────────────────┐
│ Buyer clicks "Accept"      │
│ on Seller 2's bid          │
└────────┬───────────────────┘
         │
         ▼
┌────────────────────────────────┐
│ POST /custom-requests/{id}/    │
│     accept-bid/{bid_id}        │
│ + JWT (buyer_id)               │
│ + accept_message               │
└────────┬───────────────────────┘
         │
         ▼
┌────────────────────────────┐
│ CustomRequestHandler       │
│ - Validate buyer owns req  │
│ - Check bid_id in request  │
│ - Call order service       │
└────────┬───────────────────┘
         │
    ┌────▼──────────────────┐
    │ OrderService:         │
    │ - Create order object │
    │ - Create escrow       │
    │ - Transaction!        │
    └────┬─────────────────┘
         │
    ┌────▼──────────────────────────┐
    │ BEGIN TRANSACTION              │
    │                                │
    │ 1. INSERT orders               │
    │    - order_number: auto-gen    │
    │    - status: PENDING_PAYMENT   │
    │    - total: 16000 + fee        │
    │    - source_type: CUSTOM_REQ   │
    │    - source_bid_id: {bid_id}   │
    │                                │
    │ 2. INSERT escrow_accounts      │
    │    - order_id: {new_order_id}  │
    │    - status: HELD              │
    │    - amount: 16000 + fee       │
    │                                │
    │ 3. UPDATE custom_requests      │
    │    - status: AWARDED           │
    │    - winner_bid_id: {bid_id}   │
    │                                │
    │ 4. UPDATE bids                 │
    │    - status: ACCEPTED          │
    │                                │
    │ 5. INSERT admin_actions        │
    │    - action: BID_ACCEPTED      │
    │    - before/after state        │
    │                                │
    │ COMMIT                         │
    └────┬───────────────────────────┘
         │
    ┌────▼─────────────────────────────┐
    │ [201] Order Created               │
    │ {                                 │
    │   "order_id": "uuid",             │
    │   "order_number": "NB-2026-123",  │
    │   "status": "PENDING_PAYMENT",    │
    │   "total_npl": 16800,             │
    │   "escrow_id": "uuid",            │
    │   "next_step": "Complete payment" │
    │ }                                 │
    └────┬────────────────────────────┘
         │
         ▼
    ┌──────────────────────────────┐
    │ Buyer redirected to payment  │
    │ gateway (Stripe)             │
    │                              │
    │ Payment confirmation:        │
    │ - Funds debited from buyer   │
    │ - Status → PAYMENT_CONFIRMED │
    │ - Escrow → HELD              │
    │ - Seller can start work      │
    │ - Money safe in escrow       │
    └──────────────────────────────┘
```

---

## Request Flow: Admin Approves Seller Document

```
┌─────────────────────────────────┐
│ Seller uploads identity doc     │
│ (Milestone 3)                   │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ POST /sellers/documents/upload   │
│ - document_type: IDENTITY_PROOF │
│ - file: (PDF)                   │
│ + JWT (seller_id)               │
└────────┬────────────────────────┘
         │
         ▼
┌────────────────────────────┐
│ SellerHandler              │
│ - Validate seller role     │
│ - Upload to Cloud Storage  │
│ - Save metadata in DB      │
└────────┬───────────────────┘
         │
    ┌────▼────────────────────────┐
    │ Cloud Storage                │
    │ Bucket: gs://...documents/   │
    │ File: {seller_id}/doc.pdf    │
    └────┬───────────────────────┘
         │
    ┌────▼──────────────────────────┐
    │ Database                       │
    │ INSERT seller_onboarding_docs  │
    │ - status: SUBMITTED            │
    │ - verified_at: NULL            │
    │ - storage_url: gcs://...       │
    └────┬──────────────────────────┘
         │
         ▼
    ┌──────────────────────────────────┐
    │ [201] Document Submitted          │
    │ Storage URL returned              │
    │ Seller sees "Awaiting Review"     │
    └──────────────────────────────────┘

    ════════════════════════════════════
    ADMIN SIDE: Days later...
    ════════════════════════════════════
         │
         ▼
    ┌──────────────────────────────┐
    │ Admin views seller list      │
    │ GET /admin/sellers           │
    │ + JWT (admin_id)             │
    │ Sees seller with status=     │
    │ IN_PROGRESS, milestone=3     │
    │                              │
    │ Clicks to view onboarding    │
    └────────┬─────────────────────┘
             │
             ▼
    ┌──────────────────────────────┐
    │ GET /admin/sellers/{id}/     │
    │     onboarding               │
    │ Shows all docs, reviews      │
    │ - Identity: SUBMITTED        │
    │ - Business: SUBMITTED        │
    │ Admin downloads & verifies   │
    └────────┬─────────────────────┘
             │
             ▼
    ┌──────────────────────────────┐
    │ Admin clicks "Approve"       │
    │ on identity document         │
    │                              │
    │ POST /admin/sellers/{id}/    │
    │     documents/{doc_id}/      │
    │     approve                  │
    │ + notes: "Valid ID"          │
    │ + JWT (admin_id)             │
    └────────┬─────────────────────┘
             │
             ▼
    ┌──────────────────────────┐
    │ AdminHandler             │
    │ - Verify admin role      │
    │ - Call admin service     │
    └────────┬─────────────────┘
             │
    ┌────────▼──────────────────────────┐
    │ BEGIN TRANSACTION                  │
    │                                    │
    │ 1. UPDATE seller_onboarding_docs   │
    │    - status: APPROVED              │
    │    - verified_by_admin_id: {id}    │
    │    - verified_at: NOW()            │
    │                                    │
    │ 2. INSERT admin_actions            │
    │    - action_type: DOCUMENT_APPROVE │
    │    - admin_user_id: {id}           │
    │    - seller_id: {seller_id}        │
    │    - document_id: {doc_id}         │
    │    - reason: "Valid ID"            │
    │    - before_state: {SUBMITTED}     │
    │    - after_state: {APPROVED}       │
    │    - created_at: NOW()             │
    │                                    │
    │ COMMIT                             │
    └────────┬──────────────────────────┘
             │
             ▼
    ┌──────────────────────────────┐
    │ [200] Document Approved       │
    │ - Admin sees "Approved"       │
    │ - Seller sees "Verified"      │
    │ - Seller can't edit doc       │
    │ - Other docs still pending    │
    │ - Audit trail immutable       │
    └──────────────────────────────┘
```

---

## Data Flow: Sealed Bid Isolation

```
CUSTOM REQUEST OPEN
├── Seller A submits bid (18000 NPL)
├── Seller B submits bid (16000 NPL)
└── Seller C submits bid (20000 NPL)

DATABASE: bids table
┌─────────────────────────────────────────┐
│ id     │ seller_id │ amount │ is_sealed │
├────────┼───────────┼────────┼───────────┤
│ bid-1  │ seller-a  │ 18000  │ true      │
│ bid-2  │ seller-b  │ 16000  │ true      │
│ bid-3  │ seller-c  │ 20000  │ true      │
└─────────────────────────────────────────┘

VISIBILITY RULES:
─────────────────────────────────────────
Seller A tries:
  GET /custom-requests/{id}/bids
  → 403 FORBIDDEN (only buyer can see all)
  
  GET /custom-requests/{id}/my-bid
  → [200] Returns ONLY seller-a's bid:
     { bid_id, amount: 18000, status, ... }
     (Other bids NOT visible)

Seller B tries:
  GET /custom-requests/{id}/bids
  → 403 FORBIDDEN
  
  GET /custom-requests/{id}/my-bid
  → [200] Returns ONLY seller-b's bid:
     { bid_id, amount: 16000, status, ... }
     (seller-a & seller-c's bids hidden)

Seller C tries:
  GET /custom-requests/{id}/bids
  → 403 FORBIDDEN
  
  GET /custom-requests/{id}/my-bid
  → [200] Returns ONLY seller-c's bid:
     { bid_id, amount: 20000, status, ... }
     (seller-a & seller-b's bids hidden)

BUYER tries:
  GET /custom-requests/{id}/bids
  → [200] Returns ALL bids:
     [
       { seller: "A", amount: 18000 },
       { seller: "B", amount: 16000 },
       { seller: "C", amount: 20000 }
     ]
     (Full transparency for decision-making)

ADMIN tries:
  GET /admin/custom-requests/{id}/bids
  → [200] Returns ALL bids (audit/oversight)
     (Full transparency for dispute resolution)
─────────────────────────────────────────
ISOLATION ACHIEVED:
✓ Sellers cannot see competing prices
✓ Sellers cannot coordinate/collusion
✓ Fair market for artisan work
✓ Admin oversight preserved
```

---

## Seller Onboarding Milestone Flow

```
USER REGISTRATION
│
├─ email: user@example.com
├─ password: (hashed)
├─ role: SELLER
│
▼
MILESTONE 1: ACCOUNT CREATION ✓
├─ Status: COMPLETED (auto on signup)
├─ Timestamp: 2026-01-01 10:00:00
├─ Unlocks: Profile setup form
│
▼
MILESTONE 2: PROFILE SETUP
├─ Seller fills form:
│  ├─ business_name: "Traditional Crafts Nepal"
│  ├─ region: "Kathmandu"
│  └─ business_type: "INDIVIDUAL"
├─ Seller clicks "Save"
├─ Status: COMPLETED
├─ Timestamp: 2026-01-02 15:30:00
├─ Unlocks: Document upload, product upload
│
▼
MILESTONE 3: DOCUMENT UPLOAD
├─ Identity proof (Citizenship ID):
│  ├─ Upload: 2026-01-03
│  ├─ Admin review: 2026-01-04
│  ├─ Status: APPROVED
├─ Business registration:
│  ├─ Upload: 2026-01-03
│  ├─ Admin review: 2026-01-04
│  ├─ Status: APPROVED
├─ Overall milestone status: COMPLETED
├─ Timestamp: 2026-01-04 11:00:00 (all docs approved)
├─ Unlocks: View custom requests, submit bids (conditional)
│
▼
MILESTONE 4: PRODUCT PROOF
├─ Seller uploads first product with photos
├─ Admin reviews product authenticity
├─ Status: COMPLETED
├─ Timestamp: 2026-01-07 09:00:00
├─ Unlocks: Eligible for custom request bids
│
▼
MILESTONE 5: PROVISIONAL APPROVAL ⭐
├─ Admin reviews all above milestones
├─ Admin clicks "Provisionally Approve"
├─ Benefits unlocked:
│  ├─ Can submit sealed bids
│  ├─ Visible in marketplace
│  ├─ 90-day provisional period begins
│  ├─ Can receive orders
├─ Status: PROVISIONALLY_APPROVED
├─ Timestamp: 2026-01-08 14:00:00
│
▼
MILESTONE 6: PAYOUT SETUP
├─ Seller enters bank account:
│  ├─ account_holder_name
│  ├─ account_number
│  └─ bank_name
├─ Admin verifies via document or micro-deposit
├─ Status: COMPLETED
├─ Timestamp: 2026-01-10 10:00:00
├─ Unlocks: Can receive payouts
│
▼
MILESTONE 7: FIELD VERIFICATION (Optional)
├─ Admin schedules visit to workshop
├─ Admin visits, verifies artisan credentials
├─ Admin uploads field report with photos
├─ Status: COMPLETED (if approved)
├─ Timestamp: 2026-01-15 16:00:00
├─ Unlocks: Verification badge, premium visibility
│
▼
MILESTONE 8: FULLY VERIFIED ✅
├─ All milestones complete
├─ Admin marks as "Fully Verified"
├─ Status: FULLY_VERIFIED
├─ Timestamp: 2026-01-15 17:00:00
├─ Benefits:
│  ├─ "Verified Artisan" badge
│  ├─ Featured in marketplace
│  ├─ Curated profile published
│  └─ Premium seller visibility
│
▼
LOCKED FEATURES (IF REJECTED):
├─ Any milestone failure → can request revision
├─ Rejection reason shown to seller
├─ Seller can:
│  ├─ Re-submit documents
│  ├─ Update profile info
│  ├─ Appeal to admin
├─ If 3 rejections → can escalate
│
DASHBOARD SHOWS:
- Milestone 5/8 (62.5% complete)
- Next step: "Complete payout setup"
- Time until provisional expires: 76 days
- Can still: upload products, submit bids, receive orders
```

---

## Admin Curated Seller Profile Model

```
CURATED SELLER PROFILE TABLE
│
├─ seller_id (foreign key)
├─ created_by_admin_id (who created)
├─ is_published (boolean)
│
EDITORIAL CONTENT (Admin-owned):
├─ hero_image_url (admin uploads)
├─ location_text (admin writes)
├─ origin_history
│  ├─ title: "Origin & History"
│  ├─ content: "Founded in 1985..."
│  └─ locked: true (seller cannot edit)
├─ craft_materials
│  ├─ title: "Craft & Materials"
│  ├─ content: "We use natural fibers..."
│  └─ locked: false (seller can request edits)
├─ philosophy
│  ├─ title: "Philosophy & Principles"
│  ├─ content: "Our mission is to preserve..."
│  └─ locked: false
├─ people_behind_work
│  ├─ title: "People Behind the Work"
│  ├─ content: "Meet our artisans: [photos]"
│  └─ locked: false
├─ gallery (curated by admin)
│  ├─ [{ photo_url, caption, verified: true }]
│  └─ locked: true
│
VERIFICATION:
├─ verification_status: "VERIFIED" or "UNVERIFIED"
├─ verification_badges:
│  ├─ "Artisan Verified"
│  ├─ "Field Verified"
│  └─ "Premium Partner"
│
PUBLISHING:
├─ is_published: true
├─ published_at: 2026-01-15 10:00:00
├─ updated_at: (last edit by admin)
│
SELLER INTERACTION:
├─ seller_submitted_content:
│  ├─ (seller fills form with their text)
│  └─ (admin reviews, approves, modifies, or rejects)
├─ request_profile_edits (seller form):
│  ├─ section: "philosophy"
│  ├─ requested_change: "We also teach apprentices..."
│  ├─ request_status: "PENDING" (admin will review)
│  └─ admin_response: null
│
RULES:
├─ Seller CANNOT directly edit published content
├─ Locked sections: seller_cannot_request_edits
├─ Unlocked sections: seller can fill form → admin reviews
├─ Admin always has final say (can lock any section)
└─ Profile is platform asset, not seller asset
```

---

## Database Transaction Example: Complete Order Flow

```
START TRANSACTION (ACID guaranteed)
│
├─ 1. CREATE ORDER
│  │  INSERT INTO orders (
│  │    order_number = "NB-2026-00123",
│  │    buyer_id = "buyer-123",
│  │    seller_id = "seller-456",
│  │    source_type = "CUSTOM_REQUEST",
│  │    source_bid_id = "bid-789",
│  │    title = "Custom Thangka Painting",
│  │    total_npl = 18800,  -- includes platform fee
│  │    status = "PENDING_PAYMENT",
│  │    created_at = NOW()
│  │  )
│  │  → Returns: order_id = "order-abc"
│  │
│  └─ Constraint checks:
│     ├─ buyer_id exists in users ✓
│     ├─ seller_id exists in sellers ✓
│     └─ source_bid_id exists in bids ✓
│
├─ 2. CREATE ESCROW
│  │  INSERT INTO escrow_accounts (
│  │    order_id = "order-abc",
│  │    buyer_id = "buyer-123",
│  │    seller_id = "seller-456",
│  │    amount_npl = 18800,
│  │    platform_fee_npl = 800,
│  │    seller_payout_amount_npl = 18000,
│  │    status = "HELD",
│  │    held_since = NOW()
│  │  )
│  │  → Returns: escrow_id = "escrow-xyz"
│  │
│  └─ Constraint check:
│     └─ order_id is UNIQUE (one escrow per order) ✓
│
├─ 3. UPDATE CUSTOM REQUEST
│  │  UPDATE custom_requests SET (
│  │    status = "AWARDED",
│  │    winner_bid_id = "bid-789"
│  │  )
│  │  WHERE id = "request-001"
│  │
│  └─ Verify:
│     ├─ bid-789 belongs to request-001 ✓
│     └─ status was "OPEN" or "IN_REVIEW" ✓
│
├─ 4. UPDATE BID STATUS
│  │  UPDATE bids SET (
│  │    status = "ACCEPTED"
│  │  )
│  │  WHERE id = "bid-789"
│  │
│  └─ Verify:
│     └─ status was "SUBMITTED" ✓
│
├─ 5. REJECT OTHER BIDS (Optional)
│  │  UPDATE bids SET (
│  │    status = "REJECTED",
│  │    rejection_reason = "Order accepted from another seller"
│  │  )
│  │  WHERE custom_request_id = "request-001"
│  │    AND id != "bid-789"
│  │    AND status = "SUBMITTED"
│  │
│  └─ (Notify rejected sellers)
│
├─ 6. LOG ADMIN ACTION
│  │  INSERT INTO admin_actions (
│  │    admin_user_id = "system",  -- or actual admin if manual
│  │    action_type = "BID_ACCEPTED",
│  │    bid_id = "bid-789",
│  │    order_id = "order-abc",
│  │    before_state = { "bid_status": "SUBMITTED", ... },
│  │    after_state = { "bid_status": "ACCEPTED", ... },
│  │    created_at = NOW()
│  │  )
│  │
│  └─ Constraint check:
│     └─ admin_user_id exists in users ✓
│
└─ COMMIT TRANSACTION
   │
   ├─ ALL changes atomic
   ├─ If any INSERT/UPDATE fails, entire transaction rolls back
   ├─ Funds isolated in escrow (cannot be touched by seller)
   ├─ Buyer and seller notified asynchronously
   └─ Audit trail immutable
   
   ✓ ESCROW STATUS: "HELD"
   ✓ Money safe, transaction complete
   ✓ Buyer proceeds to payment
   ✓ Admin can manually release after delivery
```

---

## Deployment Pipeline (CI/CD)

```
DEVELOPER
│
├─ Write code
├─ Test locally
└─ git push origin feat/feature-branch
   │
   ▼
GITHUB WEBHOOK
│
├─ Triggers Cloud Build
└─ Build starts immediately
   │
   ▼
CLOUD BUILD PIPELINE
│
├─ Step 1: Checkout code
│  └─ git clone from repo
│
├─ Step 2: Run tests
│  ├─ Go: go test ./...
│  ├─ Flutter: flutter test
│  └─ Coverage: 80%+ required
│
├─ Step 3: Build backend Docker image
│  ├─ FROM golang:1.21-alpine
│  ├── Build binary
│  └─ Push to gcr.io/$PROJECT_ID/nepali-bazzar-api:$SHORT_SHA
│
├─ Step 4: Build Flutter web
│  ├─ flutter build web --release
│  └─ Outputs to build/web/
│
├─ Step 5: Deploy backend to Cloud Run
│  ├─ gcloud run deploy nepali-bazzar-api
│  ├─ --image=gcr.io/$PROJECT_ID/nepali-bazzar-api:$SHORT_SHA
│  ├─ --region=us-central1
│  ├─ Set secrets from Secret Manager
│  └─ Blue-green deployment (0 downtime)
│
├─ Step 6: Deploy frontend to Cloud Storage
│  ├─ gsutil -m cp -r build/web/* gs://$PROJECT_ID-flutter-web/
│  └─ Invalidate CDN cache
│
├─ Step 7: Run integration tests
│  ├─ Test API endpoints
│  ├─ Test database migrations
│  └─ Test file uploads
│
└─ Step 8: Smoke tests
   ├─ GET /health → 200 OK
   ├─ POST /auth/login → Success
   ├─ List products → Success
   └─ Database connection → Success

SUCCESS ✓
│
├─ Cloud Run revision deployed
├─ Load balancer routes traffic
├─ Old revision kept for rollback
├─ Logs available in Cloud Logging
└─ Team notified in Slack
```

---

This completes the architectural documentation for Nepali Bazzar. All diagrams show realistic data flow, constraints, and business logic implementation.
