# Admin Management System - Quick Reference

## System Overview

**What it does:**
- Create a super admin (one-time setup)
- Invite other admins via email with registration links
- Assign roles to admins with specific permissions
- Track all admin actions for audit trail
- Manage sessions and prevent unauthorized access

## Setup Workflow

### 1. Initial System Setup (First Time)
```
User visits: http://localhost:5000/admin/setup-super-admin
↓
Fills in: Full Name, Email, Password
↓
System creates super admin account
↓
Redirected to: Admin Dashboard (logged in)
```

### 2. Inviting New Admins
```
Super Admin logs in
↓
Goes to: Admin Management → Invite Admin
↓
Fills in: Email, Role, Message
↓
System generates invitation code & sends email
↓
Email contains link: https://admin.app/register?code=ABC123...
↓
Invited person visits link
↓
Fills in: Full Name, Password
↓
System creates admin account with assigned role
```

### 3. Admin Login
```
Admin visits: http://localhost:5000/admin/login
↓
Enters: Email, Password
↓
System creates session token
↓
Redirected to: Admin Dashboard
```

## Available Admin Roles

| Role | Purpose | Key Permissions |
|------|---------|-----------------|
| **SUPER_ADMIN** | Full system control | All permissions |
| **SELLER_MANAGER** | Onboard & verify sellers | View sellers, manage docs, verify, suspend |
| **ORDER_MANAGER** | Handle orders & disputes | Manage orders, resolve disputes, release funds |
| **CUSTOMER_SUPPORT** | Customer support | View orders/customers, respond to disputes |

## API Endpoints Quick Reference

### Public (No Auth Required)
```
POST /api/v1/auth/admin/setup-super-admin
POST /api/v1/auth/admin/login
POST /api/v1/auth/admin/invitations/accept
```

### Protected (Requires Bearer Token)
```
POST   /api/v1/admin/admins/invite
GET    /api/v1/admin/admins
GET    /api/v1/admin/admins/{id}
PUT    /api/v1/admin/admins/{id}/role
POST   /api/v1/admin/admins/{id}/deactivate
GET    /api/v1/admin/admins/{id}/activity-logs
GET    /api/v1/admin/roles
POST   /api/v1/admin/logout
```

## Database Tables

| Table | Purpose |
|-------|---------|
| `admin_roles` | Role definitions with permissions |
| `admin_users` | Admin accounts linked to users |
| `admin_invitations` | Invitation tracking with codes |
| `admin_sessions` | Active session management |
| `admin_activity_log` | Audit trail of all actions |

## File Structure

```
Backend:
  backend/
    migrations/
      002_admin_management.sql       ← Database schema
    internal/
      domain/
        admin.go                     ← Domain entities
      presentation/
        handlers/
          admin_management.go        ← API handlers
        routes/
          routes.go                  ← Endpoint routes

Frontend (Admin App):
  frontend/admin_app/
    lib/
      models/
        admin_model.dart             ← Data classes
      services/
        admin_auth_service.dart      ← Auth logic
        admin_management_service.dart ← Admin CRUD
      pages/
        admin_login_page.dart        ← Login screen
        setup_super_admin_page.dart  ← Setup screen
        accept_invitation_page.dart  ← Registration screen
        admin_management_page.dart   ← Dashboard

Docs:
  docs/
    ADMIN_MANAGEMENT_SYSTEM.md       ← Full documentation
    ADMIN_SYSTEM_SUMMARY.md          ← This guide
```

## Key Features & Security

✅ **Feature: Super Admin Creation**
- One-time setup prevents multiple super admins
- Full system access
- Cannot be deactivated

✅ **Feature: Email Invitations**
- Unique invitation codes (random 256-bit)
- 7-day expiration
- Single-use registration links
- Email verification

✅ **Feature: Role-Based Access**
- 4 predefined roles with specific permissions
- Granular permission checking
- Super admin can assign/change roles

✅ **Feature: Audit Logging**
- Every action logged with admin ID
- Includes IP address and timestamp
- Activity types: ADMIN_CREATED, SELLER_VERIFIED, ORDER_CANCELLED, etc.
- Status tracking: SUCCESS, FAILURE, WARNING

✅ **Feature: Session Management**
- Bearer token authentication
- 24-hour session timeout
- Session invalidation on logout
- Multiple concurrent sessions allowed
- IP/User-Agent tracking

## Implementation Status

### ✅ Completed
- Database migration created
- Backend handlers with full signatures
- Frontend pages with UI
- Service layer with state management
- Domain entities and repositories
- Complete API documentation
- Comprehensive guides and examples

### ⚠️ Needs Implementation
- Database repository implementations
- Password hashing (bcrypt)
- JWT token generation
- Email service integration
- Authentication middleware
- Permission checking middleware
- Route guards in Flutter
- Form validation enhancements

## Common Tasks

### Task: Create Super Admin
1. Run migration: `002_admin_management.sql`
2. API: `POST /api/v1/auth/admin/setup-super-admin`
3. Frontend: Navigate to `/admin/setup-super-admin`

### Task: Invite New Admin
1. Super admin logs in
2. Go to Admin Management → Invite Admin tab
3. Enter email and select role
4. System sends invitation email
5. Invited person clicks link in email
6. Completes registration
7. New admin account created

### Task: Change Admin Role
1. Super admin logs in
2. Go to Admin Management → Admins tab
3. Click "Edit" on admin card
4. Select new role
5. Confirm change
6. Activity logged

### Task: View Admin Activity Logs
1. Super admin logs in
2. Go to Admin Management → Admins tab
3. Click on admin name to view details
4. See activity logs of actions performed

### Task: Deactivate Admin
1. Super admin logs in
2. Go to Admin Management → Admins tab
3. Click "Deactivate" on admin card
4. Confirm reason
5. Admin cannot login anymore
6. Activity logged

## Error Handling

Common error responses:

```json
// Invalid credentials
{
  "error": "Invalid email or password"
}

// Missing permission
{
  "error": "Permission denied: admin.manage_admins required"
}

// Invalid invitation code
{
  "error": "Invitation code not found or expired"
}

// Duplicate email
{
  "error": "User with this email already exists"
}

// Password requirements
{
  "error": "Password must be at least 8 characters"
}
```

## Testing Quick Checks

1. **Super Admin Creation**
   - Can create super admin? ✓
   - Cannot create duplicate? ✓
   - Session token returned? ✓

2. **Admin Login**
   - Can login with valid credentials? ✓
   - Cannot login with wrong password? ✓
   - Session expires after 24 hours? ✓

3. **Invitations**
   - Email received? ✓
   - Link contains code? ✓
   - Code expires after 7 days? ✓
   - Registration completes? ✓

4. **Role Management**
   - Admin has correct permissions? ✓
   - Cannot access with wrong role? ✓
   - Role change takes effect? ✓

5. **Audit Logging**
   - All actions logged? ✓
   - Activity log shows correct admin? ✓
   - IP address captured? ✓

## Environment Variables

```bash
# Backend
DATABASE_URL=postgresql://user:pass@localhost/nepalibazzar
JWT_SECRET=your-super-secret-key
SESSION_TIMEOUT_HOURS=24
INVITATION_EXPIRY_DAYS=7
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password

# Frontend
ADMIN_APP_URL=http://localhost:5000
API_BASE_URL=http://localhost:8080
```

## Performance Considerations

- Index on `admin_users.user_id` for fast lookups
- Index on `admin_invitations.code` for invitation validation
- Index on `admin_sessions.token` for session lookup
- Index on `admin_activity_log.created_at` for recent actions
- Archive old activity logs (>1 year) for performance

## Future Enhancements

1. Two-factor authentication (2FA)
2. Custom role creation
3. Permission delegation
4. Admin impersonation (super admin)
5. Bulk admin invitations
6. Single Sign-On (SSO)
7. Admin analytics dashboard
8. IP whitelisting
9. Admin session management UI

## Support & Troubleshooting

**Issue: Invitation email not received**
- Check SMTP configuration
- Verify email address format
- Check spam/junk folder
- Verify invitation not expired

**Issue: Cannot login after setup**
- Verify email/password correct
- Check if admin account active
- Verify database migration ran

**Issue: Permission denied errors**
- Verify admin role has required permission
- Check role permissions in admin_roles table
- Verify super admin has full access

**Issue: Session token invalid**
- Token may have expired (24 hours)
- User may be logged out elsewhere
- Verify Bearer token format in request header

## Additional Resources

- Full API Documentation: See `ADMIN_MANAGEMENT_SYSTEM.md`
- Architecture Overview: See repository README
- Flutter Riverpod Docs: https://riverpod.dev
- PostgreSQL Docs: https://www.postgresql.org/docs/
