package email

// EmailService is the interface for sending emails
// This allows different implementations (Gmail, Mailgun, SendinBlue, etc.)
type EmailService interface {
	SendAdminInvitation(data AdminInvitationEmail) error
	ResendAdminInvitationEmail(data AdminInvitationEmail) error
	IsEnabled() bool
}

// AdminInvitationEmail represents an admin invitation email
type AdminInvitationEmail struct {
	ToEmail         string
	ToName          string
	InvitationCode  string
	RegistrationURL string
	RoleName        string
	ExpiresAt       string
	InvitedBy       string
}

// NewEmailService creates a new email service using Gmail SMTP
// Can be extended to support other providers by reading an environment variable
// Example: EMAIL_PROVIDER=gmail, mailgun, sendinblue
func NewEmailService() EmailService {
	return NewGmailService()
}
