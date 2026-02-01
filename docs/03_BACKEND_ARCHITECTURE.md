# Nepali Bazzar - Backend Architecture

## Architecture Overview

### Technology Stack
- **Language**: Go 1.21+ (chosen for: high performance, concurrency, simple deployment to Cloud Run)
- **Framework**: Gin-gonic (HTTP routing, middleware)
- **Database**: Google Cloud SQL (PostgreSQL 15+)
- **Cache**: Google Cloud Memorystore (Redis)
- **File Storage**: Google Cloud Storage
- **Auth**: JWT + Firebase Auth (optional)
- **Logging**: Cloud Logging
- **Monitoring**: Cloud Monitoring + Trace

### Deployment Architecture

```
┌─────────────────────────────────────────────────────────────┐
│              Google Cloud Load Balancer                     │
│                (SSL/TLS Termination)                        │
└────────────────────┬────────────────────────────────────────┘
                     │
        ┌────────────┴────────────┐
        │                         │
┌───────▼─────────┐      ┌────────▼──────────┐
│  Cloud Run      │      │  Cloud Run        │
│  (Instance 1)   │      │  (Instance N)     │
│  Port 8080      │      │  Port 8080        │
└────────┬────────┘      └─────────┬─────────┘
         │                         │
         └────────────┬────────────┘
                      │
    ┌─────────────────┼─────────────────┐
    │                 │                 │
┌───▼────────┐  ┌────▼──────┐  ┌─────▼──────┐
│  Cloud SQL │  │  Memorystore│  │ Cloud     │
│ (PostgreSQL)   │  (Redis)  │  │ Storage   │
└────────────┘  └───────────┘  └───────────┘
```

## Application Layering

### 1. Domain Layer (`internal/domain`)
Pure business logic, independent of frameworks.

**Files**:
- `user.go` - User entity and value objects
- `seller.go` - Seller entity, onboarding state machine
- `product.go` - Product aggregate
- `custom_request.go` - Custom request + sealed bid logic
- `order.go` - Order aggregate, escrow state
- `payout_ledger.go` - Financial tracking
- `errors.go` - Domain-specific errors

**Key Responsibilities**:
- Define entities, value objects, aggregates
- Implement business rules (e.g., seller milestone rules)
- Provide interfaces for repositories

### 2. Application Layer (`internal/application`)
Use cases and orchestration.

**Structure**:
```
application/
├── commands/
│   ├── register_user.go
│   ├── create_product.go
│   ├── submit_custom_request.go
│   ├── submit_bid.go
│   ├── accept_bid.go
│   ├── create_order.go
│   ├── approve_seller_document.go
│   ├── release_payout.go
│   └── curate_seller_profile.go
├── queries/
│   ├── get_products.go
│   ├── get_custom_requests.go
│   ├── get_seller_onboarding_status.go
│   ├── get_order.go
│   ├── list_admin_sellers.go
│   └── get_audit_logs.go
└── dto/
    ├── seller_dto.go
    ├── product_dto.go
    ├── order_dto.go
    └── ...
```

**Key Responsibilities**:
- Orchestrate domain objects
- Transaction management
- Call infrastructure services
- Implement RBAC rules

### 3. Infrastructure Layer (`internal/infrastructure`)
External service adapters.

**Files**:
- `postgres.go` - Cloud SQL connection pool
- `redis.go` - Cache setup
- `cloud_storage.go` - File upload/download
- `jwt_service.go` - Token generation/validation
- `firebase_auth.go` - Optional Google identity
- `mail_service.go` - Email notifications
- `stripe_integration.go` - Payment processing

**Repositories**:
```
infrastructure/repositories/
├── user_repository.go
├── seller_repository.go
├── product_repository.go
├── custom_request_repository.go
├── bid_repository.go
├── order_repository.go
├── admin_action_repository.go
└── ...
```

### 4. Presentation Layer (`internal/presentation`)
HTTP handlers and middleware.

**Structure**:
```
presentation/
├── handlers/
│   ├── auth_handler.go
│   ├── seller_handler.go
│   ├── product_handler.go
│   ├── custom_request_handler.go
│   ├── order_handler.go
│   ├── admin_handler.go
│   └── ...
├── middleware/
│   ├── auth_middleware.go
│   ├── rbac_middleware.go
│   ├── error_handler.go
│   ├── request_logger.go
│   ├── rate_limiter.go
│   └── request_validator.go
└── routes.go
```

### 5. Server Entrypoint (`cmd/server`)
- `main.go` - Application bootstrap
- `config.go` - Configuration from env vars

## Authentication & RBAC

### JWT Structure

```json
{
  "sub": "user_id_uuid",
  "email": "user@example.com",
  "role": "CONSUMER|SELLER|ADMIN",
  "seller_id": "uuid_or_null",
  "onboarding_status": "IN_PROGRESS|PROVISIONALLY_APPROVED|FULLY_VERIFIED",
  "iat": 1684000000,
  "exp": 1684003600,
  "aud": "nepalibazzar-yorleek"
}
```

### RBAC Middleware

Implements role-based access control per endpoint:

```go
// Example usage in routes
router.POST("/sellers/profile", 
  authMiddleware, 
  rbacMiddleware([]Role{SELLER}),
  sellerHandler.UpdateProfile)

router.POST("/admin/sellers/:id/approve",
  authMiddleware,
  rbacMiddleware([]Role{ADMIN}),
  adminHandler.ApproveSellerOnboarding)
```

## Error Handling

Structured error responses with error codes:

```go
type APIError struct {
  Code    string      `json:"code"`
  Message string      `json:"message"`
  Details interface{} `json:"details,omitempty"`
}

type ErrorCode string

const (
  ErrInvalidRequest       ErrorCode = "INVALID_REQUEST"
  ErrUnauthorized         ErrorCode = "UNAUTHORIZED"
  ErrForbidden            ErrorCode = "FORBIDDEN"
  ErrNotFound             ErrorCode = "NOT_FOUND"
  ErrConflict             ErrorCode = "CONFLICT"
  ErrInternalServerError  ErrorCode = "INTERNAL_SERVER_ERROR"
  
  // Domain errors
  ErrSellerNotEligible    ErrorCode = "SELLER_NOT_ELIGIBLE"
  ErrBidExpired           ErrorCode = "BID_EXPIRED"
  ErrInsufficientFunds    ErrorCode = "INSUFFICIENT_FUNDS"
)
```

## Data Access Patterns

### Repository Pattern
All database access via repositories implementing domain interfaces.

```go
type UserRepository interface {
  SaveUser(ctx context.Context, user *domain.User) error
  GetUserByID(ctx context.Context, id string) (*domain.User, error)
  GetUserByEmail(ctx context.Context, email string) (*domain.User, error)
}

type SellerRepository interface {
  SaveSeller(ctx context.Context, seller *domain.Seller) error
  GetSellerByID(ctx context.Context, id string) (*domain.Seller, error)
  ListSellersByMilestone(ctx context.Context, milestone int) ([]*domain.Seller, error)
  ListSellersByStatus(ctx context.Context, status string) ([]*domain.Seller, error)
}
```

### Caching Strategy
- **TTL Caching**: 
  - Product listings (5 min)
  - Seller profiles (10 min)
  - User sessions (1 hr)
  
- **Cache Invalidation**:
  - On write operations (product edit, profile update)
  - On milestone changes
  - Time-based expiry for non-critical data

## Transaction Management

### Seller Onboarding Transaction

```
BEGIN TRANSACTION
  1. Save seller profile
  2. Update milestone timestamp
  3. Log admin action
  4. Invalidate cache
COMMIT
```

### Order & Escrow Creation

```
BEGIN TRANSACTION
  1. Create order
  2. Create escrow account (HELD status)
  3. Update inventory
  4. Log transaction
  5. Invalidate cache
COMMIT
```

### Payout Release

```
BEGIN TRANSACTION
  1. Verify escrow locked amount
  2. Create payout ledger entry
  3. Update escrow status (RELEASED)
  4. Log admin action
  5. Queue payout job
COMMIT
```

## API Versioning

- Base URL: `https://api.nepalibazzar-yorleek.com/v1`
- Backwards compatibility maintained within major version
- Deprecation warning headers on legacy endpoints

## Deployment Strategy

### Docker Image
```dockerfile
FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY . .
RUN go build -o server ./cmd/server

FROM alpine:latest
RUN apk --no-cache add ca-certificates
WORKDIR /root/
COPY --from=builder /app/server .
EXPOSE 8080
CMD ["./server"]
```

### Cloud Run Configuration
- Memory: 512 MB baseline, auto-scale for high load
- CPU: 1 vCPU, allow unauthenticated invocations (with API auth check)
- Concurrency: 80 connections per instance
- Timeout: 60 seconds per request
- Environment variables from Cloud Secret Manager

### Database Migrations
- Location: `migrations/` folder
- Format: Sequential numbered SQL files (`001_initial_schema.sql`, etc.)
- Tool: golang-migrate or custom Go migration runner
- Run before service restart

## Monitoring & Logging

### Structured Logging
All logs in JSON format with:
- Timestamp
- Log level (DEBUG, INFO, WARN, ERROR)
- Request ID
- User ID (if authenticated)
- Endpoint
- Duration
- Status code
- Error details

### Key Metrics
- Request latency (p50, p95, p99)
- Error rates by endpoint
- Database query duration
- Cache hit rate
- Seller onboarding conversion rate
- Payment success rate
- Order fulfillment duration

### Alerts
- Error rate > 5% (last 5 min)
- P99 latency > 2 sec
- Database connection pool exhaustion
- Cloud Storage quota exceeded
- Payment processing failures

## Security Considerations

1. **Password Security**: bcrypt with cost factor 12
2. **API Keys**: Stored as hashed values in Cloud Secret Manager
3. **HTTPS Only**: Enforce SSL/TLS on all endpoints
4. **CSRF Protection**: SameSite cookies, CORS headers
5. **Input Validation**: All inputs validated and sanitized
6. **SQL Injection Prevention**: Prepared statements via ORM
7. **Rate Limiting**: Per-user and global limits
8. **Admin Audit Trail**: All sensitive actions logged immutably
9. **Escrow Security**: Funds never directly accessible, requires admin release
10. **File Upload Security**: 
    - Validate MIME types
    - Scan for malware (ClamAV integration)
    - Store in separate signed URLs
    - Automatic expiry

## Scaling Considerations

### Horizontal Scaling
- Stateless Cloud Run instances
- Database connection pooling (via PgBouncer)
- Redis cache for distributed session management

### Database Optimization
- Partitioning large tables by created_at or user_id
- Indexes on frequently queried columns
- Connection pooling to prevent exhaustion

### File Uploads
- Direct upload to Cloud Storage from client
- Backend only handles metadata
- Signed URLs for download

---

## File Structure Summary

```
backend/
├── cmd/
│   └── server/
│       ├── main.go
│       └── config.go
├── internal/
│   ├── domain/
│   │   ├── user.go
│   │   ├── seller.go
│   │   ├── product.go
│   │   ├── custom_request.go
│   │   ├── bid.go
│   │   ├── order.go
│   │   ├── escrow.go
│   │   ├── payout_ledger.go
│   │   ├── admin_action.go
│   │   └── errors.go
│   ├── application/
│   │   ├── commands/
│   │   ├── queries/
│   │   └── dto/
│   ├── infrastructure/
│   │   ├── repositories/
│   │   ├── postgres.go
│   │   ├── redis.go
│   │   ├── cloud_storage.go
│   │   ├── jwt_service.go
│   │   └── email_service.go
│   └── presentation/
│       ├── handlers/
│       ├── middleware/
│       └── routes.go
├── migrations/
│   ├── 001_initial_schema.sql
│   ├── 002_add_indexes.sql
│   └── ...
├── go.mod
├── go.sum
└── Dockerfile
```

This architecture ensures:
✓ Clear separation of concerns
✓ Testability (domain and application layers don't depend on frameworks)
✓ Maintainability (easy to understand flow)
✓ Scalability (stateless, cacheable)
✓ Security (RBAC at middleware, audit trails)
✓ Production-readiness (proper error handling, monitoring, logging)
