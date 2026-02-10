# Admin App - Quick Reference

## Quick Start (5 minutes)

### Step 1: Start Backend
```bash
cd backend
PORT=8081 go run ./cmd/server/main.go
```
✅ Backend ready at http://localhost:8081/api/v1

### Step 2: Start Frontend
```bash
cd frontend/admin_app
flutter run -d chrome
```
✅ Opens app in browser

### Step 3: Setup Super Admin Account
```
URL: localhost:xxxxx/admin/setup-super-admin
- Email: admin@example.com
- Full Name: Admin User  
- Password: MySecurePass123
Click "Create Account" → Done!
```
✅ Account created

### Step 4: Login
```
URL: localhost:xxxxx/admin/login
- Email: admin@example.com
- Password: MySecurePass123
Click "Login with Email" → Done!
```
✅ Logged in → See Dashboard

## Pages

| URL | Purpose | Features |
|-----|---------|----------|
| `/admin/login` | Login | Email/Google auth |
| `/admin/setup-super-admin` | First-time setup | Create super admin account |
| `/admin/dashboard` | Main page | Stats, quick actions |
| `/admin/categories` | Category CRUD | Create, list, edit, delete |
| `/admin/products` | Product list | View all products |
| `/admin/vendors` | Vendor mgmt | Coming soon |
| `/admin/admins` | Admin users | Coming soon |

## API Endpoints (Used by App)

```
POST   /auth/admin/setup-super-admin    → Create account
POST   /auth/admin/login                → Email login
POST   /auth/admin/google/init          → Google login
GET    /admin/categories/tree           → List categories
POST   /admin/categories                → Create category
PUT    /admin/categories/:id            → Update category
DELETE /admin/categories/:id            → Delete category
GET    /admin/products                  → List products
```

## How It Works

1. **User logs in** → Backend returns `sessionToken`
2. **App saves token** → Stored in browser's SharedPreferences
3. **All requests include token** → `Authorization: Bearer {token}`
4. **Backend validates token** → Returns data if valid
5. **App displays data** → Categories, products, etc.

## Architecture

```
Frontend Pages
    ↓
Services (ApiService, AdminAuthService)
    ↓
Backend API (port 8081)
    ↓
In-Memory Storage (Repositories)
```

## Common Tasks

### Create a Category
1. Go to `/admin/categories`
2. Click "New Category"
3. Fill: Name, Slug, Description
4. Click "Create"
5. Category appears in list

### Login with Email
1. Go to `/admin/login`
2. Enter: admin@example.com
3. Enter: MySecurePass123
4. Click "Login with Email"
5. See dashboard

### View Products
1. Go to `/admin/products`
2. See all products with prices/stock
3. Edit/delete buttons ready

### Check Backend
```bash
curl http://localhost:8081/health
# Output: {"status":"healthy","version":"1.0.0"}
```

## Debug Tips

### See API Calls
Open browser DevTools (F12):
- Network tab → Filter "api"
- See all requests/responses
- Check authorization header

### Check Session Token
Browser DevTools:
- Application tab → Local Storage
- Look for `admin_session_token`
- Copy value to verify

### Test API Manually
```bash
# List categories
curl http://localhost:8081/api/v1/admin/categories/tree \
  -H "Authorization: Bearer YOUR_TOKEN"

# Create category  
curl -X POST http://localhost:8081/api/v1/admin/categories \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","slug":"test","level":1,"display_order":0}'
```

## Errors & Solutions

| Error | Cause | Fix |
|-------|-------|-----|
| "Failed to load categories" | Backend down | Check `PORT=8081 go run...` |
| 401 Unauthorized | Token expired | Re-login |
| "Port 8081 in use" | Process running | Kill old process |
| Categories empty | No data created | Create via app |
| Login fails | Wrong credentials | Use setup page |

## Files to Know

| File | Purpose |
|------|---------|
| `lib/services/api_service.dart` | All API calls |
| `lib/services/admin_auth_service.dart` | Login/auth |
| `lib/pages/admin_login_page.dart` | Login UI |
| `lib/pages/dashboard_page.dart` | Dashboard UI |
| `lib/pages/categories_page.dart` | Categories UI |
| `lib/router/admin_router.dart` | Routes config |

## Key Features ✅

- ✅ Email + Password login
- ✅ Google OAuth support
- ✅ Session persistence (survives refresh)
- ✅ Dashboard with live stats
- ✅ Full category CRUD
- ✅ Product listing
- ✅ Protected routes
- ✅ Auto token injection
- ✅ Error handling

## Next: Add Product Management

1. Open `lib/pages/products_list_page.dart`
2. Add create/edit/delete methods (copy category patterns)
3. Test via app
4. Done!

Same pattern works for vendors, admins, etc.

## Backend Docs

See: [Backend Architecture](../backend/SOLID_ARCHITECTURE.md)

## Full Admin Guide

See: [Admin App Guide](./admin_app/ADMIN_APP_GUIDE.md)
