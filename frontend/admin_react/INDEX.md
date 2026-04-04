# Admin React App - File Index & Quick Reference

## 📂 Project Overview

Complete React admin dashboard for Nepal Bazaar with authentication, dashboard, and admin management.

**Location:** `frontend/admin_react/`
**Status:** ✅ Ready to Install & Use
**Size:** ~50KB (uncompressed)

## 📋 Quick Start Command

```bash
cd frontend/admin_react
npm install
npm start
# Opens at http://localhost:3000
```

## 📄 Core Files

### Entry Point
| File | Purpose |
|------|---------|
| `src/index.js` | React DOM rendering entry point |
| `public/index.html` | HTML template |
| `src/App.js` | Main app component with routing |

### Pages (Full Screen Components)
| File | Route | Purpose |
|------|-------|---------|
| `src/pages/LoginPage.js` | `/login` | Admin authentication |
| `src/pages/Dashboard.js` | `/dashboard` | Main admin dashboard |
| `src/pages/AdminManagement.js` | `/admins` | Administrator list & management |

### Components (Reusable)
| File | Purpose |
|------|---------|
| `src/components/ProtectedRoute.js` | Route protection using auth state |

### Configuration & Utilities
| File | Purpose |
|------|---------|
| `src/config/api.js` | API base URL and auth helpers |
| `src/utils/authStorage.js` | localStorage helpers for session |

### Styling
| File | Applies to |
|------|-----------|
| `src/styles/App.css` | Global styles + colors |
| `src/styles/LoginPage.css` | Login page layout and form |
| `src/styles/Dashboard.css` | Dashboard layout and stats |
| `src/styles/AdminManagement.css` | Admin table and management |

### Configuration
| File | Purpose |
|------|---------|
| `package.json` | Dependencies and scripts |
| `.env.example` | Environment template |
| `.gitignore` | Git exclusions |

## 📚 Documentation Files

### Getting Started
- **[README.md](./README.md)** - Project overview, features, usage guide
- **[QUICK_START.md](./QUICK_START.md)** - 5-minute setup guide
- **[INSTALLATION.md](./INSTALLATION.md)** - Detailed installation & troubleshooting

### Technical Documentation
- **[ARCHITECTURE.md](./ARCHITECTURE.md)** - System design, data flow, setup instructions
- **[SUMMARY.md](./SUMMARY.md)** - Complete feature list and status

## 🎯 What's Included

### Pages
✅ **Login Page**
- Email/password authentication
- Form validation and error messages
- API integration with backend
- Token storage and session creation

✅ **Dashboard**
- Welcome message with user info
- Statistics cards (Admins, Products, Categories)
- Quick action buttons
- Admin profile display
- Navigation and logout

✅ **Admin Management**
- Table of all administrators
- Status badges and indicators
- Last login tracking
- Edit action buttons
- Summary statistics

### Features
✅ Protected routes with auth check
✅ JWT token handling
✅ Session persistence (localStorage)
✅ Error handling and messages
✅ Loading states
✅ Responsive design
✅ Clean, professional UI
✅ API integration ready

### Infrastructure
✅ React Router v6
✅ Axios for HTTP requests
✅ Environment configuration
✅ Modular component structure
✅ Custom CSS styling

## 🔌 API Integration

**Base URL:** `http://localhost:8080/api/v1`

**Endpoints Used:**
```
POST   /auth/admin/login         - Login
GET    /admin/admins             - List admins
GET    /admin/admins/:id         - Get admin
PUT    /admin/admins/:id/role    - Update role
POST   /admin/admins/:id/deactivate - Deactivate
```

**Authentication:** Bearer token in Authorization header

## 🚀 Installation Steps

### 1. Verify Prerequisites
```bash
node --version  # Should be 14+
npm --version   # Should be 6+
```

### 2. Install & Configure
```bash
cd frontend/admin_react
npm install
cp .env.example .env
```

### 3. Start Services (need 3 terminals)

Terminal 1 - Backend:
```bash
cd backend
go run cmd/server/main.go
```

Terminal 2 - Frontend:
```bash
cd frontend/admin_react
npm start
```

Terminal 3 - Cloud SQL Proxy:
```bash
./cloud-sql-proxy -instances=nepalibazzar-yorleek:us-central1:nepalibazzar-postgres=tcp:5432
```

### 4. Test Login
- URL: `http://localhost:3000/login`
- Email: `admin@nepalibazzar.com`
- Password: `TestAdminPass123!`

## 📊 File Statistics

```
Total Files:                19
JavaScript Files:           7
CSS Files:                  4
Documentation Files:        4
Configuration Files:        2
HTML Files:                 1
Utility Files:             1

Code:                     ~800 lines
Documentation:          ~2,000 lines
Total Size:             ~50 KB
```

## 🔑 Key Credentials for Testing

```
Email:    admin@nepalibazzar.com
Password: TestAdminPass123!
Role:     SUPER_ADMIN
```

## 📁 File Tree

```
frontend/admin_react/
├── public/
│   └── index.html                 # HTML template
├── src/
│   ├── components/
│   │   └── ProtectedRoute.js      # Route protection
│   ├── config/
│   │   └── api.js                 # API configuration
│   ├── pages/
│   │   ├── LoginPage.js           # /login
│   │   ├── Dashboard.js           # /dashboard
│   │   └── AdminManagement.js     # /admins
│   ├── styles/
│   │   ├── App.css                # Global styles
│   │   ├── LoginPage.css          # Login styles
│   │   ├── Dashboard.css          # Dashboard styles
│   │   └── AdminManagement.css    # Admin table styles
│   ├── utils/
│   │   └── authStorage.js         # Session helpers
│   ├── App.js                     # Main app + routing
│   └── index.js                   # React entry point
├── .env.example                   # Environment template
├── .gitignore                     # Git exclusions
├── package.json                   # Dependencies
├── README.md                      # Overview
├── QUICK_START.md                 # Quick setup
├── INSTALLATION.md                # Detailed install
├── ARCHITECTURE.md                # Technical details
└── SUMMARY.md                     # Feature list

```

## ✅ Checklist for First Use

- [ ] Node.js 14+ installed
- [ ] Backend running on port 8080
- [ ] Cloud SQL Proxy running
- [ ] Run `npm install` in admin_react folder
- [ ] Create `.env` from `.env.example`
- [ ] Run `npm start`
- [ ] Browser opens to http://localhost:3000
- [ ] Login page displays
- [ ] Login with admin credentials
- [ ] See dashboard
- [ ] Admin management page works

## 🔗 Links to Components

### Core App Files
- [App.js](./src/App.js) - Router and auth state
- [index.js](./src/index.js) - Entry point

### Page Components
- [LoginPage.js](./src/pages/LoginPage.js) - Auth form
- [Dashboard.js](./src/pages/Dashboard.js) - Main dashboard
- [AdminManagement.js](./src/pages/AdminManagement.js) - Admin list

### Supporting Files
- [ProtectedRoute.js](./src/components/ProtectedRoute.js) - Route guard
- [api.js](./src/config/api.js) - API client config
- [authStorage.js](./src/utils/authStorage.js) - Session helpers

### Documentation
- [README.md](./README.md) - Complete readme
- [QUICK_START.md](./QUICK_START.md) - Quick start guide
- [ARCHITECTURE.md](./ARCHITECTURE.md) - System design
- [INSTALLATION.md](./INSTALLATION.md) - Install guide
- [SUMMARY.md](./SUMMARY.md) - Feature summary

## 🎓 How to Extend

### Add New Page
1. Create `src/pages/NewPage.js`
2. Add route in `App.js`
3. Create `src/styles/NewPage.css`

### Add API Call
```javascript
import { API_BASE_URL, getAuthConfig } from '../config/api';

const response = await axios.get(
  `${API_BASE_URL}/endpoint`,
  getAuthConfig()
);
```

### Add Component
1. Create `src/components/NewComponent.js`
2. Import in pages
3. Add styles if needed

## 🛠️ Commands Reference

```bash
# Install dependencies
npm install

# Start development server (auto-reload)
npm start

# Build for production
npm run build

# Run tests
npm test

# Clean install
rm -rf node_modules package-lock.json && npm install
```

## 🔐 Security Notes

✅ Uses JWT tokens from backend
✅ Bearer token in Authorization header
✅ Protected routes with auth check
✅ Session stored in localStorage

⚠️ For production:
- Move tokens to HttpOnly cookies
- Add HTTPS/TLS
- Implement CSRF protection
- Add rate limiting
- Input validation/sanitization

## 📱 Responsive Breakpoints

- **Mobile:** < 600px
- **Tablet:** 600px - 1024px
- **Desktop:** > 1024px

All pages are mobile-responsive with proper layouts.

## 🎨 Color Scheme

```css
Primary:     #2563eb (Blue)
Success:     #16a34a (Green)
Danger:      #dc2626 (Red)
Warning:     #ea580c (Orange)
Gray:        #6b7280 (Text)
Background:  #f9fafb (Light)
```

## 🚀 Deployment

### Development
```bash
npm start          # Starts on http://localhost:3000
```

### Production
```bash
npm run build      # Creates optimized build/
serve -s build     # Test locally
# Deploy build/ folder to host
```

## 📞 Troubleshooting Quick Links

- Port 3000 in use → Kill process or use PORT=3001 npm start
- API not responding → Check backend on :8080
- Login fails → Verify credentials, check console
- Blank page → Check browser DevTools console
- CORS error → Backend must allow localhost:3000

See [INSTALLATION.md](./INSTALLATION.md) for detailed troubleshooting.

## 🎯 Next Steps

1. ✅ Install and run the app
2. ✅ Test login and dashboard
3. ⏳ Add admin creation feature
4. ⏳ Add product management
5. ⏳ Add category management
6. ⏳ Deploy to production

---

**Status:** ✅ Complete & Ready to Use

For issues or questions, check the documentation files or the backend logs.

Happy coding! 🚀
