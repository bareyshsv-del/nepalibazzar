package routes

import (
	"net/http"
	"strings"

	"nepalibazzar-yorleek/internal/presentation/handlers"

	"github.com/gin-gonic/gin"
)

// AuthMiddleware validates admin session token from Authorization header
// Format: Bearer <session_token>
func AuthMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		// Get Authorization header
		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			c.JSON(http.StatusUnauthorized, gin.H{
				"error": "Missing Authorization header",
				"code":  "UNAUTHORIZED",
			})
			c.Abort()
			return
		}

		// Extract Bearer token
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

		// TODO: Implement token validation:
		// 1. Query admin_sessions table for this token
		// 2. Check if token is active (is_active=true)
		// 3. Check if token hasn't expired (expires_at > now)
		// 4. Verify admin user status is ACTIVE
		// 5. Set admin context values for use in handlers
		// 6. Update last_activity timestamp

		// For now, validate that token is not empty
		if sessionToken == "" {
			c.JSON(http.StatusUnauthorized, gin.H{
				"error": "Invalid or expired session token",
				"code":  "INVALID_SESSION",
			})
			c.Abort()
			return
		}

		// TODO: Set these values in context after proper validation
		c.Set("admin_user_id", "admin-user-id-from-token")
		c.Set("admin_email", "admin@example.com")
		c.Set("admin_permissions", []string{})
		c.Set("session_token", sessionToken)

		c.Next()
	}
}

// RegisterRoutes sets up all API routes
func RegisterRoutes(router *gin.Engine) {
	// Initialize handlers
	productHandler := handlers.NewAdminProductHandler()
	vendorHandler := handlers.NewAdminVendorHandler()
	adminHandler := handlers.NewAdminManagementHandler()
	categoryHandler := handlers.NewCategoryHandler(nil) // TODO: Inject category service

	// Public authentication endpoints (NO LOGIN REQUIRED)
	public := router.Group("/api/v1/auth")
	{
		// Admin authentication
		public.POST("/admin/setup-super-admin", adminHandler.CreateSuperAdmin)
		public.POST("/admin/login", adminHandler.AdminLogin)
		public.POST("/admin/invitations/accept", adminHandler.AcceptAdminInvitation)

		// Google OAuth2 endpoints
		public.POST("/admin/google/init", adminHandler.GoogleAuthInit)
		public.POST("/admin/google/callback", adminHandler.GoogleAuthCallback)
	}

	// Public category endpoints (NO LOGIN REQUIRED - for seller/buyer viewing)
	public.GET("/categories", categoryHandler.GetCategoryTree)

	// Protected admin routes (LOGIN REQUIRED)
	// Apply AuthMiddleware to all routes in this group
	admin := router.Group("/api/v1/admin")
	admin.Use(AuthMiddleware())
	{
		// Products endpoints (protected)
		admin.POST("/products", productHandler.CreateProduct)
		admin.GET("/products", productHandler.ListProducts)
		admin.GET("/products/:id", productHandler.GetProduct)
		admin.PUT("/products/:id", productHandler.UpdateProduct)
		admin.DELETE("/products/:id", productHandler.DeleteProduct)

		// Categories endpoints (protected - admin only)
		admin.POST("/categories", categoryHandler.CreateCategory)
		admin.GET("/categories/tree", categoryHandler.GetCategoryTree)
		admin.PUT("/categories/:id", categoryHandler.UpdateCategory)
		admin.DELETE("/categories/:id", categoryHandler.DeactivateCategory)
		admin.POST("/categories/:id/reorder", categoryHandler.ReorderCategories)
		admin.GET("/categories/:id/impact", categoryHandler.PreviewCategoryImpact)

		// Vendors endpoints (protected)
		admin.POST("/vendors", vendorHandler.AddVendor)
		admin.GET("/vendors", vendorHandler.ListVendors)
		admin.GET("/vendors/:id", vendorHandler.GetVendor)
		admin.PUT("/vendors/:id", vendorHandler.UpdateVendor)
		admin.DELETE("/vendors/:id", vendorHandler.DeactivateVendor)

		// Admin Management endpoints (protected)
		admin.POST("/admins/invite", adminHandler.InviteAdmin)
		admin.GET("/admins", adminHandler.ListAdmins)
		admin.GET("/admins/:id", adminHandler.GetAdminDetails)
		admin.PUT("/admins/:id/role", adminHandler.UpdateAdminRole)
		admin.POST("/admins/:id/deactivate", adminHandler.DeactivateAdmin)
		admin.GET("/admins/:id/activity-logs", adminHandler.GetAdminActivityLogs)
		admin.POST("/change-password", adminHandler.ChangeAdminPassword)
		admin.POST("/logout", adminHandler.AdminLogout)

		// Admin Roles endpoints (protected)
		admin.GET("/roles", adminHandler.ListAdminRoles)
	}
}
