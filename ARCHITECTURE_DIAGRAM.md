# Architecture Diagram: Nepali Bazzar Multi-App System

## System Architecture

```
                        USERS
              ┌─────────┬──────────┬─────────┐
              │ ADMIN   │ SELLER   │ BUYER   │
              └────┬────┴────┬─────┴────┬────┘
                   │         │         │
        ┌──────────┴─────────┴─────────┴──────────┐
        │      FIREBASE PROJECT: nepalibazzar-yorleek    │
        │                                         │
        ├─────────────────────────────────────────┤
        │        AUTHENTICATION (Shared)          │
        │  • Email/Password signin                │
        │  • Role assignment (admin/seller/buyer) │
        │  • Session management                   │
        └─────────────────┬───────────────────────┘
                          │
        ┌─────────────────┴───────────────────────┐
        │                                         │
        ▼                                         ▼
    ┌─────────────────────┐        ┌──────────────────────┐
    │ FIRESTORE (Real-time)       │ CLOUD STORAGE        │
    │                              │ (Media Files)         │
    ├─────────────────────┤        ├──────────────────────┤
    │ • users             │        │ products/            │
    │ • products          │        │  ├─ {productId}/     │
    │ • shops             │        │  │  ├─ photo_0.jpg   │
    │ • orders            │        │  │  └─ photo_1.jpg   │
    │ • categories        │        │ users/               │
    │ • craftsmen         │        │  └─ {userId}/        │
    │ • companies         │        │     └─ avatar.jpg    │
    │                     │        │ docs/                │
    │ Security Rules:     │        │  └─ verification.pdf │
    │ ✓ Admins: all      │        │                      │
    │ ✓ Sellers: own     │        │ Permissions:         │
    │ ✓ Buyers: read     │        │ ✓ Authenticated      │
    │                     │        │ ✓ Role-based         │
    └──────────┬──────────┘        └──────────┬───────────┘
               │                              │
               └──────────────┬───────────────┘
                              │
                ┌─────────────┴────────────────┐
                │                              │
                ▼                              ▼
        ┌──────────────────┐         ┌──────────────────┐
        │  FIREBASE AUTH   │         │  FIREBASE CDN    │
        │                  │         │                  │
        │ • Session tokens │         │ • Global edge    │
        │ • User profiles  │         │ • Fast image     │
        │ • Permissions    │         │ • Caching        │
        └──────────────────┘         └──────────────────┘
```

## Data Flow

```
┌──────────────┐
│ ADMIN APP    │
└──────┬───────┘
       │ Creates Product
       │
       ▼
┌─────────────────────┐
│  FIRESTORE DB       │
│  products/          │
│  ├─ name: "Shawl"  │
│  ├─ price: 5000     │
│  ├─ seller: seller1 │
│  └─ stock: 10       │
└────┬────────┬───────┘
     │        │
  ┌──▼──┐   ┌─▼─────┐
  │     │   │       │
  ▼     ▼   ▼       ▼
ADMIN SELLER BUYER  (all see product)
  │     │     │
  │     ▼     │
  │   Updates │
  │   stock:8 │
  │           │
  └───────────▼
      BUYER SEES
      Stock: 8 (Live!)
      
    ┌─────────┐
    │ CREATES │
    │ ORDER   │
    └────┬────┘
         │
         ▼
    ┌─────────────┐
    │ orders/     │
    │ orderID: {} │
    │ sellerId    │
    │ buyerId     │
    │ status:     │
    │ pending     │
    └────┬────────┘
         │
    ┌────┴────┐
    │          │
    ▼          ▼
  SELLER   ADMIN
  Sees &    Views &
  Updates   Approves
  Status    Status
```

## App Responsibilities

```
┌─────────────────────────────────────────────────────────┐
│                    ADMIN APP                            │
├─────────────────────────────────────────────────────────┤
│ ✓ Manage craftsmen (CRUD)                              │
│ ✓ Manage companies (CRUD)                              │
│ ✓ Manage categories (CRUD)                             │
│ ✓ Manage products (CRUD) - all sellers' products       │
│ ✓ View all orders                                       │
│ ✓ Approve/reject sellers                               │
│ ✓ View analytics and reports                           │
│ ✓ User management                                       │
└─────────────────────────────────────────────────────────┘
        │
        ├─────────────────────────────────────────┐
        │                                         │
        ▼                                         ▼
┌───────────────────────────┐      ┌──────────────────────────┐
│     SELLER APP            │      │      BUYER APP           │
├───────────────────────────┤      ├──────────────────────────┤
│ ✓ Manage own shop         │      │ ✓ Browse products        │
│ ✓ Add/edit products       │      │ ✓ Search products        │
│ ✓ Manage stock            │      │ ✓ View product details   │
│ ✓ Upload product images   │      │ ✓ Add to cart            │
│ ✓ View own orders         │      │ ✓ Place orders           │
│ ✓ Update order status     │      │ ✓ Track orders           │
│ ✓ Manage payout info      │      │ ✓ View order history     │
│ ✓ View seller analytics   │      │ ✓ Write reviews          │
└───────────────────────────┘      └──────────────────────────┘
```

## Security Model

```
┌──────────────────────────────────────────────────────┐
│            FIRESTORE SECURITY RULES                 │
├──────────────────────────────────────────────────────┤
│                                                      │
│ IF user.role == "admin"                             │
│   → Allow read/write ALL collections                │
│                                                      │
│ IF user.role == "seller"                            │
│   → Allow read ALL products                         │
│   → Allow write own products                        │
│   → Allow read/write own shop                       │
│   → Allow read own orders                           │
│                                                      │
│ IF user.role == "buyer"                             │
│   → Allow read ALL products                         │
│   → Allow read own orders                           │
│   → Allow create new orders                         │
│                                                      │
│ EVERYONE                                            │
│   → Allow read categories, craftsmen, companies    │
│                                                      │
└──────────────────────────────────────────────────────┘
```

## Deployment Architecture

```
                    USERS
                     │
    ┌────────────────┼────────────────┐
    │                │                │
    ▼                ▼                ▼
BROWSER         BROWSER          BROWSER
    │                │                │
    ▼                ▼                ▼
ADMIN APP        SELLER APP       BUYER APP
Built with       Built with       Built with
Flutter Web      Flutter Web      Flutter Web
    │                │                │
    └────────────────┴────────────────┘
                     │
          ┌──────────┴──────────┐
          │                     │
          ▼                     ▼
    ┌──────────────┐     ┌──────────────┐
    │FIREBASE AUTH │     │  FIRESTORE   │
    │              │     │  DATABASE    │
    │ Verifies     │     │              │
    │ user token   │     │ Enforces     │
    │              │     │ rules        │
    └──────────────┘     └──────────────┘
          │                     │
          └─────────────────────┘
                     │
              ┌──────┴──────┐
              │             │
              ▼             ▼
          FIRESTORE    CLOUD STORAGE
          REALTIME     IMAGES & FILES
          UPDATES      SERVED BY CDN
```

## File Storage Organization

```
Cloud Storage Bucket: gs://nepalibazzar-yorleek.appspot.com/

├── products/
│   ├── {productId1}/
│   │   ├── photo_0.jpg
│   │   ├── photo_1.jpg
│   │   └── photo_2.jpg
│   └── {productId2}/
│       ├── photo_0.jpg
│       └── photo_1.jpg
│
├── users/
│   ├── {userId1}/
│   │   └── avatar.jpg
│   └── {userId2}/
│       └── avatar.jpg
│
└── docs/
    ├── {userId1}/
    │   ├── identity_verification.pdf
    │   └── business_registration.pdf
    └── {userId2}/
        └── identity_verification.pdf
```

## Database Collections

```
Firestore Database

users/
  {userId}/
    email: string
    role: "admin"|"seller"|"buyer"
    name: string
    createdAt: timestamp
    updatedAt: timestamp

products/
  {productId}/
    name: string
    price: number
    description: string
    category: string
    sellerId: string
    stock: number
    photoUrls: [string]
    coverPhotoIndex: number
    createdAt: timestamp
    updatedAt: timestamp

shops/
  {shopId}/
    shopName: string
    sellerId: string
    description: string
    rating: number
    createdAt: timestamp
    updatedAt: timestamp

orders/
  {orderId}/
    buyerId: string
    sellerId: string
    productIds: [string]
    quantities: [number]
    totalPrice: number
    status: "pending"|"shipped"|"delivered"
    createdAt: timestamp
    updatedAt: timestamp

categories/
  {categoryId}/
    name: string
    description: string
    createdAt: timestamp

craftsmen/
  {craftsmanId}/
    name: string
    specialty: string
    experience: number
    rating: number
    createdAt: timestamp

companies/
  {companyId}/
    name: string
    industry: string
    region: string
    rating: number
    createdAt: timestamp
```

## Cost Breakdown (Monthly)

```
╔════════════════════════════════════════╗
║     FIREBASE PRICING (Shared)          ║
╠════════════════════════════════════════╣
║ Firestore                              ║
║  • 1M reads/month = ~$6                ║
║  • 100k writes/month = ~$5             ║
║                                        ║
║ Cloud Storage                          ║
║  • 100GB storage = ~$5                 ║
║  • 50GB bandwidth = ~$2                ║
║                                        ║
║ Firebase Hosting (3 apps)              ║
║  • Hosting = ~$1                       ║
║  • Bandwidth = ~$0.50                  ║
║                                        ║
║ Authentication                         ║
║  • Up to 50k users = Free              ║
║                                        ║
╠════════════════════════════════════════╣
║ TOTAL MONTHLY                          ║
║ ~$20-25                                ║
╚════════════════════════════════════════╝

vs. 3 Separate Projects = ~$60-75/month
SAVINGS: ~$50/month = $600/year
```

---

**Visual Summary**: Single Firebase project powers three Flutter apps with role-based security and real-time data synchronization.
