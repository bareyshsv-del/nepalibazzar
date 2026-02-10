package handlers

import (
	"log"
	"net/http"

	"nepalibazzar-yorleek/internal/domain"
	"nepalibazzar-yorleek/internal/infrastructure/repository"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// AdminCompanyHandler handles admin company operations
type AdminCompanyHandler struct {
	repo *repository.InMemoryCompanyRepository
}

// NewAdminCompanyHandler creates a new admin company handler
func NewAdminCompanyHandler(repo *repository.InMemoryCompanyRepository) *AdminCompanyHandler {
	return &AdminCompanyHandler{repo: repo}
}

// AddCompany adds a new company
// POST /api/v1/admin/companies
func (h *AdminCompanyHandler) AddCompany(c *gin.Context) {
	var req AddCompanyRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	log.Printf("Adding company: %+v", req)

	id := uuid.New().String()
	userID := uuid.New().String() // Generate a unique user ID for the company

	businessType := domain.CompanyTypeOther
	if req.BusinessType != "" {
		businessType = domain.CompanyType(req.BusinessType)
	}

	company := &domain.Company{
		ID:                 id,
		UserID:             userID,
		Name:               req.Name,
		RegistrationNumber: req.RegistrationNumber,
		BusinessType:       businessType,
		Website:            req.Website,
		PhoneNumber:        req.PhoneNumber,
		Email:              req.Email,
		Address:            req.Address,
		City:               req.City,
		State:              req.State,
		ZipCode:            req.ZipCode,
		Country:            req.Country,
		FoundedYear:        req.FoundedYear,
		EmployeeCount:      req.EmployeeCount,
		Description:        req.Description,
		LogoURL:            req.LogoURL,
		CoverImageURL:      req.CoverImageURL,
		Status:             domain.CompanyStatusPending,
	}

	if err := h.repo.Save(company); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "save_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	c.JSON(http.StatusCreated, SuccessResponse{
		Message: "Company created successfully",
		Data: CompanyResponse{
			ID:                 company.ID,
			Name:               company.Name,
			RegistrationNumber: company.RegistrationNumber,
			Email:              company.Email,
			PhoneNumber:        company.PhoneNumber,
			City:               company.City,
			Country:            company.Country,
			Status:             string(company.Status),
		},
	})
}

// GetCompany gets a company by ID
// GET /api/v1/admin/companies/:id
func (h *AdminCompanyHandler) GetCompany(c *gin.Context) {
	id := c.Param("id")

	company, err := h.repo.GetByID(id)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Company not found",
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Company retrieved successfully",
		Data: CompanyResponse{
			ID:                 company.ID,
			Name:               company.Name,
			RegistrationNumber: company.RegistrationNumber,
			Email:              company.Email,
			PhoneNumber:        company.PhoneNumber,
			City:               company.City,
			Country:            company.Country,
			Status:             string(company.Status),
		},
	})
}

// ListCompanies lists all companies
// GET /api/v1/admin/companies?page=1&page_size=10
func (h *AdminCompanyHandler) ListCompanies(c *gin.Context) {
	companies, err := h.repo.List()
	if err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "fetch_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	var responses []CompanyResponse
	for _, company := range companies {
		responses = append(responses, CompanyResponse{
			ID:                 company.ID,
			Name:               company.Name,
			RegistrationNumber: company.RegistrationNumber,
			Email:              company.Email,
			PhoneNumber:        company.PhoneNumber,
			City:               company.City,
			Country:            company.Country,
			Status:             string(company.Status),
		})
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Companies retrieved successfully",
		Data: gin.H{
			"companies": responses,
			"total":     len(responses),
		},
	})
}

// UpdateCompany updates a company
// PUT /api/v1/admin/companies/:id
func (h *AdminCompanyHandler) UpdateCompany(c *gin.Context) {
	id := c.Param("id")

	var req UpdateCompanyRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	company, err := h.repo.GetByID(id)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Company not found",
		})
		return
	}

	// Update fields
	if req.Name != "" {
		company.Name = req.Name
	}
	if req.Email != "" {
		company.Email = req.Email
	}
	if req.PhoneNumber != "" {
		company.PhoneNumber = req.PhoneNumber
	}
	if req.Website != nil {
		company.Website = req.Website
	}
	if req.City != "" {
		company.City = req.City
	}
	if req.Country != "" {
		company.Country = req.Country
	}
	if req.Description != "" {
		company.Description = req.Description
	}
	if req.LogoURL != nil {
		company.LogoURL = req.LogoURL
	}

	if err := h.repo.Update(company); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "update_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Company updated successfully",
		Data: CompanyResponse{
			ID:                 company.ID,
			Name:               company.Name,
			RegistrationNumber: company.RegistrationNumber,
			Email:              company.Email,
			PhoneNumber:        company.PhoneNumber,
			City:               company.City,
			Country:            company.Country,
			Status:             string(company.Status),
		},
	})
}

// DeactivateCompany deactivates a company
// DELETE /api/v1/admin/companies/:id
func (h *AdminCompanyHandler) DeactivateCompany(c *gin.Context) {
	id := c.Param("id")

	company, err := h.repo.GetByID(id)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Company not found",
		})
		return
	}

	company.Status = domain.CompanyStatusDeactivated
	if err := h.repo.Update(company); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "update_error",
			StatusCode: http.StatusInternalServerError,
			Message:    err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Company deactivated successfully",
		Data: gin.H{
			"id": company.ID,
		},
	})
}
