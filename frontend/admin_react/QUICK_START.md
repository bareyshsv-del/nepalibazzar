# Nepal Bazaar Admin React - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Prerequisites
- Node.js 14+ and npm installed
- Backend server running on `http://localhost:8080`
- Cloud SQL Proxy running (for database connection)

### Step 1: Clone & Install

```bash
cd frontend/admin_react
npm install
```

### Step 2: Configure Environment

Create or edit `.env` file:
```
REACT_APP_API_URL=http://localhost:8080/api/v1
```

### Step 3: Start Development Server

```bash
npm start
```

The app opens automatically at `http://localhost:3000`

### Step 4: Login

Use these credentials:
- **Email:** `admin@nepalibazzar.com`
- **Password:** `TestAdminPass123!`

## 📁 Project Structure

```
src/
├── components/        # Reusable components
├── config/           # Configuration files (API settings)
├── pages/            # Full page components
├── styles/           # CSS files
├── App.js            # Main app component with routing
└── index.js          # Entry point
```

## 🔑 Key Features

### Pages

1. **Login Page** (`/login`)
   - Email & password authentication
   - Error handling
   - Automatic redirect on success

2. **Dashboard** (`/dashboard`)
   - Quick stats overview
   - Action buttons
   - User information display

3. **Admin Management** (`/admins`)
   - List all administrators
   - View admin details
   - Status indicators
   - Edit functionality (coming soon)

### Authentication

- Token stored in `localStorage`
- Automatic persistence across page refreshes
- Protected routes redirect to login if not authenticated
- Logout clears all session data

## 🌐 API Integration

All requests include authentication headers:
```javascript
Authorization: Bearer <token>
```

The API client (`config/api.js`) provides:
```javascript
GET  /admin/admins             // List admins
POST /auth/admin/login         // Login
```

## 🎨 Customization

### Colors

Edit `src/styles/App.css` to customize:
```css
:root {
  --primary-color: #2563eb;
  --danger-color: #dc2626;
  /* ... more colors */
}
```

### Add New Pages

1. Create file in `src/pages/NewPage.js`
2. Add route in `App.js`
3. Create corresponding CSS file
4. Link from navigation

### Add New API Calls

Use the `getAuthConfig()` function in `config/api.js`:
```javascript
import { API_BASE_URL, getAuthConfig } from '../config/api';

const response = await axios.get(
  `${API_BASE_URL}/admin/endpoint`,
  getAuthConfig()
);
```

## 🐛 Troubleshooting

| Problem | Solution |
|---------|----------|
| "Cannot connect to API" | Check backend is running on port 8080 |
| "Login failed" | Verify credentials, check backend logs |
| "CORS error" | Ensure backend has CORS enabled |
| "Blank page after login" | Check browser console for errors |

## 📝 Development Commands

```bash
# Start development server
npm start

# Build for production
npm run build

# Run tests
npm test

# Eject (one-way operation)
npm run eject
```

## ✅ Next Steps

1. ✅ Set up React app
2. ✅ Create login page
3. ✅ Create dashboard
4. ⏳ Implement admin CRUD operations
5. ⏳ Add product management
6. ⏳ Add category management
7. ⏳ Add user management

## 📚 Resources

- [React Documentation](https://react.dev)
- [React Router v6](https://reactrouter.com)
- [Axios Documentation](https://axios-http.com)

## 🎯 Admin Test Login

```
Email:    admin@nepalibazzar.com
Password: TestAdminPass123!
Role:     SUPER_ADMIN
```

## 🔌 Backend Integration

Make sure the backend is running with:
```bash
cd backend
set -a && source .env.gcp && set +a
./bin/server
```

The frontend will communicate with it at `http://localhost:8080/api/v1`

## 📦 Dependencies

- **react**: UI framework
- **react-router-dom**: Client-side routing
- **axios**: HTTP client
- **No external UI library**: Pure CSS styling

Total size: ~100KB (before optimization)

Enjoy! 🎉
