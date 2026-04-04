package email

// This file is deprecated. Email service has been moved to Gmail SMTP.
// See gmail.go for the current implementation.
// SendGrid support has been replaced with Gmail SMTP (free, no monthly costs).
//
// To add a new email provider:
// 1. Create a new file (e.g., mailgun.go)
// 2. Implement the EmailService interface (SendAdminInvitation, ResendAdminInvitationEmail, IsEnabled)
// 3. Add a factory function like NewGmailService()
// 4. Update NewEmailService() in service.go to return the desired provider based on an env var
