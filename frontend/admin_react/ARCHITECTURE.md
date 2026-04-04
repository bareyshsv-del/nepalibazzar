# Admin React App - Architecture & Setup

## System Architecture

```
┌─────────────────┐
│  Browser (React)│
│   Admin App     │
└────────┬────────┘
         │
         │ HTTP/REST
         │ (axios)
         ▼
┌─────────────────┐
│  Backend (Go)   │
│     Gin API     │
└────────┬────────┘
         │
         │ TCP/SQL
         │
         ▼
┌─────────────────┐
│   PostgreSQL    │
│   Cloud SQL     │
└─────────────────┘
```

## Component Hierarchy

```
<App>
├── <LoginPage>
│   └── Authentication & Session Management
│
├── <ProtectedRoute>
│   ├── <Dashboard>
│   │   ├── Stats Cards
│   │   ├── Quick Actions
│   │   └── User Info
│   │
│   └── <AdminManagement>
│       ├── Admin Table
│       ├── Status Badges
│       └── Action Buttons
│
└── Navigation & Routing (React Router)
```

## Data Flow

### Login Flow
```
User Input (Email/Password)
        ↓
LoginPage Component
        ↓
axios.post(/auth/admin/login)
        ↓
Backend Authentication
        ↓
Return JWT Token + User Data
        ↓
Store in localStorage
        ↓
Redirect to Dashboard
```

### Protected Routes
```
User navigates to /dashboard
        ↓
Check localStorage for token
        ↓
Token exists?
    ├─ YES → Render dashboard with user data
    └─ NO  → Redirect to /login
```

### API Requests
```
Component needs data
        ↓
Construct URL with API_BASE_URL
        ↓
Get token from localStorage
        ↓
Add to Authorization header
        ↓
Send request with axios
        ↓
Handle response/error
        ↓
Update component state
        ↓
Re-render UI
```

## File Organization

### Config Files
- **`config/api.js`** - API base URL and request/auth helpers

### Page Components
- **`pages/LoginPage.js`** - Authentication page
- **`pages/Dashboard.js`** - Main dashboard
- **`pages/AdminManagement.js`** - Admin list & management

### Reusable Components
- **`components/ProtectedRoute.js`** - Route protection wrapper

### Utilities
- **`utils/authStorage.js`** - localStorage helpers

### Styles
- **`styles/App.css`** - Global styles
- **`styles/LoginPage.css`** - Login page styles
- **`styles/Dashboard.css`** - Dashboard styles
- **`styles/AdminManagement.css`** - Admin management styles

## Setup Instructions

### 1. Prerequisites
```bash
# Check Node.js version (should be 14+)
node --version
npm --version
```

### 2. Install Dependencies
```bash
cd frontend/admin_react
npm install
```

This installs:
- `react` - UI framework
- `react-dom` - React rendering
- `react-router-dom` - Routing
- `axios` - HTTP client

### 3. Environment Configuration
```bash
# Copy template
cp .env.example .env

# Edit .env if needed
REACT_APP_API_URL=http://localhost:8080/api/v1
```

### 4. Start Development
```bash
# Terminal 1: Frontend
npm start
# Opens at http://localhost:3000

# Terminal 2: Backend (from backend folder)
go run cmd/server/main.go

# Terminal 3: Cloud SQL Proxy (from root)
./cloud-sql-proxy -instances=nepalibazzar-yorleek:us-central1:nepalibazzar-postgres=tcp:5432
```

### 5. Verify Setup
- Frontend loads at `http://localhost:3000`
- Backend API available at `http://localhost:8080`
- Cloud SQL reachable at `localhost:5432`
- Can login with `admin@nepalibazzar.com` / `TestAdminPass123!`

## State Management

Uses React built-in state management:
```javascript
// In App.js
const [isAuthenticated, setIsAuthenticated] = useState(false);
const [user, setUser] = useState(null);

// In pages
const [admins, setAdmins] = useState([]);
const [loading, setLoading] = useState(true);
const [error, setError] = useState('');
```

For complex apps, could upgrade to:
- Redux
- Zustand
- Context API
- Recoil

## Error Handling

Each component implements:
1. **Try-catch blocks** for API calls
2. **Error state** to display messages
3. **Loading state** for async operations
4. **User-friendly error messages**

```javascript
try {
  const response = await axios.get(url, config);
  setData(response.data);
} catch (err) {
  setError(err.response?.data?.error || 'Request failed');
} finally {
  setLoading(false);
}
```

## Security Considerations

✅ Implemented:
- JWT token in Authorization header
- Protected routes that check authentication
- localStorage for session persistence
- HTTPS ready (configure in production)

⚠️ Additional for production:
- HTTPS only (no HTTP)
- HttpOnly cookies for tokens (not localStorage)
- CSRF protection
- Input validation/sanitization
- Rate limiting on endpoints
- Content Security Policy headers

## Performance Notes

Current optimizations:
- No unnecessary re-renders (proper state management)
- CSS-only styling (no large libraries)
- Minimal dependencies (only essentials)
- Lazy loading ready (can be added)

Potential improvements:
- Code splitting by route
- Component lazy loading
- Image optimization
- Caching strategies
- Service worker for offline

## Browser Compatibility

Tested & supported:
- Chrome 90+
- Firefox 88+
- Safari 14+
- Edge 90+

Uses modern JavaScript ES6+:
- Arrow functions
- Destructuring
- Template literals
- Async/await
- Fetch API / axios

## Deployment Options

### Local Development
```bash
npm start
```

### Production Build
```bash
npm run build
# Creates optimized build in /build folder
```

### Deploy to Vercel
```bash
vercel
```

### Deploy to Netlify
```bash
npm run build
# Drag & drop /build folder to Netlify
```

### Deploy to Docker
Create Dockerfile:
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build
FROM nginx:alpine
COPY --from=0 /app/build /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

## Testing (Future)

Can add:
- Jest for unit tests
- React Testing Library for component tests
- Cypress for E2E tests
- Storybook for component documentation

## Troubleshooting

### Port 3000 already in use
```bash
# Kill process using port 3000
lsof -i :3000
kill -9 <PID>
```

### Dependencies error
```bash
# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm install
```

### API not responding
- Check backend is running on :8080
- Check REACT_APP_API_URL in .env
- Check CORS settings in backend

### Token expired
- User is automatically logged out
- Page redirects to login
- User needs to login again

## Development Workflow

1. **Feature branch**
   ```bash
   git checkout -b feature/admin-user-creation
   ```

2. **Make changes**
   - Update components
   - Add routes if needed
   - Create styles
   - Test locally

3. **Test thoroughly**
   ```bash
   npm start
   # Test all features in browser
   ```

4. **Commit changes**
   ```bash
   git add .
   git commit -m "feat: add admin user creation"
   ```

5. **Push & create PR**
   ```bash
   git push origin feature/admin-user-creation
   ```

## Next Steps After Setup

1. ✅ Test login functionality
2. ✅ Verify dashboard loads
3. ✅ Test admin list page
4. ⏳ Implement admin CRUD operations
5. ⏳ Add product management pages
6. ⏳ Add category management pages
7. ⏳ Implement user management
8. ⏳ Add activity logging
9. ⏳ Deploy to production

## Questions or Issues?

Check:
- Browser console for JavaScript errors
- Network tab for API responses
- Backend logs for server errors
- Database logs for SQL errors
