# Nepali Bazzar - MVP Implementation Checklist
**3-Month Timeline to Launch**

---

## 📅 Phase 1: Foundation (Weeks 1-4) | Month 1

### Week 1-2: Database & Infrastructure Setup

#### Database Initialization
- [ ] **Provision Cloud SQL** (PostgreSQL 14)
  - [ ] Machine type: `db-custom-2-8192` (2vCPU, 8GB RAM)
  - [ ] Backup automatic (daily, 7-day retention)
  - [ ] Create database `nepalibazzar_db`
  - [ ] Test connection from Cloud Run
  - [ ] Document: Cloud SQL connection string (store in Secret Manager)

- [ ] **Run PostgreSQL Migrations**
  - [ ] Create `backend/migrations/001_initial_schema.sql` (users, sellers, products, orders)
  - [ ] Create `backend/migrations/002_category_system.sql` (categories table with 118 seed data)
  - [ ] Create `backend/migrations/003_admin_management.sql` (admin roles, invitations, audit logs)
  - [ ] Create `backend/migrations/004_payment_system.sql` (escrow, payouts, coupons)
  - [ ] Run migration tool (go-migrate): `migrate up`
  - [ ] Verify all tables exist: `\d` in psql
  - [ ] Verify 118 seed categories loaded

#### Cloud Infrastructure
- [ ] **Setup Firebase Console**
  - [ ] Create/enable Firestore (minimal, auth tokens only)
  - [ ] Enable Firebase Authentication (Email, Google OAuth)
  - [ ] Download service account JSON → Cloud Secret Manager
  - [ ] Test: Call Firebase ID token from backend

- [ ] **Setup Cloud Storage**
  - [ ] Create Firebase Storage buckets:
    - [ ] `nepalibazzar-products` (product images)
    - [ ] `nepalibazzar-kyc` (seller KYC documents)
  - [ ] Enable Cloud CDN for CDN caching
  - [ ] Set CORS policy (allow frontend domains)
  - [ ] Create signed URL generation function

- [ ] **Setup Secrets**
  - [ ] Cloud Secret Manager:
    - [ ] `DATABASE_URL=postgres://...` (from Cloud SQL)
    - [ ] `REDIS_URL=redis://...` (from Memorystore)
    - [ ] `JWT_SECRET` (generate random 32-char)
    - [ ] `STRIPE_SECRET_KEY` (from Stripe dashboard)
    - [ ] `STRIPE_WEBHOOK_SECRET` (from webhook setup)
    - [ ] `FIREBASE_SERVICE_ACCOUNT_JSON` (base64 encoded)
    - [ ] `SENDGRID_API_KEY`

#### Backend Authentication
- [ ] **Implement JWT Middleware**
  - [ ] Extract Bearer token from `Authorization` header
  - [ ] Verify JWT signature against Firebase public key
  - [ ] Check token expiry
  - [ ] Extract user claims (uid, email, role)
  - [ ] Inject into request context
  - [ ] Return 401 on invalid/expired token
  - [ ] Test: Valid token, expired token, malformed token

- [ ] **Implement RBAC Middleware**
  - [ ] Define role enum: `CONSUMER, SELLER, ADMIN`
  - [ ] Implement role check middleware: `RequireRole(role string)`
  - [ ] Implement permission check: `RequirePermission(permission string)`
  - [ ] Implement resource ownership check: `IsResourceOwner(resourceId UUID, userId UUID)`
  - [ ] Test: User can't access admin endpoints, seller can't modify other seller's products

#### Backend Core
- [ ] **Setup Go Project Structure**
  - [ ] Ensure existing Clean Architecture folders exist:
    - [ ] `cmd/server/main.go` (entry point)
    - [ ] `internal/domain/entities.go` (domain models)
    - [ ] `internal/application/handlers.go` (business logic)
    - [ ] `internal/infrastructure/repository.go` (data access)
    - [ ] `internal/infrastructure/middleware.go` (auth, logging)
    - [ ] `internal/presentation/routes.go` (API endpoints)
  - [ ] Verify go.mod dependencies (keep minimal)
  - [ ] Create `.env.example` (template for env variables)

- [ ] **Health Check Endpoint**
  - [ ] `GET /health` → returns `{"status": "ok", "timestamp": "..."}`
  - [ ] Check: Database connection
  - [ ] Check: Redis connection
  - [ ] Check: Firebase Auth readiness
  - [ ] Used by Cloud Run for auto-restart

- [ ] **Logging & Monitoring**
  - [ ] Setup structured logging (JSON format)
  - [ ] Log to stdout (Cloud Logging auto-collects)
  - [ ] Include: timestamp, level, message, trace_id, user_id
  - [ ] Test: Logs appear in Cloud Logging console

### Week 2-3: User & Authentication System

#### User Registration & Login
- [ ] **Public Endpoints (No Auth Required)**
  - [ ] `POST /api/v1/auth/register` - Create new user (email + Firebase)
    - Input: `{email, password, name, role}`
    - Output: `{user_id, token, refresh_token}`
    - Create: users table entry
    - Create: Firebase Auth user
    - Test: Register as CONSUMER, SELLER, check DB

  - [ ] `POST /api/v1/auth/login` - Login (email/password)
    - Input: `{email, password}`
    - Output: `{token, refresh_token, user}`
    - Verify password via Firebase Auth
    - Return JWT token (24-hour expiry)
    - Test: Login, invalid password, non-existent user

  - [ ] `POST /api/v1/auth/login/google` - Google OAuth flow
    - Input: `{google_id_token}`
    - Output: `{token, refresh_token, user}`
    - Verify token with Firebase
    - Create/find user in DB
    - Test: Google login creates user

#### Admin System
- [ ] **Admin Setup (First Time)**
  - [ ] `POST /api/v1/auth/admin/setup-super-admin` (Single Use)
    - Input: `{email, password}`
    - Output: `{admin_user, token}`
    - Create super admin in admin_users table
    - Set role to SUPER_ADMIN
    - Only works if no super admin exists
    - Test: Setup super admin, prevent second setup

- [ ] **Admin Invitations Workflow**
  - [ ] `POST /api/v1/admin/admins/invite` (SUPER_ADMIN only)
    - Input: `{email, role_id}`
    - Output: `{invitation}`
    - Create admin_invitations record (PENDING)
    - Send email with accept link (7-day expiry)
    - Log in audit_logs
    - Test: Invite admin, receive email

  - [ ] `GET /api/v1/auth/admin/invitations/:token` (Public)
    - Output: `{invitation, expiry}`
    - Verify token not expired
    - Return invitation details (to pre-fill email)

  - [ ] `POST /api/v1/auth/admin/invitations/:token/accept` (Public)
    - Input: `{password, token}`
    - Output: `{admin_user, token}`
    - Create Firebase Auth user
    - Create admin_users entry
    - Mark invitation ACCEPTED
    - Test: Accept invitation, login as new admin

#### Session Management
- [ ] **Token Refresh**
  - [ ] `POST /api/v1/auth/refresh` - Refresh access token
    - Input: `{refresh_token}`
    - Output: `{token, refresh_token}`
    - Verify refresh token in Redis (TTL: 7 days)
    - Issue new access token
    - Test: Token refresh, expired refresh token

- [ ] **Logout**
  - [ ] `POST /api/v1/auth/logout` (Auth required)
    - Blacklist refresh token in Redis
    - Clear session if any
    - Test: Token no longer works after logout

---

### Week 3-4: User & Seller Management

#### User Management
- [ ] **Get User Profile**
  - [ ] `GET /api/v1/users/me` (Auth required)
    - Output: `{user, profile, links}`
    - Return current user details
    - Include role, status, created_at
    - Test: Login, get profile

- [ ] **Update User Profile**
  - [ ] `PUT /api/v1/users/me` (Auth required)
    - Input: `{name, phone, avatar_url}`
    - Output: `{user}`
    - Validate input (no email/role change here)
    - Update users table
    - Test: Update name, verify DB

- [ ] **Change Password**
  - [ ] `POST /api/v1/auth/change-password` (Auth required)
    - Input: `{old_password, new_password}`
    - Output: `{success}`
    - Verify old password via Firebase
    - Update Firebase Auth password
    - Test: Old password wrong, new password weak

#### Seller Profile & KYC
- [ ] **Create Seller Profile**
  - [ ] `POST /api/v1/sellers/profile` (Auth required, role=SELLER)
    - Input: `{business_name, registration_number, tax_id, location_country, location_state}`
    - Output: `{seller}`
    - Create sellers table entry (link to users.id)
    - Start milestone tracking (milestone_1_account_created_at = NOW)
    - Test: Create seller as SELLER user

- [ ] **Get Seller Profile**
  - [ ] `GET /api/v1/sellers/me` (Auth required, role=SELLER)
    - Output: `{seller, milestone_status}`
    - Return current seller's full profile
    - Show milestone completion status (8 steps)
    - Test: Get profile, verify milestones

- [ ] **Update Seller Profile**
  - [ ] `PUT /api/v1/sellers/me` (Auth required, role=SELLER)
    - Input: `{business_name, bank_info}`
    - Output: `{seller}`
    - Update sellers table
    - Log in audit_logs
    - Test: Update business name

#### KYC Document Upload
- [ ] **Upload KYC Document**
  - [ ] `POST /api/v1/sellers/kyc-documents` (Auth required, role=SELLER)
    - Input: multipart file (PDF, JPG, PNG)
    - Output: `{document_id, url}`
    - Validate file type & size (max 10MB)
    - Generate unique filename: `{{seller_id}}/{{timestamp}}_{{original_name}}`
    - Upload to Firebase Storage: `gs://nepalibazzar-kyc/{{path}}`
    - Store metadata in sellers.kyc_documents JSONB
    - Update milestone_3_documents_uploaded_at
    - Test: Upload PDF, verify in Storage console

- [ ] **List KYC Documents**
  - [ ] `GET /api/v1/sellers/kyc-documents` (Auth required, role=SELLER)
    - Output: `[{id, type, uploaded_at, verified_at}]`
    - Return seller's documents from kyc_documents JSONB

- [ ] **Delete KYC Document**
  - [ ] `DELETE /api/v1/sellers/kyc-documents/:id` (Auth required, role=SELLER)
    - Delete from Fire Storage
    - Remove from kyc_documents JSONB
    - Test: Delete document

#### Admin User Management
- [ ] **List Admins**
  - [ ] `GET /api/v1/admin/admins` (Auth required, role=SUPER_ADMIN)
    - Output: `[{id, email, role, status, last_login_at}]`
    - Paginate results (10 per page)
    - Test: List admins as super admin

- [ ] **Get Admin Details**
  - [ ] `GET /api/v1/admin/admins/:id` (Auth required, role=SUPER_ADMIN)
    - Output: `{admin_user, role, sessions, activity}`
    - Include activity log (last 10 actions)

- [ ] **Update Admin Role**
  - [ ] `PUT /api/v1/admin/admins/:id/role` (Auth required, role=SUPER_ADMIN)
    - Input: `{role_id}`
    - Output: `{admin_user}`
    - Verify role exists
    - Prevent self-demotion
    - Log in audit_logs
    - Test: Change admin role, verify permissions

- [ ] **Deactivate Admin**
  - [ ] `POST /api/v1/admin/admins/:id/deactivate` (Auth required, role=SUPER_ADMIN)
    - Mark admin_users.status = 'DEACTIVATED'
    - Invalidate all active sessions
    - Log in audit_logs
    - Test: Deactivated admin can't login

---

## 📅 Phase 2: Marketplace (Weeks 5-8) | Months 2

### Week 5: Categories & Products

#### Product Management
- [ ] **Create Product** (Seller-specific)
  - [ ] `POST /api/v1/sellers/products` (Auth required, role=SELLER)
    - Input: Product details (title, description, SKU, category, price, etc.)
    - Output: `{product_id}`
    - Validate category exists
    - Create products table entry
    - Store primary image URL (Firebase Storage reference)
    - Initial status: DRAFT
    - Test: Create product, verify in DB

- [ ] **Get Product** (Public)
  - [ ] `GET /api/v1/products/:id`
    - Output: `{product, seller, reviews, ratings}`
    - Include seller profile snippet
    - Include avg rating, review count
    - Increment view count (Redis cache)

- [ ] **List Products by Seller** (Public)
  - [ ] `GET /api/v1/sellers/:id/products`
    - Output: `[{product}, ...]`
    - Filter by status = ACTIVE
    - Paginate (10 per page)
    - Sort by created_at DESC

- [ ] **Update Product** (Seller-specific)
  - [ ] `PUT /api/v1/sellers/products/:id` (Auth required, role=SELLER)
    - Input: Updated product details
    - Output: `{product}`
    - Verify seller ownership
    - Update products table
    - Log in audit_logs
    - Test: Seller updates own product, can't update another's

- [ ] **Delete Product** (Seller-specific)
  - [ ] `DELETE /api/v1/sellers/products/:id` (Auth required, role=SELLER)
    - Soft delete (status = INACTIVE)
    - Keep historical data
    - Log in audit_logs

- [ ] **Upload Product Images**
  - [ ] `POST /api/v1/sellers/products/:id/upload-image` (Auth required, role=SELLER)
    - Input: multipart file
    - Output: `{image_url, image_id}`
    - Validate file (JPG, PNG, max 5MB)
    - Generate unique filename: `products/{{product_id}}/{{image_seq}}_{{timestamp}}.jpg`
    - Upload to Firebase Storage: `gs://nepalibazzar-products/{{path}}`
    - Update products table (image_primary or images_secondary)
    - Test: Upload image, verify CDN URL

#### Admin Product Management
- [ ] **List All Products** (Admin)
  - [ ] `GET /api/v1/admin/products` (Auth required, role=ADMIN)
    - Output: `[{product, seller, status}]`
    - Filter by seller, category, status
    - Paginate
    - Test: Get all products

- [ ] **Feature Product**
  - [ ] `POST /api/v1/admin/products/:id/feature` (Auth required, role=ADMIN)
    - Set is_featured = TRUE, featured_at = NOW
    - Log in audit_logs
    - Test: Feature product, appears in featured list

---

### Week 5-6: Orders & Inventory

#### Shopping Cart (Session-based)
- [ ] **Initialize Cart**
  - [ ] Session begins: Create Redis key `cart:{{user_id}}`
  - [ ] Structure: `{items: [{product_id, seller_id, quantity, customization_selections}], expires_at: ...}`
  - [ ] TTL: 30 minutes (replenish on each action)

- [ ] **Add to Cart**
  - [ ] `POST /api/v1/cart/items` (Auth required, role=CONSUMER)
    - Input: `{product_id, quantity, customization_selections}`
    - Output: `{cart}`
    - Validate product exists and ACTIVE
    - Check quantity_in_stock (no reservation yet)
    - Add to Redis
    - Test: Add item, cart updates

- [ ] **Update Cart Item**
  - [ ] `PUT /api/v1/cart/items/:id` (Auth required, role=CONSUMER)
    - Input: `{quantity}`
    - Output: `{cart}`
    - Update Redis quantity
    - Test: Increase/decrease quantity

- [ ] **Remove Cart Item**
  - [ ] `DELETE /api/v1/cart/items/:id` (Auth required, role=CONSUMER)
    - Remove from Redis
    - Test: Item removed from cart

- [ ] **Get Cart**
  - [ ] `GET /api/v1/cart` (Auth required, role=CONSUMER)
    - Output: `{items, totals: {subtotal, tax, shipping, platform_fee, total}}`
    - Calculate totals from Redis cart
    - Fetch fresh product prices (in case updated)
    - Test: Get cart, prices match

#### Order Creation (Critical: ACID Transaction)
- [ ] **Create Order - POST /api/v1/orders** (Auth required, role=CONSUMER)
  - **Input**: `{shipping_address_id, coupon_code}`
  - **Output**: `{order_id, total, payment_intent_id}`
  - **Transaction Block** (Database TRANSACTION with SERIALIZABLE isolation):
    ```
    BEGIN TRANSACTION
    
    1. Lock row in users (SELECT FOR UPDATE) for buyer
    2. Fetch current cart from Redis
    3. Validate cart not empty
    
    4. FOR EACH product in cart:
       - Lock row in products (SELECT FOR UPDATE)
       - Verify quantity_in_stock >= cart_quantity
       - Reserve: UPDATE quantity_in_stock -= quantity
       - Update reserverd_quantity += quantity
    
    5. Create order record:
       INSERT INTO orders (
         buyer_id, seller_ids, status, subtotal_usd, 
         total_usd, stripe_payment_intent_id, shipping_address_id
       )
       RETURNING id
    
    6. Create order_items (one per product):
       FOR EACH product:
       INSERT INTO order_items (
         order_id, product_id, seller_id, quantity, unit_price_usd, total_price_usd
       )
    
    7. Apply coupon (if valid):
       - Verify coupon not expired
       - Calculate discount
       - Update order.total_usd
       - Increment coupon.uses_count
    
    8. Calculate fees:
       - Subtotal: SUM(order_items.total_price_usd)
       - Shipping: fetch from shipping table
       - Tax: calculate_tax(state, subtotal)
       - Platform fee: subtotal * 0.13
       - Total: subtotal + shipping + tax + platform_fee
    
    9. Create Stripe Payment Intent:
       intent = Stripe.paymentIntents.create({
         amount: total_cents,
         currency: 'usd',
         customer: buyer_stripe_id,
         metadata: {order_id, buyer_id}
       })
    
    10. Update order.stripe_payment_intent_id = intent.id
    
    11. Clear Redis cart:
        DEL cart:{{user_id}}
    
    12. Log in audit_logs (ORDER_CREATED)
    
    COMMIT TRANSACTION
    ```
  - **Error Handling**:
    - If inventory locked (another user checking out): Retry 3 times
    - If Stripe fails: Rollback transaction, release inventory locks
  - **Response**: `{order_id, total_usd, stripe_payment_intent_id, client_secret}`
  - **Test**: Cart → Order creation, concurrent checkouts don't oversell

#### Order Status Tracking
- [ ] **Get Order**
  - [ ] `GET /api/v1/orders/:id` (Auth required, CONSUMER/SELLER/ADMIN)
    - Output: `{order, items, escrow_status, shipping_tracking}`
    - CONSUMER can only see own orders
    - SELLER can only see own order_items
    - ADMIN can see all
    - Test: Buyer gets full order, seller sees only their items

- [ ] **List User Orders**
  - [ ] `GET /api/v1/orders` (Auth required, role=CONSUMER)
    - Output: `[{order, items}]`
    - Filter by status (if requested)
    - Paginate, sort by created_at DESC
    - Test: Buyer sees own order history

- [ ] **List Seller Orders** (Items)
  - [ ] `GET /api/v1/sellers/orders` (Auth required, role=SELLER)
    - Output: `[{order_item, order, buyer}]`
    - Show items seller needs to fulfill
    - Paginate by created_at DESC
    - Test: Seller sees incoming orders

---

### Week 6-7: Stripe Payment Integration

#### Payment Setup
- [ ] **Stripe Account Onboarding**
  - [ ] Create Stripe Connect platform account
  - [ ] Enable Restricted API Key (for payment processing)
  - [ ] Enable Express Account for sellers (payouts)
  - [ ] Setup Webhook Endpoint: `https://api.nepalibazzar.com/webhooks/stripe`
  - [ ] Store Webhook Secret in Secret Manager

#### Payment Intent Handling
- [ ] **Stripe Webhook: payment_intent.succeeded**
  - [ ] `POST /webhooks/stripe` (Public)
  - **Flow**:
    ```
    1. Verify signature with Stripe.webhooks.constructEvent()
    2. Extract payload.data.object.metadata.order_id
    3. UPDATE orders SET status = 'PAYMENT_CONFIRMED', payment_status = 'SUCCEEDED'
    4. FOR EACH seller in order.seller_ids:
       - Calculate seller_amount = order_total * (1 - 0.13)
       - INSERT INTO escrow_accounts (order_id, seller_id, amount_usd)
    5. Send async notifications (via Cloud Tasks):
       - Email buyer: Payment confirmed
       - Email sellers: New order
       - FCM to buyers/sellers: Push notification
    6. Log in audit_logs (PAYMENT_SUCCEEDED)
    7. Return {success: true} to Stripe
    ```
  - **Test**: Simulate Stripe webhook, verify order status updated

- [ ] **Stripe Webhook: payment_intent.payment_failed**
  - [ ] Release inventory reserves
  - [ ] Mark order.status = 'CANCELLED'
  - [ ] Notify buyer
  - [ ] Test: Failed payment, inventory released

#### Stripe Seller Connect
- [ ] **Create Seller Stripe Account**
  - [ ] `POST /api/v1/sellers/payment/setup` (Auth required, role=SELLER)
    - Input: `{bank_account, routing_number, account_holder_name}`
    - Output: `{stripe_account_id, verification_status}`
    - Call Stripe.accounts.create() with type='express'
    - Generate Stripe Connect onboarding link (seller fills details)
    - Store stripe_connect_account_id in sellers table
    - Test: Create Stripe account, redirect to Stripe

- [ ] **Check Stripe Verification Status**
  - [ ] `GET /api/v1/sellers/payment/status` (Auth required, role=SELLER)
    - Output: `{stripe_account_id, charges_enabled, payouts_enabled}`
    - Query Stripe.accounts.retrieve(stripe_account_id)
    - Update sellers.stripe_connect_account_id cache
    - Test: Fetch account status

---

### Week 7-8: Seller Payouts

#### Payout Scheduling
- [ ] **Daily Payout Batch Job**
  - [ ] Cloud Scheduler: Trigger `POST /admin/jobs/process-payouts` at 14:00 UTC
  - [ ] **Payout Logic**:
    ```
    1. Find all orders with status='DELIVERED'
       AND delivered_at < NOW() - 14 days (dispute window closed)
       AND NOT already paid
    
    2. Group by seller_id
       Calculate: SUM(escrow_amount) per seller
    
    3. FOR EACH seller:
       - Verify stripe_connect_account_id exists
       - Verify charges_enabled = true
       - Verify payouts_enabled = true
       - Deduct platform fee: net_amount = gross * 0.87
    
    4. Call Stripe.transfers.create({
         amount: net_amount_cents,
         currency: 'usd',
         destination: seller_stripe_id,
         description: `Payout from Nepali Bazzar (Orders: ...)`
       })
    
    5. Create payouts record:
       INSERT INTO payouts (seller_id, stripe_payout_id, gross_amount, 
         platform_fee_usd, net_amount_usd, status='IN_TRANSIT',
         period_start_date, period_end_date)
    
    6. Update escrow:
       UPDATE escrow_accounts SET status='RELEASED_TO_SELLER'
       WHERE order in paid_orders
    
    7. Send email to seller:
       "Your payout of $X has been initiated"
    
    8. Log in audit_logs (PAYOUT_PROCESSED)
    ```
  - **Test**: Simulate payout job, verify transfers, check seller account

#### Payout Status Tracking
- [ ] **Get Seller Payouts**
  - [ ] `GET /api/v1/sellers/payouts` (Auth required, role=SELLER)
    - Output: `[{payout_id, gross_amount, net_amount, status, delivered_at}]`
    - Sort by created_at DESC
    - Test: View payout history

- [ ] **Get Seller Earnings Summary**
  - [ ] `GET /api/v1/sellers/earnings` (Auth required, role=SELLER)
    - Output: `{total_earned, pending_payout, available_payout, lifetime_sales}`
    - Calculate from orders + escrow status
    - Test: Earnings dashboard widget

---

## 📅 Phase 3: Launch & Polish (Weeks 9-12) | Month 3

### Week 9: Reviews & Custom Requests

#### Reviews & Ratings
- [ ] **Create Review**
  - [ ] `POST /api/v1/reviews` (Auth required, role=CONSUMER)
    - Input: `{order_id, rating, title, content}`
    - Output: `{review_id}`
    - Verify buyer is order.buyer_id
    - Verify order.status = 'DELIVERED'
    - Insert into reviews table
    - Calculate seller rating: AVG(rating) for seller_id
    - Test: Post review, verify rating updated

- [ ] **Get Product Reviews**
  - [ ] `GET /api/v1/products/:id/reviews` (Public)
    - Output: `[{review, reviewer_username, rating}]`
    - Filter published reviews
    - Sort by helpful (helpful_count DESC)
    - Paginate
    - Test: Get reviews for product

- [ ] **Get Seller Reviews**
  - [ ] `GET /api/v1/sellers/:id/reviews` (Public)
    - Output: `{avg_rating, review_count, reviews: [...]}`
    - Show seller's overall rating

#### Custom Requests (Simplified for MVP)
- [ ] **Create Custom Request**
  - [ ] `POST /api/v1/custom-requests` (Auth required, role=CONSUMER)
    - Input: `{title, description, request_type, budget_min, budget_max, images[]}`
    - Output: `{request_id, bid_deadline}`
    - Create custom_requests record
    - Upload images to Firebase Storage
    - Set bid_deadline = NOW + 7 days
    - Set status = 'OPEN_FOR_BIDS'
    - Notify sellers (FCM)
    - Test: Create custom request

- [ ] **List Open Custom Requests**
  - [ ] `GET /api/v1/custom-requests` (Public)
    - Output: `[{request, bid_count, buyer_avg_rating}]`
    - Filter status = 'OPEN_FOR_BIDS'
    - Sort by created_at DESC
    - Test: Browse requests

- [ ] **Submit Bid**
  - [ ] `POST /api/v1/custom-requests/:id/bids` (Auth required, role=SELLER)
    - Input: `{proposed_price_usd, delivery_days, notes}`
    - Output: `{bid_id}`
    - Verify seller profile not fully_verified (can still bid)
    - Check one bid per seller per request
    - Insert into bids table
    - Notify buyer: New bid received
    - Test: Submit bid, verify sealed (buyer can't see price)

- [ ] **Accept Bid (Close Request)**
  - [ ] `POST /api/v1/custom-requests/:id/accept-bid` (Auth required, role=CONSUMER)
    - Input: `{bid_id}`
    - Output: `{order_id}`
    - Mark custom_request.status = 'BID_ACCEPTED'
    - Mark bid.is_accepted = TRUE
    - Fetch accepted bid details
    - Create order from bid (similar to checkout, but custom price)
    - Create Stripe Payment Intent for bid amount
    - Test: Accept bid, create order, initiate payment

---

### Week 10-11: Search & Admin Dashboard

#### Product Search & Filtering
- [ ] **Search Products**
  - [ ] `GET /api/v1/products/search?q=shawl&category=textiles&max_price=200` (Public)
    - Output: `[{product, seller, rating}]`
    - Full-text search on products.title, description
    - Filter by category, price range, seller rating
    - Paginate (10 per page)
    - Sort: relevance, price, newest, highest_rated
    - **Optimization**: Cache search results in Redis (5-min TTL)
    - Test: Search "pashmina shawl", verify results

- [ ] **Browse by Category**
  - [ ] `GET /api/v1/categories/:id/products` (Public)
    - Output: `[{product}]` (paginated)
    - Load category tree from Redis cache
    - Test: Browse category, see products

#### Admin Dashboard
- [ ] **Dashboard Stats**
  - [ ] `GET /api/v1/admin/dashboard` (Auth required, role=ADMIN)
    - Output: `{stats: {total_users, total_sellers, gmv, orders_today, pending_payouts}}`
    - Calculate from DB queries (cache in Redis, 1-hr TTL)
    - Test: Load dashboard, stats accurate

- [ ] **Seller Management (Admin)**
  - [ ] `GET /api/v1/admin/sellers` (Auth required, role=ADMIN)
    - Output: `[{seller, verification_status, gmv, top_products}]`
    - Filter by verification_status
    - Paginate
    - Test: View all sellers, filter

  - [ ] `GET /api/v1/admin/sellers/:id` (Auth required, role=ADMIN)
    - Output: `{seller, documents, products, orders, earnings}`
    - Show KYC documents for review
    - Test: View seller details

  - [ ] `POST /api/v1/admin/sellers/:id/approve` (Auth required, role=CHECKER)
    - Update sellers.verification_status = 'APPROVED'
    - Update milestone_8_fully_verified_at = NOW
    - Send congratulations email
    - Log in audit_logs
    - Test: Approve seller, see email

  - [ ] `POST /api/v1/admin/sellers/:id/reject` (Auth required, role=CHECKER)
    - Input: `{reason}`
    - Update verification_status = 'REJECTED'
    - Send rejection email with reason
    - Test: Reject seller

- [ ] **Order Override (Refund)**
  - [ ] `POST /api/v1/admin/orders/:id/refund` (Auth required, role=ADMIN)
    - Input: `{reason, refund_amount}`
    - Output: `{refund_status}`
    - Verify order status (DELIVERED, REFUNDED)
    - Call Stripe.refunds.create()
    - Update order.status = 'REFUNDED'
    - Update escrow.status = 'REFUNDED_TO_BUYER'
    - Log in audit_logs
    - Test: Refund order, buyer receives money

---

### Week 11-12: Performance & Launch

#### Performance Testing
- [ ] **Load Test**
  - [ ] Simulate 500 concurrent users
  - [ ] Target: 99% latency < 500ms, error rate < 0.1%
  - [ ] Tool: Google Cloud Load Testing or Apache JMeter
  - [ ] Test endpoints: product list, search, checkout, order status
  - [ ] Verify auto-scaling works (Cloud Run scales up)
  - [ ] Check database connection pool
  - [ ] Document: baseline response times

- [ ] **Database Performance**
  - [ ] Run EXPLAIN ANALYZE on slow queries
  - [ ] Add missing indexes (based on profiling)
  - [ ] Test vacuum & analyze (VACUUM ANALYZE)
  - [ ] Verify no full table scans
  - [ ] Test with 100K products, 10K orders

#### Security Audit
- [ ] **Penetration Testing**
  - [ ] Test SQL injection (use parameterized queries everywhere)
  - [ ] Test XSS (validate all inputs)
  - [ ] Test CSRF (validate auth header)
  - [ ] Test unauthorized access (seller accessing admin, etc.)
  - [ ] Test payment workflow (change amount mid-checkout)
  - [ ] Generate security audit report

- [ ] **Compliance Check**
  - [ ] HTTPS everywhere (no HTTP)
  - [ ] JWT expiry enforced
  - [ ] Rate limiting active (1000 req/min)
  - [ ] Audit logs complete
  - [ ] PCI compliance readiness (Stripe handles cards)

#### Documentation
- [ ] **API Documentation**
  - [ ] Swagger/OpenAPI spec for all endpoints
  - [ ] Include request/response examples
  - [ ] Document error codes (400, 401, 403, 404, 500)
  - [ ] Authentication flow explanation
  - [ ] Webhook payload documentation

- [ ] **Deployment Runbook**
  - [ ] Step-by-step Cloud Build setup
  - [ ] Database migration steps
  - [ ] Secret Manager configuration
  - [ ] Rollback procedure
  - [ ] Emergency contacts

- [ ] **Operational Runbook**
  - [ ] Monitoring dashboards setup
  - [ ] Alert configuration
  - [ ] On-call procedures
  - [ ] Incident response
  - [ ] Logging retention policies

#### Frontend Readiness (Parallel with Backend)
- [ ] **Admin React App**
  - [ ] Pages: Dashboard, Categories, Products, Sellers, Orders
  - [ ] Connected to backend APIs
  - [ ] Error handling
  - [ ] Loading states

- [ ] **Buyer React App**
  - [ ] Pages: Browse, Search, Product Detail, Cart, Checkout, Orders
  - [ ] Stripe Elements integration
  - [ ] Connected to backend APIs

- [ ] **Seller Flutter App**
  - [ ] Pages: Login, Onboarding, Products, Orders, Earnings
  - [ ] Multi-platform (Web, iOS, Android)
  - [ ] Connected to backend APIs

---

## 🎯 Success Criteria

### By End of Month 1 (Week 4)
- ✅ Backend endpoint: `GET /health` returns 200
- ✅ Database: All 15 tables created, 118 categories seeded
- ✅ Authentication: Admin can login with email + Firebase
- ✅ Admin Dashboard: Load categories & products list
- ✅ API docs: 30+ endpoints documented
- ✅ Deployment: Backend running on Cloud Run @ `api.nepalibazzar.com`

### By End of Month 2 (Week 8)
- ✅ End-to-end: Buyer → Cart → Checkout → Stripe Payment → Order Created
- ✅ Seller Dashboard: View orders, upload products, track earnings
- ✅ Admin: Feature products, manage coupons, approve sellers
- ✅ Payout: Daily job processes payouts to seller Stripe accounts
- ✅ Seller can see payout history
- ✅ 100+ integration tests passing

### By End of Month 3 (Week 12)
- ✅ Reviews: Buyers post reviews, sellers have ratings
- ✅ Custom Requests: Buyers create requests, sellers submit bids
- ✅ Search: Full-text search on 100+ products, under 200ms
- ✅ Audit Logs: All admin/payment actions logged, accessible
- ✅ Load test: 500 concurrent users, < 500ms latency
- ✅ Security audit: Passed penetration testing
- ✅ All 3 frontends connected & functional
- ✅ **Ready for Launch** ✅

---

## 📊 Metrics Dashboard (Track During Development)

```
Week 4 (End of Foundation):
├─ Backend uptime: 99.9%+
├─ API latency: avg 50ms, p99 200ms
├─ Database size: ~50MB (seed data)
└─ Test coverage: 60%+ (auth, CRUD)

Week 8 (End of Marketplace):
├─ Backend uptime: 99.95%+
├─ API latency: avg 100ms, p99 300ms
├─ Database size: ~500MB (test data)
├─ 100 integration tests
└─ Payment success rate: 99%+

Week 12 (Launch Ready):
├─ Backend uptime: 99.99%+
├─ API latency: avg 150ms, p99 500ms
├─ All 3 frontends deployed
├─ 500+ users tested concurrently
├─ 0 critical security issues
└─ Ready for MVP Launch ✅
```

---

**Document Version**: 1.0  
**Owner**: Engineering Team  
**Status**: Ready for Implementation Sprint

---

Next Steps:
1. Assign team members to each deliverable (by week)
2. Setup project tracking (GitHub Projects / Jira)
3. Begin Week 1 work: Database provisioning & backend auth
4. Weekly sync: Review progress against checklist
