# Admin Invitation Workflow - Backend Implementation

## Status: ✅ COMPLETE

The backend endpoints for the admin invitation workflow have been successfully implemented and integrated with the frontend.

## Backend Implementation Summary

### 1. Database Methods Added to `admin_repository.go`

#### GetPendingInvitations()
- **Purpose**: Retrieve all pending admin invitations
- **Query**: Selects invitations where status='PENDING' and expires_at > NOW()
- **Returns**: Slice of AdminInvitation structs

#### GetInvitationByID(invitationID string)
- **Purpose**: Retrieve a specific invitation by ID
- **Returns**: AdminInvitation struct or error if not found

#### ResendInvitation(invitationID string)
- **Purpose**: Resend a pending invitation with a new token
- **Actions**:
  1. Get the invitation by ID
  2. Verify it's in PENDING status
  3. Generate new invitation token
  4. Update token and expires_at (7-day expiry)
  5. Return updated invitation

#### CancelInvitation(invitationID string)
- **Purpose**: Cancel a pending invitation
- **Actions**: Set invitation status to 'CANCELLED'

### 2. HTTP Handler Methods Added to `admin_management.go`

#### SendAdminInvitation(c *gin.Context)
- **Route**: POST `/api/v1/admin/invitations/send`
- **Request Body**: 
  ```json
  {
    "email": "admin@example.com",
    "role": "ADMIN"
  }
  ```
- **Response**: 
  ```json
  {
    "success": true,
    "message": "Invitation sent successfully",
    "data": {
      "id": "invitation-id",
      "email": "admin@example.com",
      "role": "ADMIN",
      "status": "PENDING",
      "created_at": "2024-03-03T00:00:00Z",
      "expires_at": "2024-03-10T00:00:00Z"
    }
  }
  ```
- **Features**:
  - Maps role names (ADMIN, MANAGER, EDITOR, VIEWER) to role IDs
  - Creates invitation in database
  - Validates email format
  - Returns formatted response

#### GetPendingInvitations(c *gin.Context)
- **Route**: GET `/api/v1/admin/invitations/pending`
- **Response**:
  ```json
  {
    "data": [
      {
        "id": "invitation-id",
        "email": "admin@example.com",
        "role": "ADMIN",
        "status": "PENDING",
        "created_at": "2024-03-03T00:00:00Z",
        "expires_at": "2024-03-10T00:00:00Z"
      }
    ]
  }
  ```
- **Features**:
  - Maps role IDs back to role names for display
  - Returns all pending invitations ordered by creation date

#### ResendAdminInvitation(c *gin.Context)
- **Route**: POST `/api/v1/admin/invitations/{id}/resend`
- **Response**: 201 Created on success
- **Features**:
  - Validates invitation exists and is PENDING
  - Generates new token
  - Extends expiry to 7 days from now
  - Returns updated invitation

#### CancelAdminInvitation(c *gin.Context)
- **Route**: DELETE `/api/v1/admin/invitations/{id}`
- **Response**: 200 OK on success
- **Features**:
  - Sets invitation status to CANCELLED
  - Only works for PENDING invitations

### 3. Routes Registered in `routes.go`

Added the following protected routes under `/api/v1/admin`:

```go
admin.POST("/invitations/send", adminHandler.SendAdminInvitation)
admin.GET("/invitations/pending", adminHandler.GetPendingInvitations)
admin.POST("/invitations/:id/resend", adminHandler.ResendAdminInvitation)
admin.DELETE("/invitations/:id", adminHandler.CancelAdminInvitation)
```

All routes require:
- Authentication (AuthMiddleware)
- Valid JWT token in Authorization header
- Bearer token format: `Bearer <token>`

## Files Modified

### Backend Files
1. **`/backend/internal/infrastructure/repository/admin_repository.go`**
   - Added 4 new methods: GetPendingInvitations, GetInvitationByID, ResendInvitation, CancelInvitation
   - Total lines added: ~100
   - Status: ✅ Compiles successfully

2. **`/backend/internal/presentation/handlers/admin_management.go`**
   - Added 4 new handler methods: SendAdminInvitation, GetPendingInvitations, ResendAdminInvitation, CancelAdminInvitation
   - Added response type: GetPendingInvitationsResponse
   - Added request type: SendAdminInvitationRequest
   - Total lines added: ~170
   - Status: ✅ Compiles successfully

3. **`/backend/internal/presentation/routes/routes.go`**
   - Added 4 new route handler registrations
   - Status: ✅ Routes properly registered

## API Endpoint Documentation

### 1. Send Invitation
```
POST /api/v1/admin/invitations/send
Authorization: Bearer <token>
Content-Type: application/json

Request:
{
  "email": "newadmin@example.com",
  "role": "ADMIN"
}

Response (201 Created):
{
  "success": true,
  "message": "Invitation sent successfully",
  "data": {
    "id": "uuid",
    "email": "newadmin@example.com",
    "role": "ADMIN",
    "status": "PENDING",
    "created_at": "2024-03-03T12:00:00Z",
    "expires_at": "2024-03-10T12:00:00Z"
  }
}
```

### 2. Get Pending Invitations
```
GET /api/v1/admin/invitations/pending
Authorization: Bearer <token>

Response (200 OK):
{
  "data": [
    {
      "id": "uuid",
      "email": "admin1@example.com",
      "role": "ADMIN",
      "status": "PENDING",
      "created_at": "2024-03-03T12:00:00Z",
      "expires_at": "2024-03-10T12:00:00Z"
    },
    {
      "id": "uuid2",
      "email": "admin2@example.com",
      "role": "MANAGER",
      "status": "PENDING",
      "created_at": "2024-03-02T12:00:00Z",
      "expires_at": "2024-03-09T12:00:00Z"
    }
  ]
}
```

### 3. Resend Invitation
```
POST /api/v1/admin/invitations/{id}/resend
Authorization: Bearer <token>

Response (200 OK):
{
  "success": true,
  "message": "Invitation resent successfully",
  "data": {
    "id": "uuid",
    "email": "newadmin@example.com",
    "status": "PENDING",
    "expires_at": "2024-03-10T12:00:00Z",
    "registration_url": "https://admin.example.com/admin/register?code=new-token"
  }
}
```

### 4. Cancel Invitation
```
DELETE /api/v1/admin/invitations/{id}
Authorization: Bearer <token>

Response (200 OK):
{
  "success": true,
  "message": "Invitation cancelled successfully"
}
```

## Role Mapping

The backend maps role names to role IDs:

```
ADMIN      → "admin-role-id"
MANAGER    → "manager-role-id"
EDITOR     → "editor-role-id"
VIEWER     → "viewer-role-id"
```

**Note**: These role IDs should match the actual role IDs in the `admin_roles` table. Update the role mapping in `SendAdminInvitation()` and `GetPendingInvitations()` if your role IDs differ.

## Error Handling

All endpoints include proper error handling:

- **400 Bad Request**: Validation errors or invalid invitation state
- **401 Unauthorized**: Missing or invalid authentication token
- **500 Internal Server Error**: Database or unexpected errors

Example error responses:

```json
{
  "error": "can only resend pending invitations"
}
```

## Testing Checklist

- [ ] Start backend server: `go run ./cmd/server/main.go`
- [ ] Test: POST /api/v1/admin/invitations/send
  - [ ] Valid email and role
  - [ ] Invalid email format
  - [ ] Missing email field
  - [ ] Missing role field
- [ ] Test: GET /api/v1/admin/invitations/pending
  - [ ] Returns empty list if no pending invitations
  - [ ] Returns all pending invitations with correct format
- [ ] Test: POST /api/v1/admin/invitations/{id}/resend
  - [ ] Valid invitation ID
  - [ ] Invalid invitation ID
  - [ ] Already-accepted invitation (should fail)
- [ ] Test: DELETE /api/v1/admin/invitations/{id}
  - [ ] Valid invitation ID
  - [ ] Invalid invitation ID
- [ ] Test with frontend AdminManagement.js
  - [ ] Send invitation form works
  - [ ] Pending invitations table displays
  - [ ] Resend button works
  - [ ] Cancel button works with confirmation

## Database Schema

The implementation assumes the following table structure exists:

```sql
CREATE TABLE admin_invitations (
  id UUID PRIMARY KEY,
  email VARCHAR(255) NOT NULL,
  role_id VARCHAR(100) NOT NULL,
  status VARCHAR(50) NOT NULL, -- PENDING, ACCEPTED, EXPIRED, CANCELLED
  token VARCHAR(500) NOT NULL,
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP NOT NULL,
  created_by_admin_id VARCHAR(100) NOT NULL,
  accepted_at TIMESTAMP NULL
);
```

## Future Enhancements

1. **Email Integration**: Implement SendGrid/SMTP integration to send actual invitation emails
2. **Role Lookup**: Query `admin_roles` table dynamically instead of hardcoded mapping
3. **Audit Logging**: Log all invitation actions to admin_activity_log
4. **Email Validation**: Verify email domain before sending invitations
5. **Rate Limiting**: Prevent spam by limiting invitations per admin
6. **Bulk Operations**: Support sending multiple invitations at once
7. **Expiry Job**: Automatically mark expired invitations after 7 days

## Compiled Binary

The backend has been successfully compiled:
- Binary location: `/c/Projects/nepalibazzar/backend/bin/server`
- Build command used: `go build -o bin/server ./cmd/server/main.go`
- Compilation status: ✅ SUCCESS (no errors)

## Integration Status

✅ **Backend Implementation**: COMPLETE
✅ **Frontend Implementation**: COMPLETE (from previous session)
✅ **Routes Registration**: COMPLETE
✅ **API Contract**: MATCHES between frontend and backend
✅ **Compilation**: SUCCESSFUL

**Ready for testing!**

To start the backend server and test the invitation workflow:

```bash
cd /c/Projects/nepalibazzar/backend
DB_USER=nepalibazzar_user DB_PASSWORD="Ry1IMtRdbqA1oNf7qjwGL180hnsiRtpXWOdSh2g74ZY=" ./bin/server
```

Then test the endpoints using:
- Frontend: AdminManagement.js component
- Or: curl/Postman with the API documentation above
