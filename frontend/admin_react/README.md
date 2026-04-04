# Nepal Bazaar Admin React App

A simple React-based admin dashboard for managing the Nepal Bazaar platform.

## Features

- **Admin Login** - Secure authentication with JWT tokens
- **Dashboard** - Overview of key metrics and quick actions
- **Admin Management** - View and manage administrator accounts
- **Protected Routes** - Secure pages that require authentication
- **Responsive Design** - Works on desktop and mobile devices

## Project Structure

```
admin_react/
├── public/
│   └── index.html
├── src/
│   ├── components/
│   │   └── ProtectedRoute.js
│   ├── config/
│   │   └── api.js
│   ├── pages/
│   │   ├── LoginPage.js
│   │   ├── Dashboard.js
│   │   └── AdminManagement.js
│   ├── styles/
│   │   ├── App.css
│   │   ├── LoginPage.css
│   │   ├── Dashboard.css
│   │   └── AdminManagement.css
│   ├── App.js
│   └── index.js
├── package.json
├── .env.example
└── README.md
```

## Installation

1. **Install Dependencies**
   ```bash
   npm install
   ```

2. **Configure Environment**
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env` and set the backend API URL:
   ```
   REACT_APP_API_URL=http://localhost:8080/api/v1
   ```

## Running the App

### Development Mode
```bash
npm start
```
The app will open at `http://localhost:3000`

### Build for Production
```bash
npm run build
```

## Usage

### Login
1. Navigate to `http://localhost:3000/login`
2. Enter admin credentials:
   - Email: `admin@nepalibazzar.com`
   - Password: `TestAdminPass123!`
3. Click "Sign In"

### Dashboard
After login, you'll see:
- Quick stats cards (Total Admins, Active Admins, etc.)
- Quick action buttons
- Your admin information

### Manage Admins
Click "Manage Admins" to:
- View all administrators
- See admin details (email, role, status, etc.)
- View last login information
- Edit admin details (button placeholder)

## API Integration

The app communicates with the backend at:
- Base URL: `http://localhost:8080/api/v1`
- Authentication: Bearer token in Authorization header

### Key Endpoints Used

```
POST   /auth/admin/login          - Admin login
GET    /admin/admins              - List all admins
GET    /admin/admins/:id          - Get admin details
PUT    /admin/admins/:id/role     - Update admin role
POST   /admin/admins/:id/deactivate - Deactivate admin
```

## Components

### LoginPage
- Email and password input fields
- Error message display
- Loading state during submission
- Automatic redirect to dashboard on success

### Dashboard
- Welcome message with admin name
- Statistics cards showing key metrics
- Quick action buttons for common tasks
- Admin information display

### AdminManagement
- Table view of all administrators
- Status badges (Active, Suspended, Deactivated)
- Super admin indicator
- Last login timestamp
- Edit action buttons

### ProtectedRoute
- Wrapper component for secure pages
- Redirects to login if not authenticated
- Preserves authentication state

## Styling

The app uses simple, clean CSS with:
- CSS Grid for responsive layouts
- CSS Flexbox for component alignment
- Color variables for consistent theming
- Smooth transitions and hover effects
- Mobile-first responsive design

## Authentication Flow

1. User enters credentials on login page
2. App sends POST request to `/auth/admin/login` endpoint
3. Backend returns JWT token and user data
4. App stores token in localStorage
5. Token is included in all subsequent requests
6. On app reload, stored token is used to restore session
7. User can logout to clear token and session data

## Environment Variables

Frontend configuration:
```
REACT_APP_API_URL=http://localhost:8080/api/v1
```

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Future Enhancements

- [ ] User profile page
- [ ] Password change functionality
- [ ] Activity logs
- [ ] Admin invitation system
- [ ] Role management
- [ ] Brand customization (theme switcher)
- [ ] Dark mode
- [ ] Real-time notifications

## Troubleshooting

### "Login failed" error
- Check if backend server is running on `http://localhost:8080`
- Verify credentials are correct
- Check browser console for detailed error messages

### "Failed to load admins" error
- Ensure backend API is accessible
- Check if token is still valid
- Try logging in again

### CORS errors
- Backend must have CORS enabled
- Check backend configuration allows `http://localhost:3000`

## Development Notes

- Uses React 18 with Hooks
- React Router v6 for navigation
- Axios for HTTP requests
- No external UI library (pure CSS)
- localStorage for session persistence

## To Start Development

```bash
# Install dependencies
npm install

# Start development server
npm start

# Backend should also be running on :8080
# cd backend && go run cmd/server/main.go
```
