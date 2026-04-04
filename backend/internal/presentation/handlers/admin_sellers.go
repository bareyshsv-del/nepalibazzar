package handlers

import (
	"database/sql"
	"log"
	"net/http"

	"github.com/gin-gonic/gin"
)

// AdminSellerHandler handles admin seller operations
type AdminSellerHandler struct {
	db *sql.DB
}

// NewAdminSellerHandler creates a new admin seller handler
func NewAdminSellerHandler(db *sql.DB) *AdminSellerHandler {
	return &AdminSellerHandler{
		db: db,
	}
}

// ListSellers returns all active sellers
// GET /api/v1/admin/sellers
func (h *AdminSellerHandler) ListSellers(c *gin.Context) {
	rows, err := h.db.Query(`
		SELECT id, business_name, onboarding_status, is_active, rating, created_at
		FROM sellers
		WHERE is_active = true
		ORDER BY business_name ASC
	`)
	if err != nil {
		log.Printf("Error querying sellers: %v", err)
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "database_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to fetch sellers",
		})
		return
	}
	defer rows.Close()

	sellers := []SellerResponse{}
	for rows.Next() {
		var seller SellerResponse
		if err := rows.Scan(
			&seller.ID,
			&seller.BusinessName,
			&seller.OnboardingStatus,
			&seller.IsActive,
			&seller.Rating,
			&seller.CreatedAt,
		); err != nil {
			log.Printf("Error scanning seller: %v", err)
			continue
		}
		sellers = append(sellers, seller)
	}

	c.JSON(http.StatusOK, SellerListResponse{
		Sellers: sellers,
		Total:   len(sellers),
	})
}
