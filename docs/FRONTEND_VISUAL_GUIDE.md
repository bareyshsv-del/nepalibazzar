# Nepali Bazzar - Simplified Frontend Architecture

## User Portal Structure

```
                        NEPALI BAZZAR MARKETPLACE
                                  |
                    ________________|________________
                   |                |                |
                   v                v                v
         BUYER PORTAL       SELLER PORTAL       ADMIN PORTAL
      buyer.npl-baz.com   seller.npl-baz.com   admin.npl-baz.com
             |                  |                    |
         Flutter Web        Flutter Web          Flutter Web
           (buyer_app)       (seller_app)         (admin_app)
```

## Three Separate Flutter Web Applications

### 1️⃣ BUYER APP - `frontend/buyer_app/`

```
┌─────────────────────────────────────┐
│         BUYER/CONSUMER APP          │
│  buyer.nepali-bazzar.com            │
├─────────────────────────────────────┤
│                                     │
│  ┌──────────────────────────────┐  │
│  │ LOGIN PAGE                   │  │
│  │ - Email/Password             │  │
│  │ - Register link              │  │
│  └──────────────────────────────┘  │
│              |                      │
│              v                      │
│  ┌──────────────────────────────┐  │
│  │ HOME (BROWSE)                │  │
│  │ - Category filters           │  │
│  │ - Product grid               │  │
│  │ - Search bar                 │  │
│  │ - Cart icon (top)            │  │
│  └──────────────────────────────┘  │
│         |  |  |  |                  │
│         v  v  v  v                  │
│  ┌────┐ ┌────┐ ┌────┐ ┌────────┐  │
│  │PRD │ │DET │ │CRT │ │ORDERS  │  │
│  │LST │ │AIL │ │    │ │CUSTOM  │  │
│  └────┘ └────┘ └────┘ └────────┘  │
│         PAGES                       │
│                                     │
│  🔗 Connects To:                    │
│    - Backend /products              │
│    - Backend /custom-requests       │
│    - Backend /orders                │
│    - Payment gateway                │
│                                     │
└─────────────────────────────────────┘
```

**Pages:**
- Login → Browse → Product Detail → Cart → Orders
- Custom Request Form (buyer posts RFP, gets sealed bids from sellers)

**Users:** Consumers buying handicrafts

---

### 2️⃣ SELLER APP - `frontend/seller_app/`

```
┌─────────────────────────────────────┐
│       SELLER/ARTISAN APP            │
│  seller.nepali-bazzar.com           │
├─────────────────────────────────────┤
│                                     │
│  ┌──────────────────────────────┐  │
│  │ LOGIN PAGE                   │  │
│  │ - Email/Password             │  │
│  │ - Apply as seller            │  │
│  └──────────────────────────────┘  │
│              |                      │
│              v                      │
│  ┌──────────────────────────────┐  │
│  │ DASHBOARD                    │  │
│  │ - Sales metrics              │  │
│  │ - Pending bids count         │  │
│  │ - Earnings summary           │  │
│  │ - Recent orders              │  │
│  │ - Drawer navigation          │  │
│  └──────────────────────────────┘  │
│    |         |         |         |  │
│    v         v         v         v  │
│  ┌──────┐ ┌──────┐ ┌────────┐ ┌──┐ │
│  │PRODS │ │BIDS  │ │EARNINGS│ │OB││
│  │MGMT  │ │      │ │        │ │RD││
│  └──────┘ └──────┘ └────────┘ └──┘ │
│         DRAWER MENU PAGES            │
│                                     │
│  🔗 Connects To:                    │
│    - Backend /products (CRUD)       │
│    - Backend /custom-requests/bids  │
│    - Backend /orders/by-seller      │
│    - Backend /earnings              │
│    - Backend /onboarding/progress   │
│                                     │
└─────────────────────────────────────┘
```

**Pages (via Drawer):**
- Dashboard (home)
- My Products (CRUD operations)
- Custom Requests (submit sealed bids)
- Earnings & Payouts
- Onboarding Progress (milestone tracking)

**Users:** Artisan/Seller merchants managing their shop

---

### 3️⃣ ADMIN APP - `frontend/admin_app/`

```
┌─────────────────────────────────────┐
│       ADMIN/PLATFORM APP            │
│  admin.nepali-bazzar.com            │
├─────────────────────────────────────┤
│                                     │
│  ┌──────────────────────────────┐  │
│  │ LOGIN PAGE                   │  │
│  │ - Email/Password             │  │
│  │ - 2FA (future)               │  │
│  └──────────────────────────────┘  │
│              |                      │
│              v                      │
│  ┌──────────────────────────────┐  │
│  │ DASHBOARD                    │  │
│  │ - Total users count          │  │
│  │ - Total sellers count        │  │
│  │ - Total orders               │  │
│  │ - Open disputes              │  │
│  │ - Pending verifications      │  │
│  │ - Drawer navigation          │  │
│  └──────────────────────────────┘  │
│    |         |         |         |  │
│    v         v         v         v  │
│  ┌──────┐ ┌────────┐ ┌──────┐ ┌──┐ │
│  │SEL.  │ │SELLER  │ │DISPT │ │RP││
│  │LIST  │ │VERIFY  │ │UTES  │ │TS││
│  └──────┘ └────────┘ └──────┘ └──┘ │
│         DRAWER MENU PAGES            │
│                                     │
│  🔗 Connects To:                    │
│    - Backend /sellers (list/verify) │
│    - Backend /sellers/:id/documents │
│    - Backend /disputes              │
│    - Backend /reports/analytics     │
│    - Backend /admin/actions (audit) │
│                                     │
└─────────────────────────────────────┘
```

**Pages (via Drawer):**
- Dashboard (platform metrics)
- Sellers (list & manage)
- Seller Verification (review docs, approve/reject)
- Disputes (resolution)
- Reports (analytics & revenue)

**Users:** Platform admins managing marketplace operations

---

## All Apps Share These Technologies

```
┌─────────────────────────────────────┐
│        SHARED TECH STACK             │
├─────────────────────────────────────┤
│                                     │
│  Framework:  Flutter 3.0+           │
│  Language:   Dart                   │
│  UI:         Material 3             │
│  Routing:    go_router              │
│  State:      riverpod               │
│  HTTP:       dio                    │
│  Font:       Poppins (google_fonts) │
│                                     │
│  Colors:                            │
│  - Primary:   #8B0000 (Nepal Red)   │
│  - Secondary: #FFA500 (Saffron)     │
│  - White on colored backgrounds     │
│                                     │
│  Deployment: Google Cloud           │
│  - Cloud Storage (static files)     │
│  - Cloud CDN (caching)              │
│  - Cloud Load Balancer              │
│                                     │
└─────────────────────────────────────┘
```

---

## Data Flow Between Apps & Backend

```
BUYER APP                SELLER APP              ADMIN APP
    |                        |                       |
    |--- /products ------\   |--- /products --\      |
    |--- /custom-req --\ |   |--- /bids ----\ |      |
    |--- /orders ----\ | |   |--- /earnings | |      |
    |--- /checkout \ | | |   |--- /onboard | |      |
    |                | | |   |              | |      |
    \________________|_|_|_____________________|______\
                     |       |       |        |
                     v       v       v        v
               ┌──────────────────────────┐
               │   BACKEND (Go + DB)      │
               │  api.nepali-bazzar.com   │
               │                          │
               │ - /auth (login/register) │
               │ - /products (CRUD)       │
               │ - /custom-requests (RFP) │
               │ - /bids (sealed)         │
               │ - /orders (CRUD)         │
               │ - /sellers (mgmt)        │
               │ - /payments/escrow       │
               │ - /reports               │
               │                          │
               └──────────────────────────┘
                     |        |
                     v        v
              ┌─────────────────────┐
              │  DATABASES & CACHE  │
              │                     │
              │ - PostgreSQL 15     │
              │ - Redis (sessions)  │
              │ - Cloud Storage     │
              │                     │
              └─────────────────────┘
```

---

## Development Workflow

### Option 1: Run All Apps in Development

```bash
# Terminal 1: Buyer App
cd frontend/buyer_app
flutter run -d chrome       # http://localhost:7357

# Terminal 2: Seller App
cd frontend/seller_app
flutter run -d firefox      # http://localhost:7358

# Terminal 3: Admin App
cd frontend/admin_app
flutter run -d edge         # http://localhost:7359
```

Each gets its own localhost port.

### Option 2: Run One App at a Time

```bash
# Work on buyer app
cd frontend/buyer_app
flutter run -d chrome

# Later, switch to seller app
cd ../seller_app
flutter run -d chrome
```

---

## Deployment Topology

```
┌────────────────────────────────────────────────────┐
│           DOMAIN ROUTING (DNS/LB)                  │
├────────────────────────────────────────────────────┤
│                                                    │
│  buyer.nepali-bazzar.com                          │
│     ↓                                              │
│  ┌──────────────────┐                            │
│  │ Cloud CDN        │ ← Caches buyer_app          │
│  │ (global edge)    │                            │
│  └──────────────────┘                            │
│     ↓                                              │
│  ┌──────────────────┐                            │
│  │ Cloud Storage    │ ← Serves buyer_app/build/web│
│  │ (buyer_app/)     │                            │
│  └──────────────────┘                            │
│                                                    │
│─────────────────────────────────────────────────│
│                                                    │
│  seller.nepali-bazzar.com                         │
│     ↓                                              │
│  ┌──────────────────┐                            │
│  │ Cloud CDN        │ ← Caches seller_app         │
│  │ (global edge)    │                            │
│  └──────────────────┘                            │
│     ↓                                              │
│  ┌──────────────────┐                            │
│  │ Cloud Storage    │ ← Serves seller_app/build/web
│  │ (seller_app/)    │                            │
│  └──────────────────┘                            │
│                                                    │
│─────────────────────────────────────────────────│
│                                                    │
│  admin.nepali-bazzar.com                          │
│     ↓                                              │
│  ┌──────────────────┐                            │
│  │ Cloud CDN        │ ← Caches admin_app          │
│  │ (global edge)    │                            │
│  └──────────────────┘                            │
│     ↓                                              │
│  ┌──────────────────┐                            │
│  │ Cloud Storage    │ ← Serves admin_app/build/web│
│  │ (admin_app/)     │                            │
│  └──────────────────┘                            │
│                                                    │
└────────────────────────────────────────────────────┘
     All three call the same backend API:
     api.nepali-bazzar.com → Cloud Run (Go app)
```

---

## Quick Start Commands

```bash
# Setup
cd frontend/buyer_app && flutter pub get
cd frontend/seller_app && flutter pub get
cd frontend/admin_app && flutter pub get

# Run (pick one)
cd frontend/buyer_app && flutter run -d chrome

# Build
cd frontend/buyer_app && flutter build web --release
# Output: build/web/ → ready to deploy

# Deploy to Cloud
gsutil -m cp -r build/web/* gs://nepali-bazzar-buyer/
```

---

## Key Benefits of This Architecture

✅ **Simplicity** - Each app has ~400 lines of code (all pages in main.dart)  
✅ **Clarity** - Users know exactly where to go (different URLs for each role)  
✅ **Independence** - Update seller app without affecting buyer app  
✅ **Performance** - Smaller bundle sizes, faster initial load  
✅ **Maintenance** - Easy to debug and test specific features  
✅ **Scalability** - Add new apps (mobile, desktop) easily  

---

## Next Steps

1. ✅ Create three Flutter web apps (DONE)
2. ✅ Set up routing and pages (DONE)
3. ✅ Implement Material 3 theme (DONE)
4. 🔄 Connect to backend API (IN PROGRESS)
5. 🔄 Add authentication (IN PROGRESS)
6. 🔄 Implement real data flows (IN PROGRESS)
7. ⏳ Deploy to Cloud Storage + CDN
8. ⏳ Configure DNS and SSL
9. ⏳ Set up monitoring and logging
10. ⏳ Launch to users

---

**Status:** MVP complete with simplified, production-ready UI architecture.
