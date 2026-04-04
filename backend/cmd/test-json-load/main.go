package main

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"log"

	"nepalibazzar-yorleek/internal/domain"
)

func main() {
	// Load products.json directly
	data, err := ioutil.ReadFile("data/products.json")
	if err != nil {
		log.Fatalf("Failed to read file: %v", err)
	}

	var products map[string]*domain.Product
	if err := json.Unmarshal(data, &products); err != nil {
		log.Fatalf("Failed to unmarshal: %v", err)
	}

	fmt.Printf("✅ Loaded %d products from JSON\n\n", len(products))

	// Find the Silk Thread Embroidered Pillow product
	var targetProduct *domain.Product
	for _, p := range products {
		if p.Title == "Silk Thread Embroidered Pillow" {
			targetProduct = p
			break
		}
	}

	if targetProduct == nil {
		fmt.Println("❌ Could not find target product")
		return
	}

	fmt.Println("📦 Silk Thread Embroidered Pillow:")
	fmt.Printf("  ID: %s\n", targetProduct.ID)
	fmt.Printf("  Title: %s\n", targetProduct.Title)
	fmt.Printf("  SellerID: '%s'\n", targetProduct.SellerID)
	fmt.Printf("  Price: %.2f\n", targetProduct.BasePriceNPL)
	fmt.Printf("  Stock: %d\n", targetProduct.QuantityAvailable)

	// Now simulate what the API response would look like
	fmt.Println("\n📡 API Response (simulated):")
	apiResponse := map[string]interface{}{
		"id":        targetProduct.ID,
		"name":      targetProduct.Title,
		"seller_id": targetProduct.SellerID,
		"price":     targetProduct.BasePriceNPL,
		"stock":     targetProduct.QuantityAvailable,
	}

	responseJSON, _ := json.MarshalIndent(apiResponse, "", "  ")
	fmt.Println(string(responseJSON))
}
