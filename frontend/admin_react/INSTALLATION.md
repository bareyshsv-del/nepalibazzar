# Installation & Setup Guide

## System Requirements

- **Node.js:** 14.0.0 or higher
- **npm:** 6.0.0 or higher
- **Backend:** Running on `http://localhost:8080`
- **Database:** PostgreSQL via Cloud SQL

Check your versions:
```bash
node --version
npm --version
```

## Quick Installation

### Step 1: Navigate to Admin App
```bash
cd frontend/admin_react
```

### Step 2: Install Dependencies
```bash
npm install
```

This will install:
- React 18.2
- React Router DOM 6.20
- Axios 1.6

### Step 3: Setup Environment

Copy the example environment file:
```bash
cp .env.example .env
```

Your `.env` should contain:
```
REACT_APP_API_URL=http://localhost:8080/api/v1
```

The URL points to your backend API.

### Step 4: Start the Development Server
```bash
npm start
```

The app will automatically open in your browser at:
```
http://localhost:3000
```

## Complete System Setup

To run the complete stack with all three components:

### Terminal 1: Backend Server
```bash
cd backend
set -a && source .env.gcp && set +a
./bin/server
```

Output should show:
```
✅ Database connection established successfully
[GIN-debug] Listening and serving HTTP on :8080
```

### Terminal 2: Frontend App
```bash
cd frontend/admin_react
npm start
```

Output should show:
```
Compiled successfully!
Local: http://localhost:3000
```

### Terminal 3: Cloud SQL Proxy
```bash
cd /path/to/nepalibazzar
./cloud-sql-proxy -instances=nepalibazzar-yorleek:us-central1:nepalibazzar-postgres=tcp:5432
```

Output should show:
```
Listening on 127.0.0.1:5432
```

## Verify Installation

Check if everything is working:

### 1. Frontend
- Open `http://localhost:3000` in browser
- Should see login page

### 2. Backend
- Open `http://localhost:8080/api/v1` in browser
- Should show 404 page (expected)

### 3. Database
- Check Cloud SQL Proxy terminal for connection
- Should show "Listening on 127.0.0.1:5432"

## First Login

After setup, test the login:

1. On login page (`http://localhost:3000/login`)
2. Enter credentials:
   ```
   Email:    admin@nepalibazzar.com
   Password: TestAdminPass123!
   ```
3. Click "Sign In"
4. Should redirect to dashboard

## Troubleshooting

### "npm: command not found"
Install Node.js from https://nodejs.org/

### "Port 3000 already in use"
```bash
# Option 1: Kill process using port 3000
lsof -i :3000
kill -9 <PID>

# Option 2: Use different port
PORT=3001 npm start
```

### "Cannot connect to API"
- Check backend is running: `http://localhost:8080`
- Check REACT_APP_API_URL in `.env`
- Check CORS is enabled in backend
- Check Cloud SQL Proxy is running

### "Login failed - invalid email or password"
- Verify credentials are correct
- Check backend logs for errors
- Try creating new super admin via API if needed

### "CORS error in console"
This means backend and frontend are on different domains.

Solution: Backend must have CORS enabled.
Check backend `internal/presentation/routes/routes.go` for CORS middleware.

### "Blank page after login"
- Check browser console for JavaScript errors
- Check Network tab for failed API calls
- Try clearing localStorage: 
  ```javascript
  // In browser console
  localStorage.clear()
  ```

## Next Steps

After successful installation:

1. ✅ Explore the dashboard
2. ✅ View admin management page
3. ✅ Test login/logout
4. ⏳ Review the code structure
5. ⏳ Add new features
6. ⏳ Deploy to production

## Development Tips

### Code Editing
Use VS Code for best experience:
- Install React ES7+ snippets extension
- Install ESLint extension
- Install Prettier extension

### Hot Reload
During `npm start`, changes automatically reload.
Just save your file and the browser updates.

### Debug Mode
Open browser DevTools:
- Chrome/Edge: `F12` or `Ctrl+Shift+I`
- Firefox: `F12` or `Ctrl+Shift+I`
- Safari: `Cmd+Option+I`

Useful tabs:
- Console: JavaScript errors
- Network: API calls
- Application: localStorage, cookies
- Elements: DOM inspection

### API Testing
Use tools to test backend directly:
- **Postman:** https://www.postman.com/downloads/
- **cURL:**
  ```bash
  curl -X POST http://localhost:8080/api/v1/auth/admin/login \
    -H "Content-Type: application/json" \
    -d '{"email":"admin@nepalibazzar.com","password":"TestAdminPass123!"}'
  ```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| REACT_APP_API_URL | http://localhost:8080/api/v1 | Backend API endpoint |
| PORT | 3000 | Frontend server port |

## Building for Production

```bash
# Create optimized build
npm run build

# Test production build locally
npm install -g serve
serve -s build
```

The `build` folder contains the optimized production files ready to deploy.

## File Structure After Installation

```
admin_react/
├── node_modules/          # Dependencies (auto-created)
├── public/
│   └── index.html
├── src/
│   ├── components/
│   ├── config/
│   ├── pages/
│   ├── styles/
│   ├── utils/
│   ├── App.js
│   └── index.js
├── .env                   # Configuration (auto-created)
├── .env.example
├── .gitignore
├── package.json
├── package-lock.json      # Auto-created by npm
├── README.md
├── QUICK_START.md
└── ARCHITECTURE.md
```

## Common npm Commands

```bash
# Start development server
npm start

# Build for production
npm run build

# Run tests
npm test

# Eject configuration (one-way, not recommended)
npm run eject

# List installed packages
npm list

# Update packages
npm update

# Install specific version
npm install package-name@version

# Uninstall package
npm uninstall package-name
```

## System Restart

If you need to restart everything:

1. Kill all terminals (Ctrl+C)
2. Close browser
3. Restart backend: `go run cmd/server/main.go`
4. Restart proxy: `./cloud-sql-proxy ...`
5. Restart frontend: `npm start`
6. Clear browser cache if needed

## Getting Help

If you encounter issues:

1. Check the error message in console
2. Review ARCHITECTURE.md for system design
3. Check backend logs for server errors
4. Verify all three components are running
5. Try clearing browser cache and localStorage

## Production Deployment

Before deploying:

1. Update `.env` with production API URL
2. Run `npm run build`
3. Test build locally with `serve -s build`
4. Deploy `build` folder to hosting service
5. Configure backend and database for production
6. Test all features in production environment

## Support

For technical issues, check:
- Backend error logs
- Browser console (DevTools)
- Network tab in DevTools
- Database connection status

Happy developing! 🚀
