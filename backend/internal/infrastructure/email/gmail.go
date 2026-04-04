package email

import (
	"fmt"
	"log"
	"net/smtp"
	"os"
)

// GmailService implements EmailService using Gmail SMTP
type GmailService struct {
	smtpHost    string
	smtpPort    string
	fromEmail   string
	fromName    string
	appPassword string
	enabled     bool
}

// NewGmailService creates a new Gmail SMTP email service
func NewGmailService() EmailService {
	fromEmail := os.Getenv("GMAIL_FROM_EMAIL")
	appPassword := os.Getenv("GMAIL_APP_PASSWORD")

	// If no credentials, disable email service
	if fromEmail == "" || appPassword == "" {
		log.Println("⚠️  GMAIL_FROM_EMAIL or GMAIL_APP_PASSWORD not set - email sending disabled")
		log.Println("   To enable: set GMAIL_FROM_EMAIL and GMAIL_APP_PASSWORD environment variables")
		return &GmailService{enabled: false}
	}

	fromName := os.Getenv("GMAIL_FROM_NAME")
	if fromName == "" {
		fromName = "Nepal Bazaar Admin"
	}

	service := &GmailService{
		smtpHost:    "smtp.gmail.com",
		smtpPort:    "587",
		fromEmail:   fromEmail,
		fromName:    fromName,
		appPassword: appPassword,
		enabled:     true,
	}

	log.Printf("✅ Gmail SMTP email service initialized")
	log.Printf("   From: %s <%s>", fromName, fromEmail)
	log.Printf("   SMTP: %s:%s", service.smtpHost, service.smtpPort)

	return service
}

// IsEnabled returns whether the email service is enabled
func (g *GmailService) IsEnabled() bool {
	return g.enabled
}

// SendAdminInvitation sends an admin invitation email via Gmail
func (g *GmailService) SendAdminInvitation(data AdminInvitationEmail) error {
	if !g.enabled {
		log.Printf("⚠️  Email service disabled - skipping email for: %s", data.ToEmail)
		return nil
	}

	subject := "Nepal Bazaar - Admin Invitation"

	// HTML email template
	htmlContent := g.getAdminInvitationHTML(data)

	// Plain text fallback
	textContent := g.getAdminInvitationText(data)

	// Send the email
	if err := g.sendEmail(data.ToEmail, data.ToName, subject, textContent, htmlContent); err != nil {
		log.Printf("❌ Failed to send admin invitation email: %v", err)
		return err
	}

	log.Printf("✅ Admin invitation email sent to: %s", data.ToEmail)
	return nil
}

// ResendAdminInvitationEmail sends a resend admin invitation email via Gmail
func (g *GmailService) ResendAdminInvitationEmail(data AdminInvitationEmail) error {
	if !g.enabled {
		log.Printf("⚠️  Email service disabled - skipping resend email for: %s", data.ToEmail)
		return nil
	}

	subject := "Nepal Bazaar - Admin Invitation (Resent)"

	htmlContent := g.getResendInvitationHTML(data)
	textContent := g.getResendInvitationText(data)

	// Send the email
	if err := g.sendEmail(data.ToEmail, data.ToName, subject, textContent, htmlContent); err != nil {
		log.Printf("❌ Failed to send resend invitation email: %v", err)
		return err
	}

	log.Printf("✅ Resend invitation email sent to: %s", data.ToEmail)
	return nil
}

// sendEmail sends an email via Gmail SMTP
func (g *GmailService) sendEmail(toEmail, toName, subject, textContent, htmlContent string) error {
	// Gmail SMTP authentication
	auth := smtp.PlainAuth("", g.fromEmail, g.appPassword, g.smtpHost)

	// Build email headers
	headers := fmt.Sprintf(
		"From: %s <%s>\r\nTo: %s\r\nSubject: %s\r\nMIME-Version: 1.0\r\nContent-Type: multipart/alternative; boundary=\"boundary123\"\r\n\r\n",
		g.fromName, g.fromEmail, toEmail, subject,
	)

	// Build message body with both plain text and HTML
	body := fmt.Sprintf(
		`--%s
Content-Type: text/plain; charset="UTF-8"
Content-Transfer-Encoding: 7bit

%s
--%s
Content-Type: text/html; charset="UTF-8"
Content-Transfer-Encoding: 7bit

%s
--%s--
`,
		"boundary123", textContent, "boundary123", htmlContent, "boundary123",
	)

	message := headers + body

	// Send email via Gmail SMTP
	addr := fmt.Sprintf("%s:%s", g.smtpHost, g.smtpPort)
	err := smtp.SendMail(addr, auth, g.fromEmail, []string{toEmail}, []byte(message))
	if err != nil {
		return fmt.Errorf("failed to send email via Gmail SMTP: %w", err)
	}

	return nil
}

// getAdminInvitationHTML returns the HTML template for admin invitation
func (g *GmailService) getAdminInvitationHTML(data AdminInvitationEmail) string {
	return fmt.Sprintf(`<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .content { margin-bottom: 20px; }
        .button { display: inline-block; background-color: #3b82f6; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0; }
        .code-box { background-color: #f0f0f0; padding: 15px; border-radius: 5px; margin: 20px 0; font-family: monospace; }
        .footer { font-size: 12px; color: #666; border-top: 1px solid #ddd; padding-top: 20px; }
        .expires { color: #dc2626; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Welcome to Nepal Bazaar Admin</h2>
        </div>

        <div class="content">
            <p>Hello,</p>
            <p>You have been invited to join the Nepal Bazaar Admin Panel as a <strong>%s</strong>.</p>
            
            <p>Invited by: <strong>%s</strong></p>

            <h3>Your Invitation Code</h3>
            <div class="code-box">
                %s
            </div>

            <p>Use this code to complete your registration:</p>
            <a href="%s" class="button">Complete Registration</a>

            <p>Or copy and paste this URL in your browser:</p>
            <p style="word-break: break-all; background-color: #f0f0f0; padding: 10px; border-radius: 5px;">
                %s
            </p>

            <p class="expires">⏰ This invitation expires on %s</p>

            <h3>Next Steps</h3>
            <ol>
                <li>Click the "Complete Registration" button above</li>
                <li>Enter your password and full name</li>
                <li>Log in to the Nepal Bazaar Admin Panel</li>
            </ol>
        </div>

        <div class="footer">
            <p>If you did not expect this invitation, please ignore this email.</p>
            <p>© 2026 Nepal Bazaar. All rights reserved.</p>
        </div>
    </div>
</body>
</html>`,
		data.RoleName, data.InvitedBy, data.InvitationCode, data.RegistrationURL, data.RegistrationURL, data.ExpiresAt,
	)
}

// getAdminInvitationText returns the plain text template for admin invitation
func (g *GmailService) getAdminInvitationText(data AdminInvitationEmail) string {
	return fmt.Sprintf(`Welcome to Nepal Bazaar Admin

You have been invited to join the Nepal Bazaar Admin Panel as a %s.

Invited by: %s

Your Invitation Code:
%s

Registration URL:
%s

This invitation expires on %s

Complete your registration using the link above.

If you did not expect this invitation, please ignore this email.

© 2026 Nepal Bazaar. All rights reserved.`,
		data.RoleName, data.InvitedBy, data.InvitationCode, data.RegistrationURL, data.ExpiresAt,
	)
}

// getResendInvitationHTML returns the HTML template for resend invitation
func (g *GmailService) getResendInvitationHTML(data AdminInvitationEmail) string {
	return fmt.Sprintf(`<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .content { margin-bottom: 20px; }
        .button { display: inline-block; background-color: #3b82f6; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0; }
        .code-box { background-color: #f0f0f0; padding: 15px; border-radius: 5px; margin: 20px 0; font-family: monospace; }
        .footer { font-size: 12px; color: #666; border-top: 1px solid #ddd; padding-top: 20px; }
        .expires { color: #dc2626; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Nepal Bazaar Admin Invitation (Resent)</h2>
        </div>

        <div class="content">
            <p>Hello,</p>
            <p>Your admin invitation link has been resent. Here is your new invitation code:</p>

            <h3>Your Invitation Code</h3>
            <div class="code-box">
                %s
            </div>

            <a href="%s" class="button">Complete Registration</a>

            <p class="expires">⏰ This invitation expires on %s</p>

            <p>If you have any questions, please contact your administrator.</p>
        </div>

        <div class="footer">
            <p>© 2026 Nepal Bazaar. All rights reserved.</p>
        </div>
    </div>
</body>
</html>`,
		data.InvitationCode, data.RegistrationURL, data.ExpiresAt,
	)
}

// getResendInvitationText returns the plain text template for resend invitation
func (g *GmailService) getResendInvitationText(data AdminInvitationEmail) string {
	return fmt.Sprintf(`Nepal Bazaar Admin Invitation (Resent)

Your Invitation Code:
%s

Registration URL:
%s

This invitation expires on %s

If you have any questions, please contact your administrator.

© 2026 Nepal Bazaar. All rights reserved.`,
		data.InvitationCode, data.RegistrationURL, data.ExpiresAt,
	)
}
