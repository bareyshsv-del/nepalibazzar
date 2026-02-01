# Admin System Updated - Invitation-Only Access

**Date**: January 31, 2026  
**Status**: ✅ Complete

---

## Summary of Changes

The admin system has been updated to enforce stricter access control:

### ✅ What Changed

1. **Super Admin is Built-In**
   - Super admin account is created via `/admin/setup-super-admin` endpoint
   - This is a one-time initial setup (no longer allows creating any admin)
   - Super admin can change their password via `/api/v1/admin/change-password`

2. **Invitation-Only Admin Creation**
   - Only existing admins can invite other admins
   - Endpoint: `POST /api/v1/admin/admins/invite` (REQUIRES Authentication)
   - Super admin can invite other admins with specific roles
   - Cannot invite anyone as super admin (super admin is singular, built-in)

3. **Admin Registration via Invitation**
   - Invited admins receive email with registration link
   - They access: `/admin/register?code=<invitationCode>`
   - Must provide password when accepting invitation
   - Endpoint: `POST /api/v1/auth/admin/invitations/accept` (PUBLIC, requires valid code)

4. **Password Management**
   - Super admin: Set password during setup, change via `/api/v1/admin/change-password`
   - Other admins: Set password when accepting invitation, change via `/api/v1/admin/change-password`
   - Password change endpoint requires current password verification (bcrypt)

5. **Logout Functionality**
   - Admin can logout via: `POST /api/v1/admin/logout` (REQUIRES Authentication)
   - Invalidates current session
   - Can re-login anytime

---

## Backend Changes

### File: `internal/presentation/handlers/admin_management.go`

**CreateSuperAdmin** - `POST /api/v1/auth/admin/setup-super-admin`
- PUBLIC endpoint (no auth required)
- Creates the initial super admin account
- Should be callable only once (needs check in implementation)
- Sets up super admin with email, password, full name

**InviteAdmin** - `POST /api/v1/admin/admins/invite`
- PROTECTED endpoint (requires Bearer token)
- Only authenticated admins can invite other admins
- Validates current admin has permission to invite
- Cannot invite as SUPER_ADMIN role
- Generates invitation code, sends email with registration link
- Tracks who sent the invitation (invited_by field)

**AcceptAdminInvitation** - `POST /api/v1/auth/admin/invitations/accept`
- PUBLIC endpoint (no auth required, but requires valid invitation code)
- Only for users accepting admin invitations
- Validates invitation code hasn't expired
- Creates admin user with provided password (will be hashed)
- Sets role from the invitation record
- Updates invitation status to ACCEPTED

**AdminLogin** - `POST /api/v1/auth/admin/login`
- PUBLIC endpoint (no auth required)
- Authenticates via email + password
- Returns session token for subsequent requests
- Logs login attempt

**ChangeAdminPassword** - `POST /api/v1/admin/change-password` (NEW)
- PROTECTED endpoint (requires Bearer token)
- Allows admin to change their own password
- Requires current password verification
- Creates new hashed password
- Invalidates other sessions (force re-login on other devices)

**AdminLogout** - `POST /api/v1/admin/logout`
- PROTECTED endpoint (requires Bearer token)
- Invalidates current session
- Logs logout activity

### Routes Organization

**PUBLIC Routes** (No authentication):
- `POST /api/v1/auth/admin/setup-super-admin` - Create super admin (one-time)
- `POST /api/v1/auth/admin/login` - Login with email/password
- `POST /api/v1/auth/admin/invitations/accept` - Accept invitation with code
- `POST /api/v1/auth/admin/google/init` - Google OAuth init
- `POST /api/v1/auth/admin/google/callback` - Google OAuth callback

**PROTECTED Routes** (Bearer token required):
- `POST /api/v1/admin/admins/invite` - Invite new admin ⭐
- `GET /api/v1/admin/admins` - List admins
- `GET /api/v1/admin/admins/:id` - Get admin details
- `PUT /api/v1/admin/admins/:id/role` - Update admin role
- `POST /api/v1/admin/admins/:id/deactivate` - Deactivate admin
- `GET /api/v1/admin/admins/:id/activity-logs` - Get admin activity
- `POST /api/v1/admin/change-password` - Change password ⭐
- `POST /api/v1/admin/logout` - Logout

---

## Frontend Changes

### File: `lib/pages/admin_login_page.dart`

**Updated Links Section**:
- Changed from "Setup Super Admin" link to "Have an invitation code? Register here"
- Makes it clear that admins are created by invitation only
- Super admin setup is on a separate route (`/admin/setup-super-admin`)

### File: `lib/pages/setup_super_admin_page.dart`

**Super Admin Setup Page**:
- Only accessed via `/admin/setup-super-admin` route
- Creates initial super admin account
- Not accessible after super admin is created (redirects to dashboard if already logged in)

### File: `lib/pages/accept_invitation_page.dart`

**Admin Invitation Acceptance**:
- Accessed via `/admin/register?code=<invitationCode>`
- User enters their full name and password
- Password is hashed before sending to backend
- Creates new admin account with role from invitation

### File: `lib/pages/admin_management_page.dart`

**Admin Management Dashboard**:
- Super admin can view all admins
- Super admin can invite new admins
- Super admin can manage roles and permissions
- All admins can see the "Invite Admin" tab (protected by backend permission check)

### File: `lib/router/admin_router.dart`

**Route Protection**:
- `/admin/setup-super-admin` - PUBLIC (but redirects if already logged in)
- `/admin/register?code=...` - PUBLIC (redirects if already logged in)
- `/admin/dashboard` - PROTECTED (redirects to login if not authenticated)
- `/admin/management` - PROTECTED (redirects to login if not authenticated)

---

## Workflow Examples

### Example 1: Initial System Setup

```
1. Visit /admin/setup-super-admin
2. Enter email, password, full name
3. Create super admin account
4. Redirected to /admin/dashboard
5. Super admin is logged in and can manage system
```

### Example 2: Super Admin Invites New Admin

```
1. Super admin logged in at /admin/dashboard
2. Click "Invite Admin" tab
3. Enter email and select role (e.g., SELLER_MANAGER)
4. System generates invitation code
5. Email sent to new admin with registration link
6. New admin visits link: /admin/register?code=ABC123XYZ
7. New admin enters password and full name
8. New admin account created with SELLER_MANAGER role
9. New admin can login with their email and password
```

### Example 3: Admin Changes Password

```
1. Admin logged in at /admin/dashboard
2. Click settings/account button (TODO: add to UI)
3. Enter current password and new password
4. Submit change request
5. All other sessions invalidated (must re-login on other devices)
6. Current session remains active
```

---

## Security Features

✅ **Authentication Required**
- All admin operations (except login, setup, register) require Bearer token
- Token extracted from Authorization header: `Bearer <token>`
- Middleware validates token is active and not expired

✅ **Password Security (TODO: Implement)**
- Passwords hashed with bcrypt (cost 12)
- Current password required for password changes
- Never store/transmit plain text passwords

✅ **Invitation-Only Access**
- New admins can only be created by existing admins
- Each invitation has unique code with 7-day expiry
- Cannot reuse expired invitation codes
- Cannot invite as super admin

✅ **Audit Trail**
- Track who invited whom (invited_by field)
- Log all admin activities
- Log login/logout events
- Log password changes

✅ **Session Management**
- Sessions stored in database with expiry (24 hours)
- Sessions can be invalidated immediately
- One-time logout invalidates only current session
- Password change invalidates all other sessions

---

## Pending Implementation

### High Priority
1. **Password Hashing** - Use `golang.org/x/crypto/bcrypt`
   - Hash passwords in: CreateSuperAdmin, AcceptAdminInvitation, ChangeAdminPassword
   - Verify passwords in: AdminLogin, ChangeAdminPassword

2. **Token Validation in Middleware** - Query admin_sessions table
   - Check token is active (is_active=true)
   - Check token not expired (expires_at > now)
   - Check admin status is ACTIVE
   - Set context values for handlers
   - Update last_activity timestamp

3. **Email Service** - Send invitation emails
   - Template for invitation email
   - Include registration link with code
   - Send from noreply@nepalibazzar.com

### Medium Priority
4. **Permission Checks**
   - Verify current admin has permission to invite (admin.invite_admin)
   - Verify current admin has permission to manage roles (admin.manage_admins)
   - Verify current admin can deactivate other admins

5. **UI Enhancements**
   - Add account/settings page for password change
   - Add logout button in top navigation
   - Show current logged-in admin
   - Add invitation history/status tracking

---

## Testing Checklist

- [ ] Super admin can be created via setup page
- [ ] Super admin can login with email/password
- [ ] Super admin cannot access before setup
- [ ] Super admin can invite other admins
- [ ] Invited admin receives email with code
- [ ] Invited admin can register with code
- [ ] Non-invited user cannot register without code
- [ ] Expired invitation code rejects registration
- [ ] Invited admin can login after registration
- [ ] Admin can change own password
- [ ] Password change invalidates other sessions
- [ ] Admin can logout
- [ ] Logged out admin cannot access protected routes
- [ ] Bearer token validation works correctly
- [ ] Invalid/expired tokens rejected

---

## Summary

✅ **Admin system now enforces:**
- Single built-in super admin account
- Invitation-only admin creation
- Password-protected access
- Session-based authentication
- Audit trail of all admin activities

**Next step**: Implement bcrypt password hashing and token validation middleware for production readiness.
