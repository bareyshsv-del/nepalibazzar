# Firebase Deployment Guide - nepalibazzar-yorleek Admin App

## Overview
This guide explains how to deploy the nepalibazzar-yorleek Admin App to Firebase Hosting.

**Firebase Project:** `nepalibazzar-yorleek-yorleek`  
**Hosting URL:** https://nepalibazzar-yorleek-yorleek.web.app  
**Custom Domain:** (To be configured)

---

## Prerequisites

1. **Firebase CLI installed**
   ```bash
   npm install -g firebase-tools
   ```

2. **Logged into Firebase**
   ```bash
   firebase login
   ```

3. **Flutter SDK installed**
   ```bash
   flutter --version
   ```

---

## One-Command Deployment

### Windows
```bash
cd c:/Projects/nepalibazzar-yorleek/frontend/admin_app
./deploy.bat
```

### Linux/Mac
```bash
cd /c/Projects/nepalibazzar-yorleek/frontend/admin_app
bash deploy.sh
```

The script will:
1. ✓ Clean Flutter build artifacts
2. ✓ Get dependencies
3. ✓ Build optimized web version
4. ✓ Deploy to Firebase Hosting

---

## Manual Deployment Steps

### Step 1: Navigate to admin_app
```bash
cd c:/Projects/nepalibazzar-yorleek/frontend/admin_app
```

### Step 2: Build Flutter Web App
```bash
flutter clean
flutter pub get
flutter build web --release
```

Build output will be in: `build/web/`

### Step 3: Deploy to Firebase
```bash
firebase deploy --only hosting
```

### Step 4: Verify Deployment
Your app is live at: **https://nepalibazzar-yorleek-yorleek.web.app**

---

## Firebase Configuration Files

### `.firebaserc`
Contains the Firebase project ID:
```json
{
  "projects": {
    "default": "nepalibazzar-yorleek-yorleek"
  }
}
```

### `firebase.json`
Hosting configuration:
- **public:** `build/web` (Flutter build output directory)
- **rewrites:** Sends all routes to `index.html` (SPA routing)
- **headers:** Cache-Control for static assets (1 year) and HTML (1 hour)
- **ignore:** Files/folders to exclude from deployment

---

## Deployment Checklist

Before deploying, ensure:

- [ ] All code changes committed to git
- [ ] All pages tested locally (`flutter run -d chrome`)
- [ ] No build errors or warnings
- [ ] Theme and strings system working correctly
- [ ] Mock data displays correctly
- [ ] Navigation and routing tested
- [ ] Dialogs open/close properly
- [ ] Responsive layout on different screen sizes

---

## Post-Deployment Verification

After deployment, verify:

1. **App loads** at https://nepalibazzar-yorleek-yorleek.web.app
2. **All pages render** - Check Dashboard, Categories, Products, etc.
3. **Navigation works** - Click drawer items, buttons
4. **Dialogs function** - Open add/edit dialogs
5. **Performance** - App loads quickly, no console errors
6. **Mobile responsive** - Test on different screen sizes

### Check Logs
```bash
firebase hosting:disable  # To disable hosting if needed
firebase functions:log   # View function logs if using Cloud Functions
```

---

## Environment Variables

Firebase Hosting environment variables can be set in `firebase.json`:

```json
{
  "hosting": {
    "env": [
      "API_URL",
      "ENVIRONMENT"
    ]
  }
}
```

For Flutter, add to `web/index.html`:
```html
<script>
  window.env = {
    apiUrl: '${API_URL}',
    environment: '${ENVIRONMENT}'
  };
</script>
```

Access in Dart:
```dart
String apiUrl = html.window.dartEmitHelperCode['env']['apiUrl'] ?? 'http://localhost:8080';
```

---

## Custom Domain Setup

To use a custom domain (e.g., `admin.nepalibazzar-yorleek.com`):

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select `nepalibazzar-yorleek-yorleek` project
3. Go to **Hosting** section
4. Click **Connect domain**
5. Follow DNS configuration steps
6. Update `firebase.json` with custom domain

---

## Troubleshooting

### Build fails with "flutter command not found"
```bash
# Make sure flutter is in PATH
flutter --version

# Or use full path
/path/to/flutter/bin/flutter build web --release
```

### Firebase deploy fails with "Auth Error"
```bash
# Re-login to Firebase
firebase logout
firebase login
firebase deploy --only hosting
```

### App shows blank page
1. Check browser console for errors (F12)
2. Check Firebase logs: `firebase hosting:disable` then re-deploy
3. Clear browser cache (Ctrl+Shift+Delete)
4. Check `firebase.json` rewrites configuration

### Large bundle size
Flutter web builds can be 15-30MB initially. To optimize:

1. Build with `--split-debug-info`:
   ```bash
   flutter build web --release --split-debug-info=symbolize
   ```

2. Enable compression in `firebase.json` (automatic)

3. Monitor bundle size:
   ```bash
   flutter build web --release
   ls -lh build/web/
   ```

---

## Deployment Frequency

- **Development:** Deploy after major features
- **Testing:** Deploy before QA testing
- **Production:** Deploy after QA approval
- **Hotfixes:** Deploy immediately for critical issues

---

## Rollback

If something goes wrong after deployment:

```bash
# View deployment history
firebase hosting:channel:list

# Rollback to previous version
firebase hosting:channel:deploy <channel_name>
```

---

## Next Steps

After successful deployment:

1. ✅ Deploy buyer_app to Firebase
2. ✅ Deploy seller_app to Firebase
3. ✅ Set up custom domains for each app
4. ✅ Configure CORS for backend API
5. ✅ Set up SSL certificates
6. ✅ Configure analytics and monitoring
7. ✅ Set up CI/CD for automatic deployments

---

## Useful Commands

```bash
# Check Firebase status
firebase projects:list

# View hosting status
firebase hosting:sites

# View live channel
firebase hosting:channel:open

# Disable hosting temporarily
firebase hosting:disable

# Check deployment size
firebase hosting:size

# Deploy only to specific site
firebase deploy --only hosting:admin

# Deploy with custom message
firebase deploy --message "Version 1.0.0 - Categories feature"
```

---

## Resources

- [Firebase Hosting Docs](https://firebase.google.com/docs/hosting)
- [Flutter Web Deployment](https://flutter.dev/docs/deployment/web)
- [Firebase CLI Reference](https://firebase.google.com/docs/cli)
- [Firebase Console](https://console.firebase.google.com)

---

## Questions?

For deployment issues, check:
1. Browser console (F12)
2. Firebase console logs
3. Flutter build logs
4. `.firebaserc` and `firebase.json` configuration
