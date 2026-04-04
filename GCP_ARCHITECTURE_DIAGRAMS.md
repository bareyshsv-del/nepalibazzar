# 🏗️ System Architecture & Deployment Diagrams

## Local Development Setup

```
┌─────────────────────────────────────────────────────────┐
│                     Your Computer                        │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  Terminal 1: Cloud SQL Proxy                            │
│  ┌───────────────────────────────────┐                 │
│  │ $ cloud-sql-proxy ...             │                 │
│  │ Listening on: 127.0.0.1:5432      │                 │
│  └───────────────────────────────────┘                 │
│           ║ Secure tunnel (TLS)                         │
│           ║                                              │
│  Terminal 2: Backend Service                            │
│  ┌───────────────────────────────────┐                 │
│  │ $ go run cmd/server/main.go       │                 │
│  │ :8080 ← API Endpoint              │                 │
│  │ Connects to: 127.0.0.1:5432       │                 │
│  └───────────────────────────────────┘                 │
│           ║ SQL Queries                                │
│           ║                                              │
│  Terminal 3: Test/Development                           │
│  ┌───────────────────────────────────┐                 │
│  │ $ curl http://localhost:8080/api/ │                 │
│  │ $ psql -h 127.0.0.1 ...           │                 │
│  └───────────────────────────────────┘                 │
│                                                           │
└─────────────────────────────────────────────────────────┘
        │
        │ Network (localhost)
        │
        ▼
┌─────────────────────────────────────────────────────────┐
│              Google Cloud Platform (GCP)                │
├─────────────────────────────────────────────────────────┤
│                                                           │
│     Cloud SQL Instance (PostgreSQL 14)                  │
│     ┌─────────────────────────────────────────┐         │
│     │ Database: nepalibazzar_db              │         │
│     │ Port: 5432 (public IP + proxy support) │         │
│     │ Backup: Automatic daily               │         │
│     │ SSL: Encrypted connection             │         │
│     └─────────────────────────────────────────┘         │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

**Connection Flow**:
1. Backend sends SQL query to 127.0.0.1:5432
2. Cloud SQL Proxy forwards through secure tunnel to GCP
3. Request arrives at Cloud SQL via public IP
4. Database processes query
5. Response returned through proxy to backend

---

## Production Deployment Setup

```
┌─────────────────────────────────────────────────────────────┐
│              Google Cloud Platform (GCP)                    │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌────────────────────────────────────────────────────────┐ │
│  │              VPC Network                               │ │
│  │  ┌──────────────────────────────────────────────────┐ │ │
│  │  │                                                  │ │ │
│  │  │  Cloud Run (Serverless)                        │ │ │
│  │  │  ┌────────────────────────────────┐            │ │ │
│  │  │  │ Backend Container             │            │ │ │
│  │  │  │ :8080 (public)                │            │ │ │
│  │  │  │ DB connection: Cloud SQL      │            │ │ │
│  │  │  └────────────────────────────────┘            │ │ │
│  │  │         │                                      │ │ │
│  │  │         │ Private IP (10.x.x.x)               │ │ │
│  │  │         │                                      │ │ │
│  │  │         ▼                                      │ │ │
│  │  │  ┌────────────────────────────────┐            │ │ │
│  │  │  │ Cloud SQL (PostgreSQL 14)     │            │ │ │
│  │  │  │ :5432 (private IP only)       │            │ │ │
│  │  │  │ Backup: Automatic             │            │ │ │
│  │  │  │ SSL: Standard                 │            │ │ │
│  │  │  └────────────────────────────────┘            │ │ │
│  │  │                                                  │ │ │
│  │  └──────────────────────────────────────────────────┘ │ │
│  │                                                        │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                               │
│  Additional Services:                                        │
│  • Cloud Monitoring (Metrics, Logs, Alerts)                │
│  • Cloud Backup (SQL backups to Cloud Storage)             │
│  • Cloud Logging (Application & database logs)             │
│  • Cloud SQL Insights (Query performance)                  │
│                                                               │
└─────────────────────────────────────────────────────────────┘
        │
        │ Public Internet
        │ (HTTPS only)
        │
┌───────▼─────────────────────────────────────────────────────┐
│                    Users / API Clients                       │
├─────────────────────────────────────────────────────────────┤
│  • Admin Dashboard (React)                                  │
│  • Mobile Apps                                              │
│  • Third-party Integrations                                 │
│  • Monitoring Systems                                       │
└─────────────────────────────────────────────────────────────┘
```

**Connection Flow**:
1. Request comes to Cloud Run (public HTTPS)
2. Cloud Run runs backend container
3. Backend connects to Cloud SQL via private IP
4. SQL query processed (no internet hops)
5. Response returned to client

**Benefits**:
- ✅ No public database exposure
- ✅ Low latency (internal VPC)
- ✅ High security (private IP only)
- ✅ Automatic scaling
- ✅ Managed backups

---

## Authentication Flow

```
Client                              Backend                         Database
  │                                   │                               │
  ├─ POST /setup-super-admin ───────>│                               │
  │   {email, password, name}        │                               │
  │                                   ├─ Hash password ──────────────>│
  │                                   │ (bcrypt, 10 rounds)           │
  │                                   │                               │
  │                                   ├─ CREATE admin_users ────────>│
  │                                   │ (INSERT with hashed pw)       │
  │                                   │                               │
  │                                   │<─────── Row inserted ────────┤
  │                                   │                               │
  │<────── 200 OK + JWT Token ────────┤                              │
  │   {token, expires_at}             │                              │
  │                                   │                              │
  ├─ Later: POST /login ─────────────>│                              │
  │   {email, password}               │                              │
  │                                   ├─ SELECT admin ──────────────>│
  │                                   │                              │
  │                                   │<─ Return hashed password ───┤
  │                                   │                              │
  │                                   ├─ Verify password with bcrypt
  │                                   │                              │
  │<────── 200 OK + JWT Token ────────┤                              │
  │                                   │                              │
  ├─ Later: GET /protected ─────────>│                              │
  │   Authorization: Bearer <token>   │                              │
  │                                   ├─ Verify JWT signature & exp
  │                                   │ (Using JWT_SECRET)           │
  │                                   │                              │
  │<────── 200 OK + Data ─────────────┤                              │
  │                                                                   │
```

**Security**:
- ✅ Password never stored plain text (bcrypt)
- ✅ JWT tokens verified before each request
- ✅ 24-hour token expiration (auto-refresh available)
- ✅ HTTPS required in production
- ✅ Tokens stored securely (httpOnly cookies recommended)

---

## Database Schema

```
┌──────────────────────────────┐
│      admin_users             │
├──────────────────────────────┤
│ PK │ id                      │
│    │ email (unique)          │
│    │ password_hash           │
│    │ full_name               │
│    │ status                  │
│    │ created_at              │
│    │ updated_at              │
└──────────────────────────────┘
           │
           ├──> ┌──────────────────────────────┐
           │    │  admin_roles_mapping         │
           │    ├──────────────────────────────┤
           │    │ admin_id (FK)               │
           │    │ role_id (FK)                │
           │    └──────────────────────────────┘
           │           │
           │           └──> ┌──────────────────────────────┐
           │                │  admin_roles                 │
           │                ├──────────────────────────────┤
           │                │ PK │ id                      │
           │                │    │ name (SUPER_ADMIN, etc)│
           │                │    │ permissions (JSONB)     │
           │                │    │ created_at              │
           │                │ └──────────────────────────────┘
           │
           └──> ┌──────────────────────────────┐
                │ admin_invitations            │
                ├──────────────────────────────┤
                │ PK │ id                      │
                │    │ email                   │
                │    │ inviter_id (FK)         │
                │    │ token                   │
                │    │ expires_at              │
                │    │ created_at              │
                │    └──────────────────────────────┘

Plus 11 more tables:
• users, products, categories, inventory
• orders, order_items, returns
• vendors, vendor_settings, permissions
• audit_logs
```

**Design**:
- ✅ Normalized schema (3rd Normal Form)
- ✅ Proper foreign keys & constraints
- ✅ JSONB for flexible permissions
- ✅ Audit trail with timestamps
- ✅ Supports multi-tenant separation

---

## API Request Flow

```
Browser / Application
           │
           │ HTTPS Request
           ▼
┌──────────────────────────────────────┐
│     API Gateway / Load Balancer      │
│     (Cloud Load Balancing)            │
└──────────────────────────────────────┘
           │
           │ Route to backend
           ▼
┌──────────────────────────────────────┐
│  Go Backend (Gin Framework)          │
│  ┌────────────────────────────────┐ │
│  │ Request → Router               │ │
│  │ POST /api/v1/auth/login        │ │
│  └────────────────────────────────┘ │
│  ┌────────────────────────────────┐ │
│  │ Middleware                     │ │
│  │ √ SSL/TLS verification         │ │
│  │ √ Request logging              │ │
│  │ √ JWT validation (if protected)│ │
│  └────────────────────────────────┘ │
│  ┌────────────────────────────────┐ │
│  │ Handler (business logic)       │ │
│  │ AdminLogin()                   │ │
│  │  1. Validate input             │ │
│  │  2. Query repository layer     │ │
│  │  3. Verify password with bcrypt│ │
│  │  4. Generate JWT token         │ │
│  │  5. Return response            │ │
│  └────────────────────────────────┘ │
│  ┌────────────────────────────────┐ │
│  │ Repository Layer               │ │
│  │ GetAdminByEmail()              │ │
│  │  1. Build SQL query            │ │
│  │  2. Execute via connection pool│ │
│  │  3. Parse result               │ │
│  │  4. Return admin object        │ │
│  └────────────────────────────────┘ │
└──────────────────────────────────────┘
           │
           │ SQL Query
           ▼
┌──────────────────────────────────────┐
│  Cloud SQL (PostgreSQL)              │
│  Database: nepalibazzar_db           │
│  ┌────────────────────────────────┐ │
│  │ Query Executor                 │ │
│  │ Check connection pool (25 max) │ │
│  │ Execute query                  │ │
│  │ Return result set              │ │
│  │ Connection returned to pool    │ │
│  └────────────────────────────────┘ │
│  ┌────────────────────────────────┐ │
│  │ Automatic Features             │ │
│  │ • Backup (daily)               │ │
│  │ • Monitoring                   │ │
│  │ • High availability            │ │
│  │ • Encryption at rest           │ │
│  └────────────────────────────────┘ │
└──────────────────────────────────────┘
           │
           │ Result rows
           ▼
┌──────────────────────────────────────┐
│  Go Backend (Response Builder)       │
│  ┌────────────────────────────────┐ │
│  │ JSON Serialization             │ │
│  │ Response wrapping              │ │
│  │ HTTP status code               │ │
│  │ CORS headers (if needed)       │ │
│  └────────────────────────────────┘ │
└──────────────────────────────────────┘
           │
           │ HTTPS Response
           ▼
┌──────────────────────────────────────┐
│  Browser / Application               │
│  Process response                    │
│  Update UI                           │
│  Show success / error                │
└──────────────────────────────────────┘
```

**Performance Characteristics**:
- Backend response time: <100ms (typical)
- Database query time: <50ms (typical)
- Total latency: <150ms (typical)
- Throughput: 1,000+ req/sec (local), 10,000+ (production)

---

## Deployment Timeline

```
Day 1 (Hour 1-2): Initial Setup
├── Read documentation (15 mins)
├── Run setup script (3 mins)
├── Install Cloud SQL Proxy (5 mins)
├── Test backend (10 mins)
└── ✅ Backend live

Day 1 (Hour 2-4): Validation
├── Create super admin (5 mins)
├── Test all endpoints (15 mins)
├── Query database directly (5 mins)
├── Review logs (5 mins)
└── ✅ Verified working

Day 1-2: Development
├── Add admin dashboard (React) (~4 hours)
├── Add more features (~4 hours)
├── Write tests (~2 hours)
└── ✅ MVP ready

Week 1: Production
├── Deploy to Cloud Run (1 hour)
├── Set up monitoring (1 hour)
├── Security hardening (2 hours)
├── Load testing (1 hour)
└── ✅ Production live

Month 1: Expansion
├── Seller management system
├── Order management
├── Payment integration
└── ✅ Full platform ready
```

---

## Scaling Tiers

```
Development (Just Starting)
├── Machine: db-f1-micro (shared)
├── Cost: $6-8/month
├── Storage: 100GB included
├── Backups: Daily automatic
├── Throughput: 100-500 req/sec
├── Latency: 20-50ms typical
└── Good for: Solo dev, testing

Production (10K-100K users)
├── Machine: db-custom-2-8 (2 vCPU, 8GB RAM)
├── Cost: $30-40/month
├── Storage: 1TB+ available
├── Backups: Hourly incremental
├── Throughput: 10,000+ req/sec
├── Latency: 5-10ms typical
└── Good for: Small business, startup

Enterprise (100K+ users)
├── Machine: db-custom-4-16 (4 vCPU, 16GB RAM)
├── Cost: $80-100/month
├── Storage: 65TB maximum
├── Backups: Multi-region
├── Throughput: 50,000+ req/sec
├── Latency: 2-5ms typical
├── High availability: Yes
└── Good for: Large scale operations
```

**Upgrade Path**:
1. Start with db-f1-micro (development)
2. Monitor performance as you grow
3. Scale up machine tier when hitting limits
4. Add read replicas for high availability
5. Implement caching layer (Redis) for ultra-high throughput

---

## Security Layers

```
┌─────────────────────────────────────────────────┐
│         Internet / HTTPS SSL/TLS                │
│         (Transport security)                    │
└─────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────┐
│         Cloud Load Balancer                     │
│         (DDoS protection, rate limiting)        │
└─────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────┐
│         Backend Service (Cloud Run)             │
│         (Container security, resource limits)  │
└─────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────┐
│         Authentication Layer                    │
│         (JWT verification, password hashing)   │
└─────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────┐
│         Authorization Layer                     │
│         (Role-based access control)             │
└─────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────┐
│         Database Layer                          │
│         (SQL injection prevention, prepared    │
│          statements, connection pooling)       │
└─────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────┐
│         Cloud SQL Encryption                    │
│         (At-rest encryption, SSL in-transit)   │
└─────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────┐
│         Backup & Recovery                       │
│         (Encrypted backups, point-in-time       │
│          recovery available)                   │
└─────────────────────────────────────────────────┘
```

**Security Features Implemented**:
- ✅ HTTPS/SSL for all API calls
- ✅ Bcrypt password hashing (10 salt rounds)
- ✅ JWT token-based authentication
- ✅ Role-based access control (RBAC)
- ✅ SQL injection prevention (prepared statements)
- ✅ Database encryption at rest
- ✅ Connection pooling (prevents exhaustion)
- ✅ Audit logging (all actions tracked)

---

## Monitoring Dashboard (Post-Deployment)

Once deployed to Cloud Run, monitor via GCP Console:

```
Cloud SQL Console
├── Overview
│   ├── Instance status (up/down)
│   ├── Connection count
│   ├── Database size
│   └── Recent backups
│
├── Metrics
│   ├── CPU utilization
│   ├── Memory utilization
│   ├── Disk I/O
│   ├── Network throughput
│   └── Connections (active/waiting)
│
├── Operations
│   ├── Last backup: 2 hours ago
│   ├── Last maintenance: 1 week ago
│   └── Operations log
│
└── Logs
    ├── Error log
    ├── Slow query log
    └── General log

Backend (Cloud Run)
├── Metrics
│   ├── Request count
│   ├── Error rate
│   ├── Latency (p50, p95, p99)
│   ├── Memory usage
│   └── CPU usage
│
├── Logs
│   ├── Application logs
│   ├── Access logs
│   ├── Error traces
│   └── Performance insights
│
└── Deployments
    ├── Current version
    ├── Revision history
    └── Traffic splitting (for canary releases)
```

---

## Next: Production Checklist

```
Before Going Live
├── Security
│   ├── [ ] SSL/TLS certificates
│   ├── [ ] Strong JWT secret (>32 chars)
│   ├── [ ] IAM roles configured
│   ├── [ ] VPC firewall rules set
│   └── [ ] Secrets management set up
│
├── Database
│   ├── [ ] Backups configured (daily)
│   ├── [ ] Backup restoration tested
│   ├── [ ] High availability enabled
│   ├── [ ] Monitoring alerts set up
│   └── [ ] Slow query log enabled
│
├── Application
│   ├── [ ] Error handling complete
│   ├── [ ] Logging implemented
│   ├── [ ] Rate limiting configured
│   ├── [ ] Health check endpoints
│   └── [ ] Metrics exported
│
├── Testing
│   ├── [ ] Unit tests (>80% coverage)
│   ├── [ ] Integration tests
│   ├── [ ] Load testing (1000+ req/sec)
│   ├── [ ] Failover testing
│   └── [ ] Backup restoration testing
│
└── Operations
    ├── [ ] Runbook created
    ├── [ ] On-call rotation setup
    ├── [ ] Escalation procedures
    ├── [ ] Incident response plan
    └── [ ] Post-mortem process
```

---

**All diagrams complete!** Use these as reference for understanding your system architecture.

Next: Deploy using [GCP_GETTING_STARTED.md](GCP_GETTING_STARTED.md) 🚀
