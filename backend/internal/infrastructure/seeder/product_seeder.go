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

// ProductSeedData represents the JSON structure for product seed data
type ProductSeedData struct {
	Version     string        `json:"version"`
	Description string        `json:"description"`
	CreatedAt   string        `json:"createdAt"`
	Products    []ProductNode `json:"products"`
}

// ProductNode represents a product in the seed data
type ProductNode struct {
	Title             string   `json:"title"`
	Description       string   `json:"description"`
	BasePriceUSD      float64  `json:"basePriceUSD"`
	QuantityAvailable int      `json:"quantityAvailable"`
	Tags              []string `json:"tags"`
	Keywords          []string `json:"keywords"`
	IsActive          bool     `json:"isActive"`
	DisplayOrder      int      `json:"displayOrder"`
	MinimumOrderQty   int      `json:"minimumOrderQty"`
	ShippingWeightKg  float64  `json:"shippingWeightKg"`
	MainPhotoUrl      string   `json:"mainPhotoUrl"`
	CategoryID        string   `json:"primaryCategoryId"`
}

// SeedProducts loads product seed data into the repository
func SeedProducts(productRepo *repository.InMemoryProductRepository, seedFilePath string) error {
	// Check if seed file exists
	if _, err := os.Stat(seedFilePath); os.IsNotExist(err) {
		log.Printf("⊘ Product seed file not found: %s (skipping product seeding)", seedFilePath)
		return nil
	}

	// Read seed data file
	content, err := ioutil.ReadFile(seedFilePath)
	if err != nil {
		return fmt.Errorf("failed to read product seed file: %w", err)
	}

	var seedData ProductSeedData
	if err := json.Unmarshal(content, &seedData); err != nil {
		return fmt.Errorf("failed to parse product seed file: %w", err)
	}

	log.Printf("Loading %d products from seed data", len(seedData.Products))

	// Insert products
	for i, productNode := range seedData.Products {
		product := &domain.Product{
			ID:                uuid.New().String(),
			SellerID:          uuid.New().String(), // Generate a random seller ID
			Title:             productNode.Title,
			Description:       productNode.Description,
			BasePriceNPL:      productNode.BasePriceUSD,
			Currency:          "USD",
			QuantityAvailable: productNode.QuantityAvailable,
			PrimaryCategoryID: productNode.CategoryID,
			Tags:              productNode.Tags,
			ThumbnailURL:      &productNode.MainPhotoUrl,
			IsLimitedEdition:  false,
			Status:            domain.ProductStatusActive,
			IsFeatured:        (i%3 == 0), // Every 3rd product is featured
			CreatedAt:         time.Now(),
			UpdatedAt:         time.Now(),
		}

		if err := productRepo.SaveProduct(product); err != nil {
			return fmt.Errorf("failed to create product %q: %w", productNode.Title, err)
		}

		log.Printf("  ✓ Created product: %s ($%.2f USD)", product.Title, product.BasePriceNPL)
	}

	log.Printf("✓ Loaded %d products successfully", len(seedData.Products))
	return nil
}
