package repository

import (
	"encoding/json"
	"errors"
	"io/ioutil"
	"log"
	"sync"

	"nepalibazzar-yorleek/internal/domain"
)

// InMemoryProductRepository is an in-memory implementation of ProductRepository
type InMemoryProductRepository struct {
	products map[string]*domain.Product
	mu       sync.RWMutex
}

// NewInMemoryProductRepository creates a new in-memory product repository
func NewInMemoryProductRepository() *InMemoryProductRepository {
	return &InMemoryProductRepository{
		products: make(map[string]*domain.Product),
	}
}

// SaveProduct saves a product
func (r *InMemoryProductRepository) SaveProduct(product *domain.Product) error {
	if product == nil {
		return errors.New("product cannot be nil")
	}

	if product.ID == "" {
		return errors.New("product ID cannot be empty")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	r.products[product.ID] = product
	return nil
}

// GetProductByID retrieves a product by ID
func (r *InMemoryProductRepository) GetProductByID(id string) (*domain.Product, error) {
	if id == "" {
		return nil, errors.New("product ID cannot be empty")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	product, exists := r.products[id]
	if !exists {
		return nil, errors.New("product not found")
	}

	return product, nil
}

// ListProductsBySeller retrieves all products by seller
func (r *InMemoryProductRepository) ListProductsBySeller(sellerID string) ([]*domain.Product, error) {
	if sellerID == "" {
		return nil, errors.New("seller ID cannot be empty")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	var products []*domain.Product
	for _, product := range r.products {
		if product.SellerID == sellerID {
			products = append(products, product)
		}
	}

	return products, nil
}

// ListProductsByCategory retrieves all products by category
func (r *InMemoryProductRepository) ListProductsByCategory(categoryID string) ([]*domain.Product, error) {
	if categoryID == "" {
		return nil, errors.New("category ID cannot be empty")
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	var products []*domain.Product
	for _, product := range r.products {
		if product.PrimaryCategoryID == categoryID {
			products = append(products, product)
		}
	}

	return products, nil
}

// ListAllProducts retrieves all products
func (r *InMemoryProductRepository) ListAllProducts() ([]*domain.Product, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var products []*domain.Product
	for _, product := range r.products {
		products = append(products, product)
	}

	return products, nil
}

// UpdateProduct updates a product
func (r *InMemoryProductRepository) UpdateProduct(product *domain.Product) error {
	if product == nil {
		return errors.New("product cannot be nil")
	}

	if product.ID == "" {
		return errors.New("product ID cannot be empty")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.products[product.ID]; !exists {
		return errors.New("product not found")
	}

	r.products[product.ID] = product
	return nil
}

// DeleteProduct deletes a product
func (r *InMemoryProductRepository) DeleteProduct(id string) error {
	if id == "" {
		return errors.New("product ID cannot be empty")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.products[id]; !exists {
		return errors.New("product not found")
	}

	delete(r.products, id)
	return nil
}

// SaveToFile persists products to a JSON file
func (r *InMemoryProductRepository) SaveToFile(filePath string) error {
	r.mu.RLock()
	defer r.mu.RUnlock()

	log.Printf("💾 SaveToFile called with path: %s (total products: %d)", filePath, len(r.products))

	data, err := json.MarshalIndent(r.products, "", "  ")
	if err != nil {
		log.Printf("❌ JSON marshal error: %v", err)
		return err
	}

	log.Printf("📝 Marshaled JSON size: %d bytes", len(data))

	if err := ioutil.WriteFile(filePath, data, 0644); err != nil {
		log.Printf("❌ WriteFile error: %v", err)
		return err
	}

	log.Printf("✅ Products persisted to %s", filePath)
	return nil
}

// LoadFromFile loads products from a JSON file
func (r *InMemoryProductRepository) LoadFromFile(filePath string) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	data, err := ioutil.ReadFile(filePath)
	if err != nil {
		// File doesn't exist yet, that's OK
		return nil
	}

	var products map[string]*domain.Product
	if err := json.Unmarshal(data, &products); err != nil {
		log.Printf("⚠ Warning: Could not load products from file: %v", err)
		return nil
	}

	r.products = products
	log.Printf("✅ Loaded %d products from %s", len(products), filePath)
	return nil
}
