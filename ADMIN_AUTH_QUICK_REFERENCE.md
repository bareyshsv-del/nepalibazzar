# Admin Authentication - Quick Reference

## 🚀 Quick Start: 5-Minute Setup

### 1. Database Setup (2 min)
```bash
# Option A: Docker
docker run -d --name nb-pg -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=nepalibazzar_db -p 5432:5432 postgres:14

# Option B: Local PostgreSQL
# Install from postgresql.org, then:
createdb nepalibazzar_db
```

### 2. Configure Environment (1 min)
```bash
cd backend

# Create .env file
cat > .env << EOF
DB_USER=postgres
DB_PASSWORD=postgres
DB_HOST=localhost
DB_PORT=5432
DB_NAME=nepalibazzar_db
JWT_SECRET=dev-secret-key-change-in-production
PORT=8080
EOF
```

### 3. Run Server (1 min)
```bash
go run cmd/server/main.go
```

### 4. Create & Login (1 min)
```bash
# Create super admin
curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@nb.com","password":"Pass123!","full_name":"Admin"}'

# Login
curl -X POST http://localhost:8080/api/v1/auth/admin/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@nb.com","password":"Pass123!"}'
```

---

## 📡 API Endpoints

### Public Authentication

#### 1. Create Super Admin (Setup Only)
```
POST /api/v1/auth/admin/setup-super-admin
Content-Type: application/json

{
  "email": string,           // Admin email
  "password": string,        // Min 8 chars
  "full_name": string        // Display name
}

Response 201:
{
  "success": true,
  "data": {
    "admin_id": "uuid",
    "email": "string",
    "role": "SUPER_ADMIN",
    "token": "jwt-token",
    "expires_at": "iso8601",
    "created_at": "iso8601"
  }
}

Errors:
- 400: Validation failed / Super admin already exists
- 500: Database error
```

#### 2. Admin Login
```
POST /api/v1/auth/admin/login
Content-Type: application/json

{
  "email": string,           // Admin email
  "password": string         // Plain password
}

Response 200:
{
  "success": true,
  "data": {
    "admin_id": "uuid",
    "user_id": "uuid",
    "email": "string",
    "full_name": "string",
    "role": "SUPER_ADMIN|SELLER_MANAGER|ORDER_MANAGER|CUSTOMER_SUPPORT",
    "token": "jwt-token",
    "permissions": ["admin.create", ...],
    "is_super_admin": boolean,
    "expires_at": "iso8601"
  }
}

Errors:
- 401: Invalid email or password
- 500: Database error
```

#### 3. Accept Invitation
```
POST /api/v1/auth/admin/invitations/accept
Content-Type: application/json

{
  "invitation_code": string,  // JWT invitation token
  "password": string,         // New password (min 8 chars)
  "full_name": string         // Display name
}

Response 201:
{
  "success": true,
  "message": "Admin registration completed successfully",
  "data": {
    "admin_id": "uuid",
    "email": "string",
    "full_name": "string",
    "role": "string",
    "token": "jwt-token",
    "expires_at": "iso8601",
    "created_at": "iso8601"
  }
}

Errors:
- 400: Invalid/expired invitation
- 500: Database error
```

### Protected Endpoints (Require JWT)

#### 4. Invite New Admin
```
POST /api/v1/admin/invitations/invite
Authorization: Bearer {jwt-token}
Content-Type: application/json

{
  "email": string,           // New admin email
  "role_id": string,         // UUID of role (get from admin_roles table)
  "message": string          // Optional custom message
}

Response 201:
{
  "success": true,
  "message": "Admin invitation sent successfully",
  "data": {
    "invitation_token": "jwt-token",
    "email": "string",
    "expires_at": "iso8601",
    "registration_url": "https://admin.app/register?code=..."
  }
}

Errors:
- 400: Email already exists / Invalid role
- 401: Unauthorized (missing/invalid token)
- 403: Permission denied
- 500: Database error
```

---

## 🔑 JWT Token Usage

### Structure
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhZG1pbl9pZCI6IiIsImVtYWlsIjoiIiwicm9sZSI6IiIsInBlcm1pc3Npb25zIjpbXSwiZXhwIjo0NTQ1NjA3Mzc3fQ.fXc...
```

### Claims Inside (Decoded)
```json
{
  "admin_id": "550e8400-e29b-41d4-a716-446655440000",
  "email": "admin@nepalibazzar.com",
  "role": "SUPER_ADMIN",
  "permissions": [
    "admin.manage_admins",
    "admin.manage_roles",
    "admin.manage_sellers",
    "admin.view_audit_logs"
  ],
  "exp": 1705698577,    // Unix timestamp (24 hours from issue)
  "iat": 1705612177,    // Unix timestamp (when issued)
  "nbf": 1705612177,    // Unix timestamp (not before)
  "sub": "550e8400-..."  // Subject (admin ID)
}
```

### How to Use
```bash
# Save token to variable
TOKEN="eyJhbGc..."

# Use in requests
curl -X GET http://localhost:8080/api/v1/admin/admins \
  -H "Authorization: Bearer $TOKEN"

# Check token validity
curl http://localhost:8080/api/v1/admin/admins \
  -H "Authorization: Bearer invalid-token"
# Returns: 401 Unauthorized
```

### Token Expiry
- **Duration**: 24 hours from creation
- **Refresh**: Not implemented yet (user must login again)
- **Implicit Logout**: Token becomes invalid after 24 hours

---

## 🔐 Database Roles & Permissions

### Available Roles
```sql
SELECT id, name, description, permissions FROM admin_roles;
```

| Role | Permissions | Use Case |
|------|-------------|----------|
| SUPER_ADMIN | All permissions | System admin, full access |
| SELLER_MANAGER | seller.view, seller.manage_onboarding, seller.verify_documents, seller.suspend, seller.view_payouts | Onboard & verify sellers |
| ORDER_MANAGER | order.view, order.manage_disputes, order.manage_escrow, order.release_funds, order.cancel | Handle orders & disputes |
| CUSTOMER_SUPPORT | customer.view, order.view, dispute.view, dispute.respond | Support inquiries |

### Get Role UUIDs (for invitations)
```bash
psql -U postgres -h localhost -d nepalibazzar_db

SELECT id, name FROM admin_roles;
```

---

## 🧪 Test Scenarios

### Scenario 1: Create & Login Admin
```bash
# Create super admin
curl -X POST http://localhost:8080/api/v1/auth/admin/setup-super-admin \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@test.com",
    "password": "TestPass123!",
    "full_name": "Test Admin"
  }' | jq '.data.token' -r > token.txt

# Login with same credentials
TOKEN=$(cat token.txt)
curl -X POST http://localhost:8080/api/v1/auth/admin/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@test.com",
    "password": "TestPass123!"
  }' | jq '.data'
```

### Scenario 2: Invite & Register New Admin
```bash
# Get SELLER_MANAGER role ID
ROLE_ID=$(psql -U postgres -h localhost -d nepalibazzar_db \
  -tAc "SELECT id FROM admin_roles WHERE name='SELLER_MANAGER'")

# Invite new admin
INVITE_RESPONSE=$(curl -s -X POST http://localhost:8080/api/v1/admin/invitations/invite \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "email": "newadmin@test.com",
    "role_id": "'$ROLE_ID'"
  }')

# Extract invitation token
INV_TOKEN=$(echo $INVITE_RESPONSE | jq '.data.invitation_token' -r)

# New admin accepts invitation
curl -X POST http://localhost:8080/api/v1/auth/admin/invitations/accept \
  -H "Content-Type: application/json" \
  -d '{
    "invitation_code": "'$INV_TOKEN'",
    "password": "NewAdminPass123!",
    "full_name": "New Admin"
  }' | jq '.data'
```

### Scenario 3: Call Protected Endpoint
```bash
# Get list of all admins
curl -X GET http://localhost:8080/api/v1/admin/admins \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" | jq '.data.admins'
```

---

## 📊 Database Queries Reference

### View Admin Users
```sql
SELECT au.id, u.email, au.role_id, ar.name as role_name, au.status, au.created_at
FROM admin_users au
JOIN users u ON au.user_id = u.id
LEFT JOIN admin_roles ar ON au.role_id = ar.id
WHERE au.status != 'DEACTIVATED';
```

### View Pending Invitations
```sql
SELECT id, email, role_id, status, expires_at, created_at
FROM admin_invitations
WHERE status = 'PENDING' AND expires_at > NOW();
```

### Check User Creation
```sql
SELECT id, email, role, status, created_at
FROM users
WHERE role = 'ADMIN';
```

### View Admin Roles & Permissions
```sql
SELECT id, name, description, permissions, is_system_role, is_active
FROM admin_roles;
```

---

## 🔧 Code Examples

### Go - Call API from Backend
```go
import (
    "bytes"
    "encoding/json"
    "net/http"
)

// Login admin
credentials := map[string]string{
    "email": "admin@test.com",
    "password": "TestPass123!",
}

body, _ := json.Marshal(credentials)
resp, _ := http.Post("http://localhost:8080/api/v1/auth/admin/login",
    "application/json", bytes.NewBuffer(body))

var result map[string]interface{}
json.NewDecoder(resp.Body).Decode(&result)

token := result["data"].(map[string]interface{})["token"].(string)
```

### JavaScript - Call API from Frontend
```javascript
// Login admin
const response = await fetch('/api/v1/auth/admin/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
        email: 'admin@test.com',
        password: 'TestPass123!'
    })
});

const data = await response.json();
const token = data.data.token;

// Save token
localStorage.setItem('admin_token', token);

// Use token in subsequent requests
const response2 = await fetch('/api/v1/admin/admins', {
    headers: {
        'Authorization': `Bearer ${token}`
    }
});
```

### React - Login Hook
```jsx
import { useState } from 'react';

export function useAdminAuth() {
    const [token, setToken] = useState(localStorage.getItem('admin_token'));

    const login = async (email, password) => {
        const res = await fetch('/api/v1/auth/admin/login', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ email, password })
        });

        if (res.ok) {
            const data = await res.json();
            setToken(data.data.token);
            localStorage.setItem('admin_token', data.data.token);
            return data.data;
        }
        throw new Error('Login failed');
    };

    return { token, login };
}
```

---

## 📈 Performance Notes

- **Password Hashing**: ~100ms per hash (bcrypt default cost)
- **JWT Token Creation**: <5ms per token
- **Database Query**: <10ms per query on indexed fields
- **Connection Pool**: 25 max connections, 5 idle connections
- **Token Expiry**: Checked in real-time (no background cleanup)

---

## 🔒 Security Reminders

✅ **Do This**:
- Always use HTTPS in production
- Set JWT_SECRET to >32 random characters
- Update admin passwords regularly
- Monitor admin_activity_log for suspicious activity
- Use invitation tokens for new admin registration
- Expire tokens after 24 hours
- Use bcrypt for all passwords

❌ **Don't Do This**:
- Log JWT tokens or passwords
- Store plaintext passwords
- Use hardcoded secrets in code
- Allow password in query parameters
- Disable CORS without careful consideration
- Expose admin endpoints publicly
- Share JWT tokens between users
- Skip permission validation

---

## 📞 Support

1. Check server logs: `go run cmd/server/main.go` shows detailed errors
2. Test database: `psql -U postgres -h localhost -d nepalibazzar_db`
3. Decode JWT: Use https://jwt.io
4. Check migrations: `backend/migrations/` folder
5. Review code: See ADMIN_AUTH_IMPLEMENTATION_GUIDE.md for detailed docs

---

**Status**: ✅ Production-Ready (for MVP phase)
**Last Updated**: 2026-02-16
**Endpoints**: 4 API endpoints fully functional
