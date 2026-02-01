# Super Admin & Admin Management System - Implementation Guide

## Overview

This document describes the implementation of a comprehensive super admin and admin management system for Nepali Bazzar with the following features:

1. **Super Admin Creation** - Initial setup of system super admin with username and password
2. **Admin Invitations** - Super admin can invite new admins via email with registration links
3. **Role-Based Access Control** - Admins assigned to predefined or custom roles
4. **Admin Activity Logging** - Track all admin actions for audit purposes
5. **Session Management** - Secure admin sessions with token-based authentication

## Database Schema

### New Tables Created

#### `admin_roles`
- `id` (UUID): Unique identifier
- `name` (VARCHAR): Role name (e.g., SUPER_ADMIN, SELLER_MANAGER)
- `description` (TEXT): Role description
- `permissions` (JSONB): Array of permission strings
- `is_system_role` (BOOLEAN): Whether this is a predefined system role
- `is_active` (BOOLEAN): Whether the role is active

**Default System Roles:**
- **SUPER_ADMIN**: Full system access
  - `admin.manage_admins`
  - `admin.manage_roles`
  - `admin.view_audit_logs`
  - `admin.system_settings`
  - All other permissions

- **SELLER_MANAGER**: Manages seller onboarding and verification
  - `seller.view`
  - `seller.manage_onboarding`
  - `seller.verify_documents`
  - `seller.suspend`
  - `seller.view_payouts`

- **ORDER_MANAGER**: Manages orders, disputes, and escrow
  - `order.view`
  - `order.manage_disputes`
  - `order.manage_escrow`
  - `order.release_funds`
  - `order.cancel`

- **CUSTOMER_SUPPORT**: Customer support and inquiries
  - `customer.view`
  - `order.view`
  - `dispute.view`
  - `dispute.respond`

#### `admin_users`
- `id` (UUID): Unique identifier
- `user_id` (UUID): Reference to users table
- `role_id` (UUID): Reference to admin_roles table
- `is_super_admin` (BOOLEAN): Whether this is the super admin
- `is_active` (BOOLEAN): Whether the admin is active
- `invited_by_admin_id` (UUID): Who invited this admin
- `status` (VARCHAR): PENDING_REGISTRATION, ACTIVE, SUSPENDED, DEACTIVATED
- `last_login_at` (TIMESTAMP): Last login time

#### `admin_invitations`
- `id` (UUID): Unique identifier
- `email` (VARCHAR): Email of invited person
- `role_id` (UUID): Role being assigned
- `invitation_code` (VARCHAR): Unique code for registration link
- `invited_by_admin_id` (UUID): Who sent the invitation
- `status` (VARCHAR): PENDING, ACCEPTED, EXPIRED, CANCELLED
- `expires_at` (TIMESTAMP): When invitation expires (default 7 days)
- `accepted_at` (TIMESTAMP): When accepted

#### `admin_sessions`
- `id` (UUID): Unique identifier
- `admin_user_id` (UUID): Reference to admin_users
- `session_token` (VARCHAR): Auth token for API requests
- `ip_address` (VARCHAR): IP address of session
- `user_agent` (TEXT): Browser/client info
- `is_active` (BOOLEAN): Whether session is still valid
- `last_activity` (TIMESTAMP): Last activity timestamp

#### `admin_activity_log`
- `id` (UUID): Unique identifier
- `admin_user_id` (UUID): Which admin performed the action
- `activity_type` (VARCHAR): Type of activity (e.g., ADMIN_CREATED, SELLER_VERIFIED)
- `resource_type` (VARCHAR): Type of resource affected (e.g., seller, order)
- `resource_id` (UUID): ID of affected resource
- `description` (TEXT): Human-readable description
- `details` (JSONB): Additional details about the action
- `ip_address` (VARCHAR): IP address of action
- `status` (VARCHAR): SUCCESS, FAILURE, WARNING

## Backend API Endpoints

### Authentication Endpoints (Public)

#### Setup Super Admin (One-time)
```
POST /api/v1/auth/admin/setup-super-admin
Content-Type: application/json

{
  "email": "superadmin@example.com",
  "password": "SecurePassword123!",
  "full_name": "System Administrator"
}

Response:
{
  "session_token": "base64-encoded-token",
  "admin_user_id": "uuid",
  "user_id": "uuid",
  "email": "superadmin@example.com",
  "full_name": "System Administrator",
  "role": "SUPER_ADMIN",
  "permissions": [...],
  "is_super_admin": true,
  "expires_at": "2026-01-31T12:00:00Z"
}
```

#### Admin Login
```
POST /api/v1/auth/admin/login
Content-Type: application/json

{
  "email": "admin@example.com",
  "password": "Password123!"
}

Response:
{
  "session_token": "base64-encoded-token",
  "admin_user_id": "uuid",
  "user_id": "uuid",
  "email": "admin@example.com",
  "full_name": "Admin Name",
  "role": "SELLER_MANAGER",
  "permissions": ["seller.view", "seller.manage_onboarding", ...],
  "is_super_admin": false,
  "expires_at": "2026-01-31T12:00:00Z"
}
```

#### Accept Admin Invitation
```
POST /api/v1/auth/admin/invitations/accept
Content-Type: application/json

{
  "invitation_code": "unique-code-from-email",
  "password": "NewPassword123!",
  "full_name": "Admin Name"
}

Response:
{
  "session_token": "base64-encoded-token",
  "admin_user_id": "uuid",
  ...
}
```

### Admin Management Endpoints (Protected)

All protected endpoints require `Authorization: Bearer <session_token>` header.

#### Invite New Admin
```
POST /api/v1/admin/admins/invite
Authorization: Bearer <token>
Content-Type: application/json

{
  "email": "newadmin@example.com",
  "role_id": "role-uuid",
  "message": "Optional welcome message"
}

Response:
{
  "id": "invitation-uuid",
  "email": "newadmin@example.com",
  "role": {...},
  "status": "PENDING",
  "expires_at": "2026-02-06T12:00:00Z",
  "created_at": "2026-01-30T12:00:00Z"
}
```

#### List All Admins
```
GET /api/v1/admin/admins?limit=50&offset=0
Authorization: Bearer <token>

Response:
{
  "admins": [
    {
      "id": "admin-uuid",
      "email": "admin@example.com",
      "full_name": "Admin Name",
      "role": {...},
      "is_super_admin": false,
      "status": "ACTIVE",
      "last_login_at": "2026-01-30T10:00:00Z",
      "created_at": "2026-01-15T12:00:00Z"
    },
    ...
  ],
  "total": 5
}
```

#### Get Admin Details
```
GET /api/v1/admin/admins/{admin_id}
Authorization: Bearer <token>

Response:
{
  "id": "admin-uuid",
  "email": "admin@example.com",
  "full_name": "Admin Name",
  "role": {...},
  "is_super_admin": false,
  "status": "ACTIVE",
  "last_login_at": "2026-01-30T10:00:00Z",
  "created_at": "2026-01-15T12:00:00Z"
}
```

#### Update Admin Role
```
PUT /api/v1/admin/admins/{admin_id}/role
Authorization: Bearer <token>
Content-Type: application/json

{
  "role_id": "new-role-uuid"
}

Response:
{
  "id": "admin-uuid",
  "role": {
    "id": "new-role-uuid",
    "name": "ORDER_MANAGER",
    ...
  },
  ...
}
```

#### Deactivate Admin
```
POST /api/v1/admin/admins/{admin_id}/deactivate
Authorization: Bearer <token>
Content-Type: application/json

{
  "reason": "User no longer needs admin access"
}

Response:
{
  "message": "Admin deactivated successfully"
}
```

#### Get Admin Activity Logs
```
GET /api/v1/admin/admins/{admin_id}/activity-logs?limit=50&offset=0
Authorization: Bearer <token>

Response:
{
  "logs": [
    {
      "id": "log-uuid",
      "activity_type": "SELLER_VERIFIED",
      "resource_type": "seller",
      "resource_id": "seller-uuid",
      "description": "Verified seller documents",
      "status": "SUCCESS",
      "created_at": "2026-01-30T10:00:00Z"
    },
    ...
  ],
  "total": 25
}
```

#### Get Admin Roles
```
GET /api/v1/admin/roles
Authorization: Bearer <token>

Response:
{
  "roles": [
    {
      "id": "role-uuid",
      "name": "SELLER_MANAGER",
      "description": "Manages seller onboarding and verification",
      "permissions": ["seller.view", "seller.manage_onboarding", ...],
      "is_system_role": true,
      "is_active": true
    },
    ...
  ]
}
```

#### Admin Logout
```
POST /api/v1/admin/logout
Authorization: Bearer <token>

Response:
{
  "message": "Logged out successfully"
}
```

## Frontend Implementation

### Admin App Pages

#### 1. **Setup Super Admin Page** (`setup_super_admin_page.dart`)
- One-time setup page for creating initial super admin
- Fields: Full Name, Email, Password, Confirm Password
- Password requirements: minimum 8 characters
- Redirects to dashboard on success
- Link to login if super admin already exists

#### 2. **Admin Login Page** (`admin_login_page.dart`)
- Standard login for all admins
- Fields: Email, Password
- Session token stored locally
- Redirects to dashboard on success

#### 3. **Accept Admin Invitation Page** (`accept_invitation_page.dart`)
- Accessed via `/?code=<invitation_code>` URL
- Allows invited person to set their password and full name
- Validates invitation code and expiry
- Creates admin account on successful registration

#### 4. **Admin Management Dashboard** (`admin_management_page.dart`)
- Tabbed interface with 3 tabs:
  1. **Admins Tab**: List all admins, view details, edit roles, deactivate
  2. **Invite Admin Tab**: Form to invite new admin with role selection
  3. **Roles Tab**: View all available roles and their permissions
- Admin cards showing name, email, role, status, last login
- Action buttons for editing and deactivation

### Services

#### **AdminAuthService** (`admin_auth_service.dart`)
- Handles authentication operations
- Methods:
  - `createSuperAdmin()`: One-time super admin creation
  - `login()`: Admin login
  - `acceptInvitation()`: Accept invitation with code
  - `logout()`: Logout and invalidate session
  - `getCurrentSession()`: Get current session data
  - `getSessionToken()`: Get auth token
  - `isLoggedIn()`: Check if logged in

#### **AdminManagementService** (`admin_management_service.dart`)
- Handles admin management operations
- Methods:
  - `getAdminRoles()`: Get all roles
  - `inviteAdmin()`: Invite new admin
  - `listAdmins()`: Get list of all admins
  - `getAdminDetails()`: Get specific admin details
  - `updateAdminRole()`: Change admin role
  - `deactivateAdmin()`: Deactivate admin account
  - `getAdminActivityLogs()`: Get audit logs

### Models

#### **AdminModel** (`admin_model.dart`)
- `AdminRole`: Role with permissions
- `AdminUser`: Admin account data
- `AdminInvitation`: Invitation record
- `AdminSession`: Active session data
- `AdminActivityLog`: Activity log entry
- Request/Response DTOs for all operations

## Security Features

1. **Password Requirements**
   - Minimum 8 characters
   - Should enforce strong password rules (uppercase, lowercase, numbers, symbols)

2. **Session Management**
   - Token-based authentication (Bearer tokens)
   - Session expiry (default 24 hours)
   - Session invalidation on logout
   - IP and User-Agent tracking for additional security

3. **Invitation Security**
   - Unique invitation codes (cryptographically random)
   - 7-day expiration
   - Single-use codes
   - Email verification

4. **Audit Logging**
   - All admin actions logged
   - Includes IP address and timestamp
   - Tracks resource changes with before/after states

5. **Permission-Based Access Control**
   - All protected endpoints verify permissions
   - Role-based action authorization
   - Super admin cannot be deactivated

## Implementation Checklist

### Backend
- [ ] Run migration `002_admin_management.sql`
- [ ] Update user authentication middleware to check admin permissions
- [ ] Implement actual database operations in repositories
- [ ] Add email service for sending invitations
- [ ] Implement password hashing (bcrypt or similar)
- [ ] Add JWT or session token generation
- [ ] Implement permission checking middleware
- [ ] Add rate limiting for auth endpoints
- [ ] Add input validation and sanitization

### Frontend (Admin App)
- [ ] Update pubspec.yaml with required dependencies (freezed, dio, etc.)
- [ ] Update main.dart router to include new routes
- [ ] Implement routing:
  - `/admin/setup-super-admin` → SetupSuperAdminPage
  - `/admin/login` → AdminLoginPage
  - `/admin/register?code=<code>` → AcceptAdminInvitationPage
  - `/admin/dashboard` → Dashboard (with admin mgmt)
  - `/admin/management` → AdminManagementPage
- [ ] Add authentication middleware/guards
- [ ] Implement session persistence across app restarts
- [ ] Add proper error handling and user feedback
- [ ] Implement JWT/token refresh logic
- [ ] Add loading states and animations
- [ ] Implement proper form validation

### Testing
- [ ] Test super admin creation
- [ ] Test admin login/logout
- [ ] Test invitation flow
- [ ] Test role-based access control
- [ ] Test activity logging
- [ ] Test session expiry
- [ ] Test permission enforcement

## Usage Example

### 1. Initial Setup
1. Navigate to `/admin/setup-super-admin`
2. Enter email, password, and full name
3. Submit form
4. System creates super admin account and logs in
5. Redirected to admin dashboard

### 2. Inviting New Admin
1. Super admin logs in
2. Navigate to Admin Management → Invite Admin tab
3. Enter email of person to invite
4. Select role (e.g., SELLER_MANAGER)
5. Add optional welcome message
6. System sends email with invitation link
7. Invited person clicks link → Registration page
8. Invited person completes registration
9. New admin account created with assigned role

### 3. Managing Admins
1. Navigate to Admin Management → Admins tab
2. View all admin accounts with details
3. For each admin:
   - View details (email, role, status, last login)
   - Edit role if needed
   - Deactivate if no longer needed
   - View activity logs

### 4. Role-Based Control
- Each admin page/action checks user permissions
- Only admins with specific permissions can access certain features
- Activity logged for audit trail

## Future Enhancements

1. **Custom Roles**: Allow super admin to create custom roles with specific permissions
2. **Two-Factor Authentication**: Add 2FA for admin accounts
3. **Admin Groups**: Group admins and assign permissions to groups
4. **Delegation**: Allow admins to temporarily delegate permissions
5. **Admin Analytics**: Dashboard showing admin activity trends
6. **Bulk Invitations**: Invite multiple admins at once
7. **Admin Impersonation**: Super admin ability to view system as another admin
8. **Single Sign-On (SSO)**: Integration with corporate SSO providers

## Environment Variables

```env
# Backend
DATABASE_URL=postgresql://user:password@localhost/nepalibazzar
JWT_SECRET=your-secret-key
SESSION_TIMEOUT_HOURS=24
INVITATION_EXPIRY_DAYS=7

# Frontend
ADMIN_APP_URL=https://admin.nepalibazzar.com
API_BASE_URL=https://api.nepalibazzar.com
```

## References

- JWT Authentication: https://jwt.io/
- Role-Based Access Control: https://en.wikipedia.org/wiki/Role-based_access_control
- OWASP Admin Security: https://owasp.org/www-community/attacks/Admin_Privileged_Access
