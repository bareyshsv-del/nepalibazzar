# Admin Authentication Implementation Guide

## ✅ Completed: Backend Foundation

The following components have been successfully implemented:

### 1. **Database Infrastructure** (`internal/infrastructure/database/db.go`)
- Database connection initialization with connection pooling (25 max, 5 idle)
- Automatic migration runner that executes SQL files in order
- Support for PostgreSQL connection via env vars or defaults:
  - `DATABASE_URL` or individual components: `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`, `DB_NAME`
  - Default: `postgres://postgres:postgres@localhost:5432/nepalibazzar_db`

### 2. **Authentication Utilities** (`internal/infrastructure/auth/auth.go`)
- **Password Security**: bcrypt hashing with default cost
- **JWT Tokens**: 24-hour admin tokens with claims (AdminID, Email, Role, Permissions)
- **Invitation Tokens**: 7-day temporary tokens for admin invitations
- **JWT Secret**: Loaded from `JWT_SECRET` env var (fallback: dev-secret-key for development)

### 3. **Admin Repository** (`internal/infrastructure/repository/admin_repository.go`)
- **AdminUser** struct with fields: ID, UserID, Email, FullName, PasswordHash, RoleID, RoleName, Permissions, Status, CreatedAt, UpdatedAt
- **AdminRole** struct with permissions (JSONB in DB)
- **AdminInvitation** struct with invitation tokens

**Key Methods**:
- `CreateSuperAdmin(email, password, fullName)` - One-time super admin setup (transactional)
- `GetAdminByEmail(email)` - Retrieve admin with role/permissions
- `GetAdminByID(adminID)` - Retrieve admin by ID
- `UpdateLastLogin(adminID)` - Update login timestamp
- `CreateAdminInvitation(email, roleID, createdByAdminID)` - Create invitation with token
- `AcceptInvitation(token, password, fullName)` - Register via invitation (transactional)
- `ListAllAdmins(limit, offset)` - Paginated admin list

### 4. **Admin Management Handlers** (`internal/presentation/handlers/admin_management.go`)

**Public Endpoints**:
- `POST /api/v1/auth/admin/setup-super-admin` - Create initial super admin
- `POST /api/v1/auth/admin/login` - Admin login with email/password
- `POST /api/v1/auth/admin/invitations/accept` - Accept invitation with token

**Protected Endpoints** (require valid JWT):
- `POST /api/v1/admin/invitations/invite` - Invite new admin

**Request/Response Structures**:
```go
// CreateSuperAdminRequest
{
  "email": "admin@example.com",
  "password": "SecurePassword123",
  "full_name": "Admin User"
}

// AdminLoginRequest
{
  "email": "admin@example.com",
  "password": "SecurePassword123"
}

// AdminLoginResponse
{
  "session_token": "eyJhbGc...",
  "admin_user_id": "uuid",
  "user_id": "uuid",
  "email": "admin@example.com",
  "full_name": "Admin User",
  "role": "SUPER_ADMIN",
  "permissions": ["create_admin", "manage_settings", ...],
  "is_super_admin": true,
  "expires_at": "2026-01-17T20:40:00Z"
}

// AcceptAdminInvitationRequest
{
  "invitation_code": "eyJhbGc...",
  "password": "NewPassword123",
  "full_name": "New Admin"
}
```

### 5. **JWT Middleware** (`internal/presentation/routes/routes.go`)
- Validates Bearer token from Authorization header
- Extracts and verifies JWT claims
- Sets context values: `admin_user_id`, `admin_email`, `admin_role`, `admin_permissions`

### 6. **Main Server Initialization** (`cmd/server/main.go`)
- Database initialization before any operations
- Migration execution
- JWT secret initialization
- Proper error handling and logging

---

## 🔧 NEXT STEPS: PostgreSQL Setup

### Option A: Docker (Recommended for development)

```bash
# Run PostgreSQL in Docker
docker run -d \
  --name nepalibazzar-postgres \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=nepalibazzar_db \
  -p 5432:5432 \
  -v postgres_data:/var/lib/postgresql/data \
  postgres:14-alpine

# Create volume if needed
docker volume create postgres_data

# Verify connection
docker exec -it nepalibazzar-postgres psql -U postgres -d nepalibazzar_db -c "SELECT 1"
```

### Option B: Local PostgreSQL Installation

**Windows:**
1. Download PostgreSQL 14+ from www.postgresql.org
2. Install with default user `postgres` and password `postgres`
3. Create database:
   ```sql
   createdb -U postgres nepalibazzar_db
   ```

**macOS (Homebrew):**
```bash
brew install postgresql
brew services start postgresql
createdb nepalibazzar_db
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get install postgresql postgresql-contrib
sudo -u postgres createdb nepalibazzar_db
```

### Environment Configuration

Create `.env` file in the backend root:
```env
# Database
DB_USER=postgres
DB_PASSWORD=postgres
DB_HOST=localhost
DB_PORT=5432
DB_NAME=nepalibazzar_db

# Authentication
JWT_SECRET=your-super-secret-key-min-32-chars-for-production

# Server
PORT=8080
```

Alternatively, use single connection string:
```env
DATABASE_URL=postgres://postgres:postgres@localhost:5432/nepalibazzar_db
```

---

## 🚀 Testing the Admin Auth Flow

### 1. **Start the Server**

```bash
cd backend
go run cmd/server/main.go
```

**Expected Output:**
```
Working directory set to: /path/to/backend
Initializing database...
✓ Database connected: nepalibazzar_db
✓ Migrations executed successfully
✓ Tables created: admin_roles, admin_users, admin_invitations, ...
Initializing repositories...
Server starting on :8080
```

### 2. **Create Super Admin** (One-time setup)

```bash
curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "AdminPassword123!",
    "full_name": "System Administrator"
  }'
```

**Success Response** (201 Created):
```json
{
  "success": true,
  "data": {
    "admin_id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "admin@nepalibazzar.com",
    "role": "SUPER_ADMIN",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_at": "2026-01-18T20:45:00Z",
    "created_at": "2026-01-17T20:45:00Z"
  }
}
```

**Save the token** - you'll need it for protecting endpoints.

### 3. **Test Admin Login**

```bash
curl -X POST http://localhost:8080/api/v1/auth/admin/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@nepalibazzar.com",
    "password": "AdminPassword123!"
  }'
```

**Success Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "admin_id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "admin@nepalibazzar.com",
    "full_name": "System Administrator",
    "role": "SUPER_ADMIN",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_at": "2026-01-18T20:50:00Z"
  }
}
```

### 4. **Invite a New Admin**

```bash
ADMIN_TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

curl -X POST http://localhost:8080/api/v1/admin/invitations/invite \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -d '{
    "email": "new-admin@nepalibazzar.com",
    "role_id": "..."
  }'
```

**Success Response** (201 Created):
```json
{
  "success": true,
  "message": "Admin invitation sent successfully",
  "data": {
    "invitation_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "email": "new-admin@nepalibazzar.com",
    "expires_at": "2026-01-24T20:50:00Z",
    "registration_url": "http://localhost:3000/admin/register?code=eyJhbGc..."
  }
}
```

### 5. **Accept Invitation** (New admin completes registration)

```bash
INVITATION_TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

curl -X POST http://localhost:8080/api/v1/auth/admin/invitations/accept \
  -H "Content-Type: application/json" \
  -d '{
    "invitation_code": "'$INVITATION_TOKEN'",
    "password": "NewAdminPassword123!",
    "full_name": "New Admin User"
  }'
```

**Success Response** (201 Created):
```json
{
  "success": true,
  "message": "Admin registration completed successfully",
  "data": {
    "admin_id": "550e8400-e29b-41d4-a716-446655440001",
    "email": "new-admin@nepalibazzar.com",
    "full_name": "New Admin User",
    "role": "ADMIN",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_at": "2026-01-18T20:55:00Z",
    "created_at": "2026-01-17T20:55:00Z"
  }
}
```

### 6. **Call Protected Endpoint** (Verify JWT middleware)

```bash
ADMIN_TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

curl -X GET http://localhost:8080/api/v1/admin/admins \
  -H "Authorization: Bearer $ADMIN_TOKEN"
```

**Success Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "admins": [
      {
        "admin_id": "550e8400-e29b-41d4-a716-446655440000",
        "email": "admin@nepalibazzar.com",
        "full_name": "System Administrator",
        "role": "SUPER_ADMIN",
        "created_at": "2026-01-17T20:45:00Z"
      },
      ...
    ],
    "total": 2,
    "page": 1,
    "page_size": 10
  }
}
```

---

## 🔐 Security Checklist

- [ ] JWT_SECRET set to >32 character random string in production
- [ ] Database user has limited permissions (not postgres super user)
- [ ] HTTPS enforced in production
- [ ] password field never logged or stored in plaintext
- [ ] Invitation tokens expire after 7 days
- [ ] Admin tokens expire after 24 hours
- [ ] Rate limiting on login endpoint (TODO: implement)
- [ ] Two-factor authentication (TODO: Phase 2)
- [ ] Password complexity validation (TODO: Phase 2)

---

## 📋 Remaining Implementation Tasks

### Phase 1 - In Progress:
- [x] Database schema & migrations
- [x] Admin user CRUD operations
- [x] Password hashing & JWT tokens
- [x] Admin authentication endpoints
- [x] JWT middleware
- [ ] PostgreSQL setup (user action required)
- [ ] End-to-end testing
- [ ] Initial seed data for roles

### Phase 2 - Planned:
- [ ] Email notifications for invitations (SendGrid)
- [ ] Two-factor authentication (2FA/TOTP)
- [ ] Admin activity logging
- [ ] Role-based access control (RBAC) enforcement
- [ ] Password reset flow
- [ ] Session management & logout
- [ ] Admin dashboard (UI - React frontend)

---

## 📝 Architecture Summary

```
Frontend Requests
       ↓
[Gin HTTP Router]
       ↓
[AuthMiddleware] ← Validates Bearer token, extracts claims
       ↓
[Admin Handlers] ← CreateSuperAdmin, AdminLogin, InviteAdmin, etc.
       ↓
[Admin Repository] ← Database CRUD operations
       ↓
[PostgreSQL Database] ← Persisted admin users, roles, invitations
```

**Key Improvements**:
1. **Security**: Passwords hashed with bcrypt, tokens are JWTs
2. **Scalability**: Transaction support for atomic operations
3. **Auditability**: Created/Updated timestamps, invited_by tracking
4. **Flexibility**: Admin roles with customizable permissions (JSONB)
5. **User Experience**: Invitation-based registration flow

---

## 🆘 Troubleshooting

**Issue**: `database connection failed`
- **Solution**: Check DATABASE_URL or individual DB_* env vars, ensure PostgreSQL is running

**Issue**: `JWT secret not initialized`
- **Solution**: Ensure `auth.Init()` is called in main.go before handlers are used

**Issue**: `invitation not found or expired`
- **Solution**: Check invitation timestamp hasn't exceeded 7 days

**Issue**: `missing required field in request`
- **Solution**: Verify JSON payload matches request struct binding tags (required fields)

**Issue**: `password does not match`
- **Solution**: Ensure password is hashed before database insert (repository handles this)

---

## 📞 Support

For integration issues or clarifications:
1. Verify all environment variables are set
2. Check server logs for detailed error messages
3. Review migration files in `backend/migrations/` for schema
4. Test with provided curl examples

---

**Status**: ✅ Ready for PostgreSQL setup and testing

**Next milestone**: Backend ready + admin can login
