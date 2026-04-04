# Gmail SMTP Email Configuration - Admin Invitations

## Overview

The admin invitation system now uses **Gmail SMTP** (free) instead of SendGrid, reducing email costs to zero.

## Setup Steps

### 1. Enable 2-Step Verification on Your Gmail Account

1. Go to [myaccount.google.com](https://myaccount.google.com)
2. Click **Security** in the left sidebar
3. Scroll to **2-Step Verification** and click it
4. Follow Google's prompts to enable 2-factor authentication

### 2. Generate Gmail App Password

1. Go to [myaccount.google.com/apppasswords](https://myaccount.google.com/apppasswords)
   - You may need to log in again
2. Select **Mail** and **Windows Computer** (or your OS)
3. Google will generate a **16-character app password**
4. **Copy this password** - you'll need it next

### 3. Set Environment Variables

Set these variables **before starting the backend server**:

```bash
# Required
export GMAIL_FROM_EMAIL="your-email@gmail.com"
export GMAIL_APP_PASSWORD="xxxx xxxx xxxx xxxx"  # The 16-character password from step 2

# Optional (defaults shown)
export GMAIL_FROM_NAME="Nepal Bazaar Admin"
export ADMIN_APP_URL="http://localhost:3000"
```

#### For Windows (Command Prompt):
```cmd
set GMAIL_FROM_EMAIL=your-email@gmail.com
set GMAIL_APP_PASSWORD=xxxx xxxx xxxx xxxx
set GMAIL_FROM_NAME=Nepal Bazaar Admin
set ADMIN_APP_URL=http://localhost:3000
```

#### For Windows (PowerShell):
```powershell
$env:GMAIL_FROM_EMAIL = "your-email@gmail.com"
$env:GMAIL_APP_PASSWORD = "xxxx xxxx xxxx xxxx"
$env:GMAIL_FROM_NAME = "Nepal Bazaar Admin"
$env:ADMIN_APP_URL = "http://localhost:3000"
```

#### For Linux/Mac:
```bash
export GMAIL_FROM_EMAIL="your-email@gmail.com"
export GMAIL_APP_PASSWORD="xxxx xxxx xxxx xxxx"
export GMAIL_FROM_NAME="Nepal Bazaar Admin"
export ADMIN_APP_URL="http://localhost:3000"
```

### 4. Start the Backend

```bash
cd backend
./bin/server
```

You should see:
```
✅ Gmail SMTP email service initialized
   From: Nepal Bazaar Admin <your-email@gmail.com>
   SMTP: smtp.gmail.com:587
```

## How It Works

1. **Admin sends invitation** via the admin panel
2. Backend creates invitation record in database
3. Gmail sends email asynchronously (non-blocking)
4. If email fails, invitation is still created (graceful degradation)
5. Recipient receives professional HTML email with:
   - Registration link button
   - Invitation code in monospace box
   - Role assignment details
   - Expiration warning

## Email Sending Behavior

- ✅ Sent asynchronously (doesn't block API responses)
- ✅ Graceful degradation (invitation created even if email fails)
- ✅ Detailed logging for debugging
- ✅ Both HTML and plain text versions
- ✅ Professional branding, responsive design

## Troubleshooting

### "Email service disabled - skipping email"
**Cause:** `GMAIL_FROM_EMAIL` or `GMAIL_APP_PASSWORD` environment variable not set

**Fix:**
```bash
# Check variables are set
echo $GMAIL_FROM_EMAIL
echo $GMAIL_APP_PASSWORD

# If empty, set them before running the server
export GMAIL_FROM_EMAIL="your-email@gmail.com"
export GMAIL_APP_PASSWORD="xxxx xxxx xxxx xxxx"
```

### "Failed to send email via Gmail SMTP"
**Cause:** 
- Incorrect app password
- 2-Step Verification not enabled
- Gmail account doesn't allow app connections

**Fix:**
1. Verify 2-Step Verification is enabled
2. Generate a new app password
3. Check that the email address is correct (should be a @gmail.com account)

### "Emails not arriving"
**Cause:** May have gone to spam folder

**Fix:**
1. Check Gmail spam folder
2. Add the sender email to contacts to whitelist
3. Check email forwarding rules in recipient's Gmail settings

## Future Email Provider Support

The email service is provider-agnostic and can be easily extended to support:
- Mailgun (free tier: 100 emails/day)
- SendinBlue (free tier: 300 emails/day)  
- AWS SES (very cheap at scale)
- Your own SMTP server

To add a new provider:
1. Create a new file: `backend/internal/infrastructure/email/mailgun.go`
2. Implement the `EmailService` interface (see `service.go`)
3. Update `NewEmailService()` in `service.go` to support provider selection
4. Set `EMAIL_PROVIDER` environment variable to choose provider

## Example Usage

**Sending an invitation:**
```
POST /api/v1/admin/invitations/send
{
  "email": "newadmin@example.com",
  "role": "MANAGER"
}

Response:
{
  "success": true,
  "message": "Invitation sent successfully",
  "data": {
    "id": "uuid...",
    "email": "newadmin@example.com",
    "role": "MANAGER",
    "status": "PENDING",
    "created_at": "2026-03-03T19:23:00Z",
    "expires_at": "2026-03-10T19:23:00Z"
  }
}
```

**Resending an invitation:**
```
POST /api/v1/admin/invitations/{id}/resend
```

**Canceling an invitation:**
```
DELETE /api/v1/admin/invitations/{id}
```

**Getting pending invitations:**
```
GET /api/v1/admin/invitations/pending
```

## Architecture

```
Admin Panel (Frontend)
        ↓
POST /api/v1/admin/invitations/send
        ↓
AdminManagementHandler (handler)
        ↓
AdminRepository (database)
        ↓
EmailService interface
        ↓
GmailService implementation
        ↓
Gmail SMTP server
        ↓
Recipient email inbox
```

All email operations are **asynchronous** (non-blocking), so API responses return immediately while emails send in the background.
