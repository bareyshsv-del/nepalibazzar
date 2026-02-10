package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"

	"nepalibazzar-yorleek/internal/infrastructure/repository"
	"nepalibazzar-yorleek/internal/infrastructure/seeder"
	"nepalibazzar-yorleek/internal/presentation/middleware"
	"nepalibazzar-yorleek/internal/presentation/routes"

	"github.com/gin-gonic/gin"
)

func main() {
	// Get the directory of the executable
	exePath, err := os.Executable()
	if err != nil {
		log.Fatalf("Failed to get executable path: %v", err)
	}
	exeDir := filepath.Dir(exePath)
	workDir := filepath.Dir(exeDir) // Go up from bin/ to backend/

	// Set working directory
	if err := os.Chdir(workDir); err != nil {
		log.Fatalf("Failed to change working directory: %v", err)
	}

	// Log working directory for debugging
	cwd, _ := os.Getwd()
	log.Printf("Working directory set to: %s", cwd)

	// Load environment
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	// Setup Gin router
	router := gin.Default()

	// Global middleware
	router.Use(middleware.CORSMiddleware())

	// Serve static files for uploads
	router.Static("/uploads", "./uploads")

	// Health check endpoint
	router.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status":  "healthy",
			"version": "1.0.0",
		})
	})

	// ============================================
	// INITIALIZE REPOSITORIES
	// ============================================
	log.Println("Initializing repositories...")
	productRepo := repository.NewInMemoryProductRepository()
	companyRepo := repository.NewInMemoryCompanyRepository()
	categoryRepo := repository.NewInMemoryCategoryRepository()

	// ============================================
	// LOAD SEED DATA
	// ============================================
	log.Println("\nLoading seed data...")

	// Load category seed data
	if err := seeder.SeedDatabase(categoryRepo, "seeds/categories_seed.json"); err != nil {
		log.Printf("Error loading category seed data: %v", err)
	}

	// Load company seed data
	if err := seeder.SeedCompanies(companyRepo, "seeds/vendors_seed.json"); err != nil {
		log.Printf("Error loading company seed data: %v", err)
	}

	// Load product seed data from seed file first
	if err := seeder.SeedProducts(productRepo, "seeds/products_seed.json"); err != nil {
		log.Printf("Error loading product seed data: %v", err)
	}

	// Load any persisted products from previous sessions
	if err := productRepo.LoadFromFile("data/products.json"); err != nil {
		log.Printf("Error loading persisted products: %v", err)
	}

	log.Println("Seed data loading complete\n")

	// Register routes with seeded repositories
	routes.RegisterRoutes(router, productRepo, companyRepo, categoryRepo)

	// Start server
	addr := fmt.Sprintf(":%s", port)
	log.Printf("Server starting on %s", addr)
	if err := router.Run(addr); err != nil {
		log.Fatalf("Server error: %v", err)
	}
}
