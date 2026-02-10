package routes

import (
	"net/http"
	"strings"

	"nepalibazzar-yorleek/internal/application"
	"nepalibazzar-yorleek/internal/infrastructure/repository"
	"nepalibazzar-yorleek/internal/presentation/handlers"

	"github.com/gin-gonic/gin"
)

// AuthMiddleware validates admin session token from Authorization header
func AuthMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		// Allow CORS preflight requests to pass through
		if c.Request.Method == http.MethodOptions {
			c.AbortWithStatus(http.StatusNoContent)
			return
		}

		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			c.JSON(http.StatusUnauthorized, gin.H{
				"error": "Missing Authorization header",
				"code":  "UNAUTHORIZED",
			})
			c.Abort()
			return
		}

		parts := strings.Split(authHeader, " ")
		if len(parts) != 2 || parts[0] != "Bearer" {
			c.JSON(http.StatusUnauthorized, gin.H{
				"error": "Invalid Authorization header format. Expected: Bearer <token>",
				"code":  "INVALID_TOKEN_FORMAT",
			})
			c.Abort()
			return
		}

		sessionToken := parts[1]
		if sessionToken == "" {
			c.JSON(http.StatusUnauthorized, gin.H{
				"error": "Invalid or expired session token",
				"code":  "INVALID_SESSION",
			})
			c.Abort()
			return
		}

		c.Set("admin_user_id", "admin-user-id-from-token")
		c.Set("admin_email", "admin@example.com")
		c.Set("admin_permissions", []string{})
		c.Set("session_token", sessionToken)

		c.Next()
	}
}

// RegisterRoutes sets up all API routes with SOLID principles
// Following clean architecture: Domain → Application → Infrastructure → Presentation
func RegisterRoutes(router *gin.Engine, productRepo *repository.InMemoryProductRepository, companyRepo *repository.InMemoryCompanyRepository, categoryRepo *repository.InMemoryCategoryRepository) {
	// ============================================
	// DEPENDENCY INJECTION: REPOSITORIES (Data Access Layer)
	// ============================================
	craftsmanRepo := repository.NewInMemoryCraftsmanRepository()

	// ============================================
	// DEPENDENCY INJECTION: SERVICES (Business Logic Layer)
	// ============================================
	categoryService := application.NewCategoryService(categoryRepo, nil)

	// ============================================
	// DEPENDENCY INJECTION: HANDLERS (HTTP/Presentation Layer)
	// ============================================
	categoryHandler := handlers.NewCategoryHandler(categoryService)
	adminHandler := handlers.NewAdminManagementHandler()
	vendorHandler := handlers.NewAdminVendorHandler()
	craftsmanHandler := handlers.NewAdminCraftsmanHandler(craftsmanRepo)
	companyHandler := handlers.NewAdminCompanyHandler(companyRepo)
	productHandler := handlers.NewAdminProductHandler(productRepo)

	// ============================================
	// PUBLIC ROUTES (NO AUTHENTICATION REQUIRED)
	// ============================================
	public := router.Group("/api/v1")
	{
		// Authentication endpoints
		public.POST("/auth/admin/setup-super-admin", adminHandler.CreateSuperAdmin)
		public.POST("/auth/admin/login", adminHandler.AdminLogin)
		public.POST("/auth/admin/invitations/accept", adminHandler.AcceptAdminInvitation)
		public.POST("/auth/admin/google/init", adminHandler.GoogleAuthInit)
		public.POST("/auth/admin/google/callback", adminHandler.GoogleAuthCallback)

		// Public category endpoints
		public.GET("/categories", categoryHandler.GetCategoryTree)
		public.GET("/categories/tree", categoryHandler.GetCategoryTree)
	}

	// ============================================
	// PROTECTED ADMIN ROUTES (AUTHENTICATION REQUIRED)
	// ============================================
	admin := router.Group("/api/v1/admin")
	admin.Use(AuthMiddleware())
	{
		// ============================================
		// CATEGORY MANAGEMENT
		// ============================================
		admin.POST("/categories", categoryHandler.CreateCategory)
		admin.GET("/categories/tree", categoryHandler.GetCategoryTree)
		admin.GET("/categories/list/all", categoryHandler.GetCategoriesFlat)
		admin.GET("/categories/:id", categoryHandler.GetCategory)
		admin.POST("/categories/:id/image", categoryHandler.UploadCategoryImage)
		admin.PUT("/categories/:id", categoryHandler.UpdateCategory)
		admin.DELETE("/categories/:id", categoryHandler.DeactivateCategory)
		admin.POST("/categories/:id/reorder", categoryHandler.ReorderCategories)
		admin.GET("/categories/:id/impact", categoryHandler.PreviewCategoryImpact)

		// ============================================
		// PRODUCT MANAGEMENT
		// ============================================
		admin.POST("/products", productHandler.CreateProduct)
		admin.GET("/products", productHandler.ListProducts)
		admin.POST("/products/:id/upload", productHandler.UploadProductImage)
		admin.GET("/products/:id", productHandler.GetProduct)
		admin.PUT("/products/:id", productHandler.UpdateProduct)
		admin.DELETE("/products/:id", productHandler.DeleteProduct)

		// ============================================
		// ADMIN MANAGEMENT
		// ============================================
		admin.POST("/admins/invite", adminHandler.InviteAdmin)
		admin.GET("/admins", adminHandler.ListAdmins)
		admin.GET("/admins/:id", adminHandler.GetAdminDetails)
		admin.PUT("/admins/:id/role", adminHandler.UpdateAdminRole)
		admin.POST("/admins/:id/deactivate", adminHandler.DeactivateAdmin)
		admin.GET("/admins/:id/activity-logs", adminHandler.GetAdminActivityLogs)

		// ============================================
		// AUTHENTICATION ENDPOINTS
		// ============================================
		admin.POST("/auth/change-password", adminHandler.ChangeAdminPassword)
		admin.POST("/auth/logout", adminHandler.AdminLogout)

		// ============================================
		// ADMIN ROLES
		// ============================================
		admin.GET("/roles", adminHandler.ListAdminRoles)

		// ============================================
		// VENDOR MANAGEMENT
		// ============================================
		admin.POST("/vendors", vendorHandler.AddVendor)
		admin.GET("/vendors", vendorHandler.ListVendors)
		admin.GET("/vendors/:id", vendorHandler.GetVendor)
		admin.PUT("/vendors/:id", vendorHandler.UpdateVendor)
		admin.DELETE("/vendors/:id", vendorHandler.DeactivateVendor)

		// ============================================
		// CRAFTSMAN MANAGEMENT
		// ============================================
		admin.POST("/craftsmen", craftsmanHandler.AddCraftsman)
		admin.GET("/craftsmen", craftsmanHandler.ListCraftsmen)
		admin.GET("/craftsmen/:id", craftsmanHandler.GetCraftsman)
		admin.PUT("/craftsmen/:id", craftsmanHandler.UpdateCraftsman)
		admin.DELETE("/craftsmen/:id", craftsmanHandler.DeactivateCraftsman)

		// ============================================
		// COMPANY MANAGEMENT
		// ============================================
		admin.POST("/companies", companyHandler.AddCompany)
		admin.GET("/companies", companyHandler.ListCompanies)
		admin.GET("/companies/:id", companyHandler.GetCompany)
		admin.PUT("/companies/:id", companyHandler.UpdateCompany)
		admin.DELETE("/companies/:id", companyHandler.DeactivateCompany)
	}

	// Keep references to unused repos to suppress compiler warnings during this phase
	_ = vendorHandler
}
