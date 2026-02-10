package repository

import (
	"fmt"
	"sync"

	"nepalibazzar-yorleek/internal/domain"
)

// InMemoryCraftsmanRepository implements CraftsmanRepository interface
type InMemoryCraftsmanRepository struct {
	craftsmen map[string]*domain.Craftsman
	mu        sync.RWMutex
}

// NewInMemoryCraftsmanRepository creates a new in-memory craftsman repository
func NewInMemoryCraftsmanRepository() *InMemoryCraftsmanRepository {
	return &InMemoryCraftsmanRepository{
		craftsmen: make(map[string]*domain.Craftsman),
	}
}

// Save creates a new craftsman
func (r *InMemoryCraftsmanRepository) SaveCraftsman(craftsman *domain.Craftsman) error {
	if craftsman == nil {
		return fmt.Errorf("craftsman cannot be nil")
	}
	if craftsman.ID == "" {
		return fmt.Errorf("craftsman ID is required")
	}
	if craftsman.Name == "" {
		return fmt.Errorf("craftsman name is required")
	}
	if craftsman.UserID == "" {
		return fmt.Errorf("craftsman user ID is required")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.craftsmen[craftsman.ID]; exists {
		return fmt.Errorf("craftsman with ID %s already exists", craftsman.ID)
	}

	r.craftsmen[craftsman.ID] = craftsman
	return nil
}

// GetByID retrieves a craftsman by ID
func (r *InMemoryCraftsmanRepository) GetCraftsmanByID(id string) (*domain.Craftsman, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	if craftsman, exists := r.craftsmen[id]; exists {
		return craftsman, nil
	}
	return nil, fmt.Errorf("craftsman not found: %s", id)
}

// GetByUserID retrieves a craftsman by user ID
func (r *InMemoryCraftsmanRepository) GetCraftsmanByUserID(userID string) (*domain.Craftsman, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	for _, craftsman := range r.craftsmen {
		if craftsman.UserID == userID {
			return craftsman, nil
		}
	}
	return nil, fmt.Errorf("craftsman not found for user: %s", userID)
}

// GetAll retrieves all craftsmen
func (r *InMemoryCraftsmanRepository) ListAllCraftsmen() ([]*domain.Craftsman, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	craftsmen := make([]*domain.Craftsman, 0, len(r.craftsmen))
	for _, c := range r.craftsmen {
		craftsmen = append(craftsmen, c)
	}
	return craftsmen, nil
}

// GetBySpecialization retrieves craftsmen by specialization
func (r *InMemoryCraftsmanRepository) ListCraftsmenBySpecialization(specialization string) ([]*domain.Craftsman, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.Craftsman
	for _, craftsman := range r.craftsmen {
		for _, spec := range craftsman.SpecializedIn {
			if spec == specialization {
				result = append(result, craftsman)
				break
			}
		}
	}
	return result, nil
}

// Update updates an existing craftsman
func (r *InMemoryCraftsmanRepository) UpdateCraftsman(craftsman *domain.Craftsman) error {
	if craftsman == nil {
		return fmt.Errorf("craftsman cannot be nil")
	}
	if craftsman.ID == "" {
		return fmt.Errorf("craftsman ID is required")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.craftsmen[craftsman.ID]; !exists {
		return fmt.Errorf("craftsman not found: %s", craftsman.ID)
	}

	r.craftsmen[craftsman.ID] = craftsman
	return nil
}

// Delete removes a craftsman
func (r *InMemoryCraftsmanRepository) DeleteCraftsman(id string) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.craftsmen[id]; !exists {
		return fmt.Errorf("craftsman not found: %s", id)
	}

	delete(r.craftsmen, id)
	return nil
}

// Search searches craftsmen by criteria
func (r *InMemoryCraftsmanRepository) SearchCraftsmen(criteria map[string]interface{}) ([]*domain.Craftsman, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var results []*domain.Craftsman

	for _, craftsman := range r.craftsmen {
		matches := true

		if name, ok := criteria["name"]; ok {
			if craftsman.Name != name {
				matches = false
			}
		}

		if status, ok := criteria["status"]; ok {
			if craftsman.Status != domain.CraftsmanStatus(status.(string)) {
				matches = false
			}
		}

		if verified, ok := criteria["verified"]; ok {
			isVerified := craftsman.IsVerified()
			if isVerified != verified.(bool) {
				matches = false
			}
		}

		if matches {
			results = append(results, craftsman)
		}
	}

	return results, nil
}

// Wrapper methods for handler compatibility

// Save is a wrapper for SaveCraftsman
func (r *InMemoryCraftsmanRepository) Save(craftsman *domain.Craftsman) error {
	return r.SaveCraftsman(craftsman)
}

// GetByID is a wrapper for GetCraftsmanByID
func (r *InMemoryCraftsmanRepository) GetByID(id string) (*domain.Craftsman, error) {
	return r.GetCraftsmanByID(id)
}

// List is a wrapper for ListAllCraftsmen
func (r *InMemoryCraftsmanRepository) List() ([]*domain.Craftsman, error) {
	return r.ListAllCraftsmen()
}

// Update is a wrapper for UpdateCraftsman
func (r *InMemoryCraftsmanRepository) Update(craftsman *domain.Craftsman) error {
	return r.UpdateCraftsman(craftsman)
}

// Delete is a wrapper for DeleteCraftsman
func (r *InMemoryCraftsmanRepository) Delete(id string) error {
	return r.DeleteCraftsman(id)
}
