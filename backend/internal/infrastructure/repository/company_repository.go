package repository

import (
	"fmt"
	"sync"

	"nepalibazzar-yorleek/internal/domain"
)

// InMemoryCompanyRepository implements CompanyRepository interface
type InMemoryCompanyRepository struct {
	companies map[string]*domain.Company
	mu        sync.RWMutex
}

// NewInMemoryCompanyRepository creates a new in-memory company repository
func NewInMemoryCompanyRepository() *InMemoryCompanyRepository {
	return &InMemoryCompanyRepository{
		companies: make(map[string]*domain.Company),
	}
}

// SaveCompany creates a new company
func (r *InMemoryCompanyRepository) SaveCompany(company *domain.Company) error {
	if company == nil {
		return fmt.Errorf("company cannot be nil")
	}
	if company.ID == "" {
		return fmt.Errorf("company ID is required")
	}
	if company.Name == "" {
		return fmt.Errorf("company name is required")
	}
	if company.RegistrationNumber == "" {
		return fmt.Errorf("company registration number is required")
	}
	if company.UserID == "" {
		return fmt.Errorf("company user ID is required")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.companies[company.ID]; exists {
		return fmt.Errorf("company with ID %s already exists", company.ID)
	}

	r.companies[company.ID] = company
	return nil
}

// GetCompanyByID retrieves a company by ID
func (r *InMemoryCompanyRepository) GetCompanyByID(id string) (*domain.Company, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	if company, exists := r.companies[id]; exists {
		return company, nil
	}
	return nil, fmt.Errorf("company not found: %s", id)
}

// GetCompanyByUserID retrieves a company by user ID
func (r *InMemoryCompanyRepository) GetCompanyByUserID(userID string) (*domain.Company, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	for _, company := range r.companies {
		if company.UserID == userID {
			return company, nil
		}
	}
	return nil, fmt.Errorf("company not found for user: %s", userID)
}

// GetCompanyByRegistrationNumber retrieves a company by registration number
func (r *InMemoryCompanyRepository) GetCompanyByRegistrationNumber(regNumber string) (*domain.Company, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	for _, company := range r.companies {
		if company.RegistrationNumber == regNumber {
			return company, nil
		}
	}
	return nil, fmt.Errorf("company not found for registration number: %s", regNumber)
}

// ListAllCompanies retrieves all companies
func (r *InMemoryCompanyRepository) ListAllCompanies() ([]*domain.Company, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	companies := make([]*domain.Company, 0, len(r.companies))
	for _, company := range r.companies {
		companies = append(companies, company)
	}
	return companies, nil
}

// UpdateCompany updates an existing company
func (r *InMemoryCompanyRepository) UpdateCompany(company *domain.Company) error {
	if company == nil {
		return fmt.Errorf("company cannot be nil")
	}
	if company.ID == "" {
		return fmt.Errorf("company ID is required")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.companies[company.ID]; !exists {
		return fmt.Errorf("company not found: %s", company.ID)
	}

	r.companies[company.ID] = company
	return nil
}

// DeleteCompany removes a company
func (r *InMemoryCompanyRepository) DeleteCompany(id string) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.companies[id]; !exists {
		return fmt.Errorf("company not found: %s", id)
	}

	delete(r.companies, id)
	return nil
}

// Wrapper methods for handler compatibility

// Save is a wrapper for SaveCompany
func (r *InMemoryCompanyRepository) Save(company *domain.Company) error {
	return r.SaveCompany(company)
}

// GetByID is a wrapper for GetCompanyByID
func (r *InMemoryCompanyRepository) GetByID(id string) (*domain.Company, error) {
	return r.GetCompanyByID(id)
}

// List is a wrapper for ListAllCompanies
func (r *InMemoryCompanyRepository) List() ([]*domain.Company, error) {
	return r.ListAllCompanies()
}

// Update is a wrapper for UpdateCompany
func (r *InMemoryCompanyRepository) Update(company *domain.Company) error {
	return r.UpdateCompany(company)
}

// Delete is a wrapper for DeleteCompany
func (r *InMemoryCompanyRepository) Delete(id string) error {
	return r.DeleteCompany(id)
}
