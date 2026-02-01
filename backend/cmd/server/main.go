package main

import (
	"fmt"
	"log"
	"net/http"
	"os"

	"nepalibazzar-yorleek/internal/presentation/middleware"
	"nepalibazzar-yorleek/internal/presentation/routes"

	"github.com/gin-gonic/gin"
)

func main() {
	// Load environment
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	// Setup Gin router
	router := gin.Default()

	// Global middleware
	router.Use(middleware.CORSMiddleware())

	// Health check endpoint
	router.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status":  "healthy",
			"version": "1.0.0",
		})
	})

	// Register routes
	routes.RegisterRoutes(router)

	// Start server
	addr := fmt.Sprintf(":%s", port)
	log.Printf("Server starting on %s", addr)
	if err := router.Run(addr); err != nil {
		log.Fatalf("Server error: %v", err)
	}
}
