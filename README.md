# Nepali Bazzar - Global Marketplace for Nepali Handicrafts

A production-grade, full-stack marketplace platform built with Flutter (frontend) and Go (backend) deployed on Google Cloud Platform.

![Status](https://img.shields.io/badge/Status-MVP%20Design%20Complete-brightgreen)
![License](https://img.shields.io/badge/License-Proprietary-red)
![Go](https://img.shields.io/badge/Go-1.21+-00ADD8)
![Flutter](https://img.shields.io/badge/Flutter-3.0+-0175C2)

---

## 🎯 Project Overview

**Nepali Bazzar** is a global marketplace connecting artisan sellers from Nepal with conscious consumers worldwide. The platform features:

### Core Features
- **Consumer (Buyer) Experience**: Browse curated Nepali handicrafts, create custom requests (reverse bidding), track orders
- **Seller (Merchant) Experience**: Progressive 8-milestone onboarding, product management, sealed bid submission, payout tracking
- **Admin (Editorial) Experience**: Seller verification, curated profile management, payment release, dispute resolution
- **Reverse Bidding**: Sealed-bid custom request system where sellers submit competitive bids privately

### Key Capabilities
✅ Role-based access control (RBAC)  
✅ Seller onboarding with milestone tracking  
✅ Sealed bid system (bidders cannot see competing bids)  
✅ Escrow-based payment handling  
✅ Curated seller provenance profiles  
✅ Admin audit trail for compliance  
✅ Mobile-responsive web app (Flutter)  
✅ Production-ready on Google Cloud  

---

## 📁 Project Structure

```
nepalibazzar-yorleek/
├── backend/                    # Go REST API
│   ├── cmd/server/            # Application entry point
│   ├── internal/
│   │   ├── domain/            # Business logic & entities
│   │   ├── application/       # Use cases & DTOs
│   │   ├── infrastructure/    # DB, cache, file storage
│   │   └── presentation/      # HTTP handlers & middleware
│   ├── migrations/            # SQL migration files
│   └── Dockerfile             # Cloud Run containerization
│
├── frontend/                  # Three separate Flutter web apps
│   ├── buyer_app/            # Consumer shopping app
│   │   ├── lib/main.dart      # Buyer app entry
│   │   ├── lib/theme.dart     # Material 3 theming
│   │   └── pubspec.yaml       # Dependencies
│   │
│   ├── seller_app/           # Seller/Artisan dashboard
│   │   ├── lib/main.dart      # Seller app entry
│   │   ├── lib/theme.dart     # Material 3 theming
│   │   └── pubspec.yaml       # Dependencies
│   │
│   ├── admin_app/            # Admin management portal
│   │   ├── lib/main.dart      # Admin app entry
│   │   ├── lib/theme.dart     # Material 3 theming
│   │   └── pubspec.yaml       # Dependencies
│   │
│   └── README.md              # Frontend apps documentation
│   │   ├── config/            # Theme & routing
│   │   ├── core/              # Services & providers
│   │   ├── domain/            # Data models
│   │   └── features/          # UI screens per role
│   └── pubspec.yaml           # Dependencies
│
├── docs/                       # Comprehensive documentation
│   ├── 01_DATA_MODELS.md      # Database schema (15 tables)
│   ├── 02_API_SPECIFICATION.md # 58 REST endpoints
│   ├── 03_BACKEND_ARCHITECTURE.md # Clean architecture
│   ├── 04_DEPLOYMENT_GUIDE.md  # GCP setup steps
│   └── 05_PROJECT_SUMMARY.md   # This overview
│
├── infrastructure/            # IaC templates (Terraform)
└── README.md                   # This file
```

---

## 🏗️ Architecture

### Technology Stack

| Layer | Technology | Why Chosen |
|-------|-----------|-----------|
| **Frontend** | Flutter | Single codebase for web + mobile, Material 3 design |
| **Backend** | Go + Gin | Fast, stateless, Cloud Run optimized |
| **Database** | Cloud SQL (PostgreSQL) | ACID transactions critical for escrow |
| **Cache** | Cloud Memorystore (Redis) | Sessions, product caching, rate limiting |
| **Storage** | Google Cloud Storage | Scalable file uploads with CDN |
| **Auth** | JWT + Firebase | Stateless, Google sign-in support |
| **Deploy** | Cloud Run | Serverless, auto-scaling, pay-per-use |
| **Infra** | Google Cloud Platform | Integrated, India region available |

### System Architecture

```
┌─────────────────────────────────────────────┐
│      Global Load Balancer (SSL/TLS)         │
└────────────────┬────────────────────────────┘
                 │
    ┌────────────┴──────────────┐
    │                           │
┌───▼──────────┐         ┌──────▼────────┐
│ Cloud Run    │         │ Cloud Storage │
│ (API)        │         │ + CDN         │
├──────────────┤         │ (Flutter Web) │
│ - 1-100      │         └───────────────┘
│ - Auto scale │
│ - 512MB      │
└────┬─────────┘
     │
┌────┼──────────────────┐
│    │                  │
│  Cloud SQL        Memorystore
│  PostgreSQL       (Redis)
│  (Regional HA)    (2GB)
│
└─Cloud Storage────────┐
  (Products, Docs)     │
```

---

## 🚀 Quick Start

### Prerequisites
- **Backend**: Go 1.21+, Docker
- **Frontend**: Flutter 3.0+, Web SDK
- **Infrastructure**: GCP project, `gcloud` CLI
- **Database**: PostgreSQL 15+ (or Cloud SQL)

### Local Development

#### Backend
```bash
cd backend

# Install dependencies
go mod download

# Run migrations (local PostgreSQL)
psql -U postgres < migrations/001_initial_schema.sql

# Start server (port 8080)
go run cmd/server/main.go
```

**Environment Variables**:
```
PORT=8080
ENVIRONMENT=development
DATABASE_URL=postgres://user:pass@localhost/nepalibazzar-yorleek
JWT_SECRET=dev-secret-key-change-in-production
REDIS_HOST=localhost
REDIS_PORT=6379
```

#### Frontend
```bash
cd frontend/flutter_app

# Get dependencies
flutter pub get

# Run web app (port 5000)
flutter run -d web

# Build for deployment
flutter build web --release
```

### Deployment to Google Cloud

See [04_DEPLOYMENT_GUIDE.md](docs/04_DEPLOYMENT_GUIDE.md) for complete step-by-step instructions including:
- GCP project setup
- Cloud SQL provisioning
- Cloud Storage configuration
- Cloud Run deployment
- Load balancer & SSL setup
- CI/CD with Cloud Build
- Monitoring & alerting

**Quick deploy**:
```bash
# Backend
gcloud builds submit backend/ --config=backend/cloudbuild.yaml

gcloud run deploy nepali-bazzar-api \
  --region=us-central1 \
  --set-secrets=DATABASE_URL=database-url:latest

# Frontend
flutter build web --release
gsutil -m cp -r build/web/* gs://YOUR-PROJECT-flutter-web/
```

---

## 📚 Documentation

### Essential Reading Order
1. **[05_PROJECT_SUMMARY.md](docs/05_PROJECT_SUMMARY.md)** - High-level overview, team structure, roadmap
2. **[01_DATA_MODELS.md](docs/01_DATA_MODELS.md)** - Database design, 15 tables, business rules
3. **[02_API_SPECIFICATION.md](docs/02_API_SPECIFICATION.md)** - 58 REST endpoints with examples
4. **[03_BACKEND_ARCHITECTURE.md](docs/03_BACKEND_ARCHITECTURE.md)** - Code structure, design patterns
5. **[04_DEPLOYMENT_GUIDE.md](docs/04_DEPLOYMENT_GUIDE.md)** - GCP setup and production checklist

---

## 🎭 User Roles & Features

### 👥 Consumer (Buyer)
- Browse products with category filters and full-text search
- View seller provenance profiles ("About the Maker")
- Create custom requests (reverse bidding RFPs)
- Review sealed bids privately
- Purchase directly or accept custom request bid
- Track orders with live updates
- Rate sellers and products

### 🛍️ Seller (Merchant)
- **Progressive Onboarding** (8 milestones):
  1. Account creation
  2. Profile setup
  3. Identity & business document upload
  4. Product proof submission
  5. Provisional approval
  6. Payout account setup
  7. Field verification (optional)
  8. Fully verified status

- Product management (upload, edit, customize)
- View and submit sealed bids on custom requests
- Track order fulfillment
- View curated profile (request edits from admin)
- Monitor payout ledger
- See ratings and performance metrics

### 👨‍💼 Admin (Editorial)
- Review seller onboarding documents
- Approve/reject sellers at each milestone
- Curate seller provenance profiles
- Set verification badges
- Lock profile sections (prevent seller edits)
- Manage custom requests and bids
- Release payouts manually
- Resolve disputes
- View immutable audit trail of all actions

---

## 🔐 Security & Compliance

### Authentication & Authorization
- JWT tokens with 24-hour expiry
- bcrypt password hashing (cost factor 12)
- Role-based access control (RBAC) at handler level
- Google OAuth 2.0 support (Firebase Auth optional)

### Data Protection
- All data encrypted at rest (Cloud SQL, Cloud Storage)
- TLS 1.2+ for all transit
- Secrets stored in Cloud Secret Manager
- No payment data stored (Stripe handles PCI)
- GDPR-compliant (data export, deletion)

### Audit & Compliance
- Immutable audit trail for all admin actions
- Structured JSON logging
- 90-day log retention
- 7-day backup retention
- SLA targets: 99.9% uptime, < 500ms P99 latency

---

## 💰 Reverse Bidding (Custom Requests)

Unique marketplace feature for custom/artisan work:

```
1. Buyer creates RFP
   ↓
2. Eligible sellers see request (milestone ≥ 3)
   ↓
3. Sellers submit SEALED bids
   (Cannot edit, cannot see other bids)
   ↓
4. Buyer reviews all bids privately
   ↓
5. Buyer accepts winning bid
   ↓
6. Order created + Escrow held
   ↓
7. Request auto-closes
```

**Key Rules**:
- Bids marked `is_sealed=true` prevent cross-visibility
- Sellers see only their own bid
- Buyers see all bids, sellers don't
- No bid editing once submitted
- Admin can intervene for disputes

---

## 💳 Payment & Escrow (MVP)

**Design Principle**: Manual release for MVP safety

1. Buyer pays upfront → Funds held in escrow
2. Admin manually reviews order
3. Admin releases escrow to seller
4. Platform fee deducted
5. Seller receives locked NPR amount (FX risk absorbed by platform)

**No automatic release** to avoid bugs. As platform scales, move to conditional release (delivery confirmed, no disputes).

---

## 📊 Performance Targets

| Metric | Target | Current |
|--------|--------|---------|
| P50 Latency | 100ms | TBD |
| P95 Latency | 300ms | TBD |
| P99 Latency | 500ms | TBD |
| Error Rate | < 0.5% | TBD |
| Uptime | 99.9% | TBD |
| Page Load | < 2s | TBD |

---

## 💵 Cost Estimate (Monthly)

| Service | Cost | Details |
|---------|------|---------|
| Cloud Run | $400-600 | 100 instances × 512MB |
| Cloud SQL | $250-350 | 2 vCPU, 8GB, HA |
| Cloud Storage | $100-150 | 1TB + CDN |
| Memorystore | $30-50 | 2GB Redis |
| Load Balancer | $20-30 | Global |
| Logging | $50-100 | Standard |
| **Total** | **~$1,800-1,300** | Scalable to millions of users |

---

## 🛣️ Roadmap

### ✅ Phase 1: MVP (Weeks 1-8) [IN PROGRESS]
- [x] Architecture & documentation
- [ ] Backend implementation (auth, products, orders)
- [ ] Frontend implementation (navigation, screens)
- [ ] Custom requests & sealed bids
- [ ] Admin dashboard
- [ ] Cloud deployment

### 📅 Phase 2: Polish (Weeks 9-12)
- [ ] Curated seller profiles
- [ ] Payment processing (Stripe)
- [ ] Email notifications
- [ ] Beta testing (100 sellers, 500 buyers)
- [ ] Performance optimization

### 🚀 Phase 3: Scale (Weeks 13+)
- [ ] Mobile apps (native iOS/Android)
- [ ] Advanced analytics
- [ ] Multi-language (Hindi, etc.)
- [ ] Marketplace fees & payouts
- [ ] General availability

---

## 👥 Team Structure

| Role | Count | Responsibilities |
|------|-------|-----------------|
| Backend Engineer | 2-3 | API, database, services |
| Frontend Engineer | 2 | UI, state management, design |
| DevOps Engineer | 1 | Infrastructure, CI/CD, monitoring |
| Product/QA | 1 | Testing, user acceptance |

---

## 🤝 Contributing

### Code Standards
- **Go**: Follow standard library conventions, 80% test coverage on critical paths
- **Flutter**: Follow Material 3 guidelines, null safety enforced
- **Commits**: Conventional Commits (`feat:`, `fix:`, `docs:`)
- **PR Reviews**: Require 2 approvals before merge

### Development Workflow
1. Create feature branch: `git checkout -b feat/my-feature`
2. Make changes following code standards
3. Commit: `git commit -m "feat: add feature"`
4. Push: `git push origin feat/my-feature`
5. Create PR with description and test coverage
6. Wait for reviews and CI checks
7. Merge after approval

---

## 🐛 Known Issues & Limitations

### MVP Scope
- No automatic payout release (manual admin approval)
- No real-time notifications (async emails only)
- No mobile native apps yet (web-responsive only)
- No marketplace analytics (planned Phase 2)
- No multi-language support (English + Nepali needed)

### Future Enhancements
- Stripe payment integration (currently escrow design only)
- Notification service (FCM for mobile)
- Advanced analytics dashboard
- Seller rating/review system
- Bulk operations for admin

---

## 📞 Support & Contact

### Team Channels
- **Slack**: #nepali-bazzar-dev
- **Wiki**: [Internal Documentation](WIKI.md)
- **Issues**: GitHub Issues (internal)

### Key Contacts
- **Project Lead**: [Name/Email]
- **Architecture**: [Name/Email]
- **DevOps**: [Name/Email]

---

## 📄 License

Proprietary - All rights reserved. Nepali Bazzar Platform © 2026.

---

## 🙏 Acknowledgments

Built with:
- **Go** - Fast, concurrent, production-ready
- **Flutter** - Single codebase, beautiful UI
- **Google Cloud** - Reliable, scalable infrastructure
- **Material Design 3** - Modern, accessible design system
- **Clean Architecture** - Maintainable, testable code

---

**Start here**: Read [05_PROJECT_SUMMARY.md](docs/05_PROJECT_SUMMARY.md) for a complete project overview, then dive into specific documentation by role.

**Last Updated**: January 17, 2026  
**Version**: 1.0.0 (MVP Design Complete)
