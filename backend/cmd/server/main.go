package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"

	"nepalibazzar-yorleek/internal/infrastructure/auth"
	"nepalibazzar-yorleek/internal/infrastructure/database"
	"nepalibazzar-yorleek/internal/infrastructure/repository"
	"nepalibazzar-yorleek/internal/infrastructure/seeder"
	"nepalibazzar-yorleek/internal/presentation/middleware"
	"nepalibazzar-yorleek/internal/presentation/routes"
	"nepalibazzar-yorleek/internal/storage"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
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

	// Load environment variables from .env file
	// This is optional - if .env doesn't exist, it will be skipped
	if err := godotenv.Load(); err != nil {
		log.Printf("Note: No .env file found or error loading it (optional): %v", err)
	}

	// ============================================
	// INITIALIZE DATABASE
	// ============================================
	log.Println("\nInitializing database...")
	if err := database.InitDB(); err != nil {
		log.Fatalf("Database initialization failed: %v", err)
	}
	defer database.CloseDB()

	// Run migrations
	if err := database.RunMigrations(); err != nil {
		log.Fatalf("Running migrations failed: %v", err)
	}

	// ============================================
	// INITIALIZE AUTHENTICATION
	// ============================================
	auth.Init() // Load JWT secret from environment

	// Load environment
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	// Setup Gin router
	router := gin.Default()

	// Global middleware
	router.Use(middleware.CORSMiddleware())

	// Serve static files for uploads - use absolute path for reliability
	uploadsPath := filepath.Join(workDir, "uploads")
	log.Printf("📁 Serving static files from: %s\n", uploadsPath)
	router.Static("/uploads", uploadsPath)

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

	// ============================================
	// INITIALIZE GOOGLE CLOUD STORAGE
	// ============================================
	var gcsClient *storage.GCSClient
	gcsBucket := os.Getenv("GCS_BUCKET_NAME")
	gcsProject := os.Getenv("GCP_PROJECT_ID")

	if gcsBucket != "" && gcsProject != "" {
		log.Printf("Initializing Google Cloud Storage (bucket: %s, project: %s)...", gcsBucket, gcsProject)
		ctx, cancel := context.WithTimeout(context.Background(), 30*10) // Short timeout for initialization
		gcsClient, err = storage.NewGCSClient(ctx, gcsProject, gcsBucket, "")
		cancel()
		if err != nil {
			log.Printf("⚠️  Warning: Failed to initialize GCS: %v. Image uploads will use local storage only.", err)
		} else {
			log.Println("✅ Google Cloud Storage initialized successfully")
		}
	} else {
		log.Println("📢 GCS_BUCKET_NAME or GCP_PROJECT_ID not configured. Image uploads will use local storage only.")
	}

	// Register routes with seeded repositories and GCS client
	routes.RegisterRoutes(router, productRepo, companyRepo, categoryRepo, gcsClient)

	// Start server
	addr := fmt.Sprintf(":%s", port)
	log.Printf("Server starting on %s", addr)
	if err := router.Run(addr); err != nil {
		log.Fatalf("Server error: %v", err)
	}
}
