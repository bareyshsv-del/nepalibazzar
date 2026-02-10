package handlers

import (
	"log"
	"net/http"

	"nepalibazzar-yorleek/internal/domain"
	"nepalibazzar-yorleek/internal/infrastructure/repository"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// AdminCraftsmanHandler handles admin craftsman operations
type AdminCraftsmanHandler struct {
	repo *repository.InMemoryCraftsmanRepository
}

// NewCraftsmanHandler creates a new admin craftsman handler
func NewAdminCraftsmanHandler(repo *repository.InMemoryCraftsmanRepository) *AdminCraftsmanHandler {
	return &AdminCraftsmanHandler{repo: repo}
}

// toCraftsmanResponse converts a domain craftsman to a response DTO
func toCraftsmanResponse(craftsman *domain.Craftsman) CraftsmanResponse {
	var biographyDTO *VendorBiographyDTO
	if craftsman.Biography != nil {
		bioBlocks := make([]RichTextBlockDTO, len(craftsman.Biography.Biography))
		for i, block := range craftsman.Biography.Biography {
			var imageURL *string
			if block.ImageURL != nil {
				imageURL = block.ImageURL
			}
			bioBlocks[i] = RichTextBlockDTO{
				Type:     block.Type,
				Content:  block.Content,
				ImageURL: imageURL,
			}
		}
		biographyDTO = &VendorBiographyDTO{
			Intro:     craftsman.Biography.Intro,
			Biography: bioBlocks,
			UpdatedAt: craftsman.Biography.UpdatedAt,
		}
	}

	return CraftsmanResponse{
		ID:              craftsman.ID,
		UserID:          craftsman.UserID,
		Name:            craftsman.Name,
		Bio:             craftsman.Bio,
		SpecializedIn:   craftsman.SpecializedIn,
		ExperienceYears: craftsman.ExperienceYears,
		Certifications:  craftsman.Certifications,
		Rating:          craftsman.Rating,
		ReviewCount:     craftsman.ReviewCount,
		Portfolio:       craftsman.Portfolio,
		VendorBiography: biographyDTO,
		Status:          string(craftsman.Status),
		VerifiedAt:      craftsman.VerifiedAt,
		CreatedAt:       craftsman.CreatedAt,
		UpdatedAt:       craftsman.UpdatedAt,
	}
}

// AddCraftsman adds a new craftsman
// POST /api/v1/admin/craftsmen
func (h *AdminCraftsmanHandler) AddCraftsman(c *gin.Context) {
	var req AddCraftsmanRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	log.Printf("Adding craftsman: %+v", req)

	id := uuid.New().String()
	userID := uuid.New().String() // Generate a unique user ID for the craftsman

	craftsman := &domain.Craftsman{
		ID:              id,
		UserID:          userID,
		Name:            req.Name,
		Bio:             req.Bio,
		SpecializedIn:   req.SpecializedIn,
		ExperienceYears: req.ExperienceYears,
		Certifications:  req.Certifications,
		Portfolio:       req.Portfolio,
		Status:          domain.CraftsmanStatusPending,
	}

	// Convert VendorBiography DTO to domain model if provided
	if req.VendorBiography != nil {
		bioBlocks := make([]domain.RichTextBlock, len(req.VendorBiography.Biography))
		for i, block := range req.VendorBiography.Biography {
			bioBlocks[i] = domain.RichTextBlock{
				Type:     block.Type,
				Content:  block.Content,
				ImageURL: block.ImageURL,
			}
		}
		craftsman.Biography = &domain.VendorBiography{
			Intro:     req.VendorBiography.Intro,
			Biography: bioBlocks,
			UpdatedAt: req.VendorBiography.UpdatedAt,
		}
	}

	if err := h.repo.Save(craftsman); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "save_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	c.JSON(http.StatusCreated, SuccessResponse{
		Message: "Craftsman created successfully",
		Data:    toCraftsmanResponse(craftsman),
	})
}

// GetCraftsman gets a craftsman by ID
// GET /api/v1/admin/craftsmen/:id
func (h *AdminCraftsmanHandler) GetCraftsman(c *gin.Context) {
	id := c.Param("id")

	craftsman, err := h.repo.GetByID(id)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Craftsman not found",
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Craftsman retrieved successfully",
		Data:    toCraftsmanResponse(craftsman),
	})
}

// ListCraftsmen lists all craftsmen
// GET /api/v1/admin/craftsmen?page=1&page_size=10
func (h *AdminCraftsmanHandler) ListCraftsmen(c *gin.Context) {
	craftsmen, err := h.repo.List()
	if err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "fetch_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	var responses []CraftsmanResponse
	for _, craftsman := range craftsmen {
		responses = append(responses, toCraftsmanResponse(craftsman))
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Craftsmen retrieved successfully",
		Data: gin.H{
			"craftsmen": responses,
			"total":     len(responses),
		},
	})
}

// UpdateCraftsman updates a craftsman
// PUT /api/v1/admin/craftsmen/:id
func (h *AdminCraftsmanHandler) UpdateCraftsman(c *gin.Context) {
	id := c.Param("id")

	var req UpdateCraftsmanRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	craftsman, err := h.repo.GetByID(id)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Craftsman not found",
		})
		return
	}

	// Update fields
	if req.Name != "" {
		craftsman.Name = req.Name
	}
	if req.Bio != "" {
		craftsman.Bio = req.Bio
	}
	if len(req.SpecializedIn) > 0 {
		craftsman.SpecializedIn = req.SpecializedIn
	}
	if req.ExperienceYears > 0 {
		craftsman.ExperienceYears = req.ExperienceYears
	}
	if len(req.Certifications) > 0 {
		craftsman.Certifications = req.Certifications
	}
	if len(req.Portfolio) > 0 {
		craftsman.Portfolio = req.Portfolio
	}
	if req.VendorBiography != nil {
		// Convert DTO to domain model
		bioBlocks := make([]domain.RichTextBlock, len(req.VendorBiography.Biography))
		for i, block := range req.VendorBiography.Biography {
			bioBlocks[i] = domain.RichTextBlock{
				Type:     block.Type,
				Content:  block.Content,
				ImageURL: block.ImageURL,
			}
		}
		craftsman.Biography = &domain.VendorBiography{
			Intro:     req.VendorBiography.Intro,
			Biography: bioBlocks,
			UpdatedAt: req.VendorBiography.UpdatedAt,
		}
	}

	if err := h.repo.Update(craftsman); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "update_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Craftsman updated successfully",
		Data:    toCraftsmanResponse(craftsman),
	})
}

// DeactivateCraftsman deactivates a craftsman
// DELETE /api/v1/admin/craftsmen/:id
func (h *AdminCraftsmanHandler) DeactivateCraftsman(c *gin.Context) {
	id := c.Param("id")

	craftsman, err := h.repo.GetByID(id)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Craftsman not found",
		})
		return
	}

	craftsman.Status = domain.CraftsmanStatusDeactivated
	if err := h.repo.Update(craftsman); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "update_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Craftsman deactivated successfully",
		Data: gin.H{
			"id": craftsman.ID,
		},
	})
}
