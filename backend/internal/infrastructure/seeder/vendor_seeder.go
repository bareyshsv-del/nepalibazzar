package seeder

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"log"
	"os"
	"time"

	"nepalibazzar-yorleek/internal/domain"
	"nepalibazzar-yorleek/internal/infrastructure/repository"

	"github.com/google/uuid"
)

// CompanySeedData represents the JSON structure for company seed data
type CompanySeedData struct {
	Version     string        `json:"version"`
	Description string        `json:"description"`
	CreatedAt   string        `json:"createdAt"`
	Companies   []CompanyNode `json:"vendors"`
}

// CompanyNode represents a company in the seed data
type CompanyNode struct {
	Name               string `json:"name"`
	Email              string `json:"email"`
	PhoneNumber        string `json:"phoneNumber"`
	Address            string `json:"address"`
	City               string `json:"city"`
	Country            string `json:"country"`
	ZipCode            string `json:"postalCode"`
	RegistrationNumber string `json:"registrationNumber"`
	BusinessType       string `json:"businessType"`
	Description        string `json:"description"`
	LogoURL            string `json:"logoUrl"`
	WebsiteURL         string `json:"websiteUrl"`
}

// SeedCompanies loads company seed data into the repository
func SeedCompanies(companyRepo *repository.InMemoryCompanyRepository, seedFilePath string) error {
	// Check if seed file exists
	if _, err := os.Stat(seedFilePath); os.IsNotExist(err) {
		log.Printf("⊘ Company seed file not found: %s (skipping company seeding)", seedFilePath)
		return nil
	}

	// Read seed data file
	content, err := ioutil.ReadFile(seedFilePath)
	if err != nil {
		return fmt.Errorf("failed to read company seed file: %w", err)
	}

	var seedData CompanySeedData
	if err := json.Unmarshal(content, &seedData); err != nil {
		return fmt.Errorf("failed to parse company seed file: %w", err)
	}

	log.Printf("Loading %d companies from seed data", len(seedData.Companies))

	// Insert companies
	for _, companyNode := range seedData.Companies {
		companyType := domain.CompanyTypeTraditional
		switch companyNode.BusinessType {
		case "retail":
			companyType = domain.CompanyTypeRetail
		case "manufacturer":
			companyType = domain.CompanyTypeManufacturer
		case "services":
			companyType = domain.CompanyTypeServices
		default:
			companyType = domain.CompanyTypeOther
		}

		now := time.Now()
		company := &domain.Company{
			ID:                 uuid.New().String(),
			UserID:             uuid.New().String(),
			Name:               companyNode.Name,
			Email:              companyNode.Email,
			PhoneNumber:        companyNode.PhoneNumber,
			Address:            companyNode.Address,
			City:               companyNode.City,
			Country:            companyNode.Country,
			ZipCode:            companyNode.ZipCode,
			RegistrationNumber: companyNode.RegistrationNumber,
			BusinessType:       companyType,
			Description:        companyNode.Description,
			LogoURL:            &companyNode.LogoURL,
			Website:            &companyNode.WebsiteURL,
			Status:             domain.CompanyStatusVerified,
			VerifiedAt:         &now,
			CreatedAt:          now,
			UpdatedAt:          now,
		}

		if err := companyRepo.SaveCompany(company); err != nil {
			return fmt.Errorf("failed to create company %q: %w", companyNode.Name, err)
		}

		log.Printf("  ✓ Created company: %s (ID: %s)", company.Name, company.ID)
	}

	log.Printf("✓ Loaded %d companies successfully", len(seedData.Companies))
	return nil
}
