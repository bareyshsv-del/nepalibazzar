package main

type Config struct {
	Port               string
	Environment        string
	DatabaseURL        string
	JWTSecret          string
	JWTExpiryHours     int
	RedisHost          string
	RedisPort          string
	ProjectID          string
	Region             string
	ProductsBucket     string
	DocumentsBucket    string
	AdminReportsBucket string
	StripeAPIKey       string
	MailgunAPIKey      string
	MailgunDomain      string
	LogLevel           string
	EnableTracing      bool
}

// This is a stub - actual implementation in infrastructure/config.go
