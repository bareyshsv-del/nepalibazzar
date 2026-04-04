package handlers

import (
	"fmt"
	"log"
	"net/http"
	"time"

	"nepalibazzar-yorleek/internal/domain"
	"nepalibazzar-yorleek/internal/infrastructure/repository"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// AdminOrderHandler handles admin order operations
type AdminOrderHandler struct {
	orderRepo *repository.InMemoryOrderRepository
}

// NewAdminOrderHandler creates a new admin order handler
func NewAdminOrderHandler(orderRepo *repository.InMemoryOrderRepository) *AdminOrderHandler {
	return &AdminOrderHandler{
		orderRepo: orderRepo,
	}
}

// CreateOrder creates a new order (admin only)
// POST /api/v1/admin/orders
func (h *AdminOrderHandler) CreateOrder(c *gin.Context) {
	var req CreateOrderRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	// Convert request to domain model
	items := make([]domain.OrderItem, len(req.Items))
	for i, item := range req.Items {
		items[i] = domain.OrderItem{
			ProductID:    item.ProductID,
			ProductName:  item.ProductName,
			Quantity:     item.Quantity,
			PricePerUnit: item.PricePerUnit,
			VendorID:     item.VendorID,
		}
	}

	var shippingInfo *domain.ShippingInfo
	if req.ShippingInfo != nil {
		status := domain.ShippingStatusPending
		switch req.ShippingInfo.Status {
		case "SHIPPED":
			status = domain.ShippingStatusShipped
		case "DELIVERED":
			status = domain.ShippingStatusDelivered
		case "UNDELIVERED":
			status = domain.ShippingStatusUndelivered
		}

		var estimatedDelivery, actualDelivery *time.Time
		if req.ShippingInfo.EstimatedDeliveryDate != nil {
			t, err := time.Parse(time.RFC3339, *req.ShippingInfo.EstimatedDeliveryDate)
			if err == nil {
				estimatedDelivery = &t
			}
		}
		if req.ShippingInfo.ActualDeliveryDate != nil {
			t, err := time.Parse(time.RFC3339, *req.ShippingInfo.ActualDeliveryDate)
			if err == nil {
				actualDelivery = &t
			}
		}

		shippedDate, _ := time.Parse(time.RFC3339, req.ShippingInfo.ShippedDate)
		shippingInfo = &domain.ShippingInfo{
			TrackingNumber:        req.ShippingInfo.TrackingNumber,
			Carrier:               req.ShippingInfo.Carrier,
			Status:                status,
			ShippedDate:           shippedDate,
			EstimatedDeliveryDate: estimatedDelivery,
			ActualDeliveryDate:    actualDelivery,
			ShippingAddress:       req.ShippingInfo.ShippingAddress,
			DeliveryAttempts:      req.ShippingInfo.DeliveryAttempts,
		}
	}

	now := time.Now().UTC()
	order := &domain.Order{
		ID:              uuid.New().String(),
		OrderNumber:     "ORD-" + uuid.New().String()[:8],
		BuyerID:         "CUST-" + uuid.New().String()[:8],
		Title:           req.CustomerName + "'s Order",
		SubtotalNPL:     calculateSubtotal(items),
		TotalNPL:        req.TotalAmount,
		TaxNPL:          req.TaxAmount,
		Currency:        "NPL",
		Status:          domain.OrderStatusPendingPayment,
		OrderDate:       now,
		CreatedAt:       now,
		UpdatedAt:       now,
		ShippingAddress: map[string]interface{}{"address": req.ShippingInfo},
		TrackingNumber:  shippingInfo.TrackingNumber,
		BuyerNotes:      req.Notes,
	}

	log.Printf("Creating order: %+v", order)

	// Save order
	if err := h.orderRepo.SaveOrder(order); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "save_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to save order: " + err.Error(),
		})
		return
	}

	c.JSON(http.StatusCreated, SuccessResponse{
		Message: "Order created successfully",
		Data: toOrderResponse(order),
	})
}

// GetOrder retrieves a single order by ID
// GET /api/v1/admin/orders/:id
func (h *AdminOrderHandler) GetOrder(c *gin.Context) {
	orderID := c.Param("id")

	order, err := h.orderRepo.GetOrderByID(orderID)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Order not found",
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Order retrieved successfully",
		Data:    toOrderResponse(order),
	})
}

// ListOrders retrieves orders with optional status filter
// GET /api/v1/admin/orders?status=new|shipped|delivered
func (h *AdminOrderHandler) ListOrders(c *gin.Context) {
	statusFilter := c.Query("status")

	var orders []*domain.Order
	var err error

	if statusFilter != "" {
		// Convert string to OrderStatus
		var status domain.OrderStatus
		switch statusFilter {
		case "new", "pending":
			status = domain.OrderStatusPendingPayment
		case "shipped":
			status = domain.OrderStatusShipped
		case "delivered":
			status = domain.OrderStatusDelivered
		case "completed", "confirmed":
			status = domain.OrderStatusDelivered // Use delivered as "completed" state
		case "cancelled":
			status = domain.OrderStatusCancelled
		default:
			c.JSON(http.StatusBadRequest, ErrorResponse{
				Error:      "invalid_status",
				StatusCode: http.StatusBadRequest,
				Message:    fmt.Sprintf("Invalid status filter: %s", statusFilter),
			})
			return
		}

		orders, err = h.orderRepo.GetOrdersByStatus(status)
	} else {
		orders, err = h.orderRepo.ListAllOrders()
	}

	if err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "retrieval_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to retrieve orders: " + err.Error(),
		})
		return
	}

	orderResponses := make([]OrderResponse, len(orders))
	for i, order := range orders {
		orderResponses[i] = toOrderResponse(order)
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Orders retrieved successfully",
		Data: map[string]interface{}{
			"orders": orderResponses,
			"count":  len(orderResponses),
		},
	})
}

// UpdateOrder updates an existing order
// PUT /api/v1/admin/orders/:id
func (h *AdminOrderHandler) UpdateOrder(c *gin.Context) {
	orderID := c.Param("id")
	var req UpdateOrderRequest

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	// Retrieve existing order
	order, err := h.orderRepo.GetOrderByID(orderID)
	if err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Order not found",
		})
		return
	}

	// Update fields
	if req.Status != "" {
		var status domain.OrderStatus
		switch req.Status {
		case "new", "pending":
			status = domain.OrderStatusPendingPayment
		case "shipped":
			status = domain.OrderStatusShipped
		case "delivered":
			status = domain.OrderStatusDelivered
		case "completed", "confirmed":
			status = domain.OrderStatusDelivered
		case "cancelled":
			status = domain.OrderStatusCancelled
		default:
			c.JSON(http.StatusBadRequest, ErrorResponse{
				Error:      "invalid_status",
				StatusCode: http.StatusBadRequest,
				Message:    fmt.Sprintf("Invalid status: %s", req.Status),
			})
			return
		}
		order.Status = status
	}

	if len(req.Items) > 0 {
		// Note: Current Order model doesn't support Items field
		// This is a placeholder for future enhancement
		log.Printf("Items update requested but not yet supported in current Order model")
	}

	if req.ShippingInfo != nil {
		if req.ShippingInfo.TrackingNumber != nil {
			order.TrackingNumber = req.ShippingInfo.TrackingNumber
		}
		if req.ShippingInfo.ActualDeliveryDate != nil {
			t, err := time.Parse(time.RFC3339, *req.ShippingInfo.ActualDeliveryDate)
			if err == nil {
				order.DeliveryDate = &t
			}
		}
	}

	if req.Notes != nil {
		order.BuyerNotes = req.Notes
	}

	if req.TotalAmount > 0 {
		order.TotalNPL = req.TotalAmount
	}

	if req.TaxAmount > 0 {
		order.TaxNPL = req.TaxAmount
	}

	// Update order
	if err := h.orderRepo.UpdateOrder(order); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "update_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to update order: " + err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Order updated successfully",
		Data:    toOrderResponse(order),
	})
}

// UpdateOrderStatus updates only the status of an order
// PATCH /api/v1/admin/orders/:id/status
func (h *AdminOrderHandler) UpdateOrderStatus(c *gin.Context) {
	orderID := c.Param("id")
	var req struct {
		Status string `json:"status" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "validation_error",
			StatusCode: http.StatusBadRequest,
			Message:    err.Error(),
		})
		return
	}

	// Convert string to OrderStatus
	var status domain.OrderStatus
	switch req.Status {
	case "new", "pending":
		status = domain.OrderStatusPendingPayment
	case "shipped":
		status = domain.OrderStatusShipped
	case "delivered":
		status = domain.OrderStatusDelivered
	case "completed", "confirmed":
		status = domain.OrderStatusDelivered
	case "cancelled":
		status = domain.OrderStatusCancelled
	default:
		c.JSON(http.StatusBadRequest, ErrorResponse{
			Error:      "invalid_status",
			StatusCode: http.StatusBadRequest,
			Message:    fmt.Sprintf("Invalid status: %s", req.Status),
		})
		return
	}

	// Update status
	if err := h.orderRepo.UpdateOrderStatus(orderID, status); err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error:      "update_error",
			StatusCode: http.StatusInternalServerError,
			Message:    "Failed to update order status: " + err.Error(),
		})
		return
	}

	order, _ := h.orderRepo.GetOrderByID(orderID)
	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Order status updated successfully",
		Data:    toOrderResponse(order),
	})
}

// DeleteOrder removes an order
// DELETE /api/v1/admin/orders/:id
func (h *AdminOrderHandler) DeleteOrder(c *gin.Context) {
	orderID := c.Param("id")

	if err := h.orderRepo.DeleteOrder(orderID); err != nil {
		c.JSON(http.StatusNotFound, ErrorResponse{
			Error:      "not_found",
			StatusCode: http.StatusNotFound,
			Message:    "Order not found",
		})
		return
	}

	c.JSON(http.StatusOK, SuccessResponse{
		Message: "Order deleted successfully",
	})
}

// Helper function to convert domain Order to OrderResponse
func toOrderResponse(order *domain.Order) OrderResponse {
	// The existing Order model doesn't have Items field
	// For now, return empty items array
	itemDTOs := []OrderItemDTO{}

	var shippingInfoDTO *ShippingInfoDTO
	if order.TrackingNumber != nil {
		shippingInfoDTO = &ShippingInfoDTO{
			TrackingNumber:  order.TrackingNumber,
			Carrier:         "Unknown",
			Status:          "SHIPPED",
			ShippedDate:     order.ShippedAt.Format(time.RFC3339),
			ShippingAddress: fmt.Sprintf("%v", order.ShippingAddress),
		}

		if order.DeliveryDate != nil {
			dateStr := order.DeliveryDate.Format(time.RFC3339)
			shippingInfoDTO.ActualDeliveryDate = &dateStr
		}
	}

	return OrderResponse{
		ID:                 order.ID,
		CustomerID:         order.BuyerID,
		CustomerName:       order.Title,
		CustomerEmail:      "",
		CustomerPhone:      "",
		Items:              itemDTOs,
		Status:             string(order.Status),
		TotalAmount:        order.TotalNPL,
		TaxAmount:          order.TaxNPL,
		ShippingCost:       0,
		CreatedAt:          order.CreatedAt.Format(time.RFC3339),
		UpdatedAt:          order.UpdatedAt.Format(time.RFC3339),
		ShippingInfo:       shippingInfoDTO,
		Notes:              order.BuyerNotes,
		CancellationReason: nil,
	}
}

func calculateSubtotal(items []domain.OrderItem) float64 {
	var subtotal float64
	for _, item := range items {
		subtotal += float64(item.Quantity) * item.PricePerUnit
	}
	return subtotal
}
