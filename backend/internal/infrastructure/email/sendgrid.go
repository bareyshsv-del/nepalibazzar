package email

// DEPRECATED: This file is no longer used.
// Email functionality has been moved to gmail.go using Gmail SMTP (free service).
// SendGrid dependency has been removed to reduce costs.
//
// To add support for additional email providers in the future:
// 1. Create a new file (e.g., mailgun.go, sendgrid_v2.go)
// 2. Implement the EmailService interface defined in service.go
// 3. Add a factory function and update NewEmailService() in service.go to support provider selection
