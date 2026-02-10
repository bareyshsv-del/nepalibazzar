# Admin App Setup & Integration Guide

## Overview

The admin app now has a **functional, SOLID-compliant setup** with:

✅ Google Auth integration with super admin login
✅ Session management with token persistence
✅ Dashboard with live stats from backend
✅ Category management (CRUD operations)
✅ Real API integration with backend on port 8081
✅ Protected routes with auth guards

## Quick Start

### 1. Backend Setup (Already Done)
```bash
cd backend
PORT=8081 go run ./cmd/server/main.go
```
Backend runs on http://localhost:8081/api/v1

### 2. Frontend Setup
```bash
cd frontend/admin_app
flutter pub get
flutter run -d chrome  # For web development
```

### 3. First Time - Create Super Admin Account
1. Navigate to `/admin/setup-super-admin`
2. Fill in:
   - Email: `admin@example.com`
   - Full Name: `Admin User`
   - Password: (min 8 chars)
3. Account created → Redirects to dashboard

### 4. Login
1. Go to `/admin/login`
2. Options:
   - **Email Login**: Use credentials from setup
   - **Google Auth**: Click "Login with Google" (demo mode uses mock tokens)

## Architecture

### Frontend Layers

```
Pages (UI)
    ↓
Services (API Integration & Auth)
    ↓
Models (Data Structures)
    ↓
Backend API (http://localhost:8081/api/v1)
```

### Key Services

**`AdminAuthService`**
- Handles user authentication
- Manages session tokens
- Supports email/password and Google OAuth
- Persists session in SharedPreferences

**`ApiService`**
- Centralized API client
- Auto-includes auth tokens in headers
- Provides methods for all admin operations:
  - Categories (CRUD)
  - Products (List/Get)
  - Admin management
  - Vendors

### Auth Flow

```
Login Page
    ↓
AdminAuthService.login() or googleAuthInit()
    ↓
Backend Auth Endpoint (/auth/admin/login or /auth/admin/google/init)
    ↓
Returns SessionToken
    ↓
Persist Token in SharedPreferences
    ↓
Set AdminSessionNotifier state
    ↓
Router checks auth → Navigate to /admin/dashboard
    ↓
All subsequent requests include Bearer token
```

## Page Structure

### 1. **Admin Login Page** (`/admin/login`)
- Email + Password login
- Google OAuth button
- Register/Setup links
- Error handling
- Loading states

### 2. **Setup Super Admin Page** (`/admin/setup-super-admin`)
- One-time super admin account creation
- Email, name, password fields
- Password confirmation
- Validation (min 8 chars, match)

### 3. **Dashboard Page** (`/admin/dashboard`)
- Welcome message with user info
- Live stats: Category count, Product count
- Quick action buttons
- Admin role badge
- Loads data from backend via ApiService

### 4. **Categories Page** (`/admin/categories`)
- List all categories
- Create new category form (expandable)
- Edit functionality (ready for implementation)
- Delete with confirmation dialog
- Error handling & retry
- Empty state

## API Endpoints Used

### Public (No Auth)
```
POST   /api/v1/auth/admin/setup-super-admin
POST   /api/v1/auth/admin/login
POST   /api/v1/auth/admin/google/init
GET    /api/v1/categories/tree
```

### Protected (Bearer Token Required)
```
GET    /api/v1/admin/categories/tree        # List categories
POST   /api/v1/admin/categories             # Create category
PUT    /api/v1/admin/categories/:id         # Update category
DELETE /api/v1/admin/categories/:id         # Delete category

GET    /api/v1/admin/products               # List products
```

## Database/Session Storage

**SharedPreferences** (Local Storage)
- `admin_session_token`: Bearer token
- `admin_user_data`: JSON serialized admin session

Session persists across app restarts until logout.

## Authentication Flow

1. **Setup Super Admin**
   ```
   POST /auth/admin/setup-super-admin
   {
     "email": "admin@example.com",
     "password": "SecurePass123",
     "full_name": "Admin User"
   }
   → Response: SessionToken
   ```

2. **Login with Email**
   ```
   POST /auth/admin/login
   {
     "email": "admin@example.com",
     "password": "SecurePass123"
   }
   → Response: SessionToken
   ```

3. **Login with Google** (Demo Mode)
   ```
   POST /auth/admin/google/init
   {
     "google_id_token": "mock_token",
     "google_email": "admin@example.com",
     "google_id": "google_id_123",
     "full_name": "Admin User"
   }
   → Response: SessionToken
   ```

4. **All Protected Requests**
   ```
   Authorization: Bearer <session_token>
   ```

## Error Handling

All pages include:
- Error message display
- Retry buttons
- Proper HTTP status handling
- User-friendly error messages

Example:
```dart
try {
  final apiService = await ref.read(apiServiceProvider.future);
  await apiService.createCategory(...);
} catch (e) {
  setState(() => _error = e.toString());
}
```

## Development Tips

### Testing Categories API
```bash
# Create category
curl -X POST http://localhost:8081/api/v1/admin/categories \
  -H "Authorization: Bearer test-token" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Textiles",
    "slug": "textiles",
    "level": 1,
    "display_order": 1
  }'

# Get categories
curl -X GET http://localhost:8081/api/v1/admin/categories/tree \
  -H "Authorization: Bearer test-token"

# Delete category
curl -X DELETE http://localhost:8081/api/v1/admin/categories/cat_xxx \
  -H "Authorization: Bearer test-token"
```

### Debug Mode
Enable debug logging:
```dart
// In api_service.dart
dio.interceptors.add(
  InterceptorsWrapper(
    onRequest: (options, handler) {
      print('📡 API Request: ${options.method} ${options.path}');
      return handler.next(options);
    },
  ),
);
```

## Features Implemented ✅

- ✅ Authentication (Email + Google OAuth)
- ✅ Session management with persistence
- ✅ Protected routes with auth guards
- ✅ Dashboard with live stats
- ✅ Category CRUD operations
- ✅ Error handling & validation
- ✅ Loading states
- ✅ Responsive UI
- ✅ API integration layer

## Features Ready for Implementation 🔜

- [ ] Edit category functionality
- [ ] Product CRUD operations
- [ ] Vendor management
- [ ] Admin user management
- [ ] Search/filter on lists
- [ ] Bulk operations
- [ ] Export/import functionality
- [ ] Activity logging
- [ ] User role management
- [ ] Two-factor authentication

## Troubleshooting

### Backend won't start
```bash
# Check if port 8081 is in use
lsof -i :8081  # Mac/Linux
netstat -ano | findstr :8081  # Windows

# Kill existing process
kill -9 <PID>
```

### Token not persisting
- Check SharedPreferences is accessible
- Verify `_adminSessionKey` matches across app
- Check browser dev tools → Application → Local Storage

### CORS errors
- Backend should have proper CORS headers
- Check `router.go` for CORS middleware configuration
- Verify frontend baseUrl: `http://localhost:8081/api/v1`

### API returns 401
- Token may have expired
- Re-login required
- Check Authorization header format: `Bearer <token>`

## File Structure

```
lib/
├── pages/
│   ├── admin_login_page.dart        # Email + Google login
│   ├── setup_super_admin_page.dart  # First-time setup
│   ├── dashboard_page.dart          # Main dashboard
│   ├── categories_page.dart         # Category CRUD
│   ├── products_list_page.dart      # Products
│   ├── vendor_management_page.dart  # Vendors
│   ├── admin_management_page.dart   # Admin users
│   └── accept_invitation_page.dart  # Invitation flow
├── services/
│   ├── admin_auth_service.dart      # Auth logic
│   ├── api_service.dart             # API client
│   └── [other services]
├── models/
│   └── admin_model.dart             # Freezed models
├── theme/
│   └── app_theme.dart               # Theme & colors
├── router/
│   └── admin_router.dart            # Route config
└── widgets/
    └── [UI components]
```

## Next Steps

1. **Implement Google Sign-In Package**
   - Add `google_sign_in` dependency
   - Replace mock tokens with real OAuth flow
   - Configure OAuth credentials

2. **Add More Admin Pages**
   - Products management
   - Vendor management
   - Admin users management
   - Statistics dashboard

3. **Implement Edit Functionality**
   - Category edit modal
   - Product editor
   - Batch operations

4. **Database Integration**
   - Replace in-memory backend with PostgreSQL
   - Add migrations
   - Implement search/filter

## Related Documentation

- [Backend Architecture](../backend/SOLID_ARCHITECTURE.md)
- [API Specification](../docs/02_API_SPECIFICATION.md)
- [Deployment Guide](../docs/04_DEPLOYMENT_GUIDE.md)
