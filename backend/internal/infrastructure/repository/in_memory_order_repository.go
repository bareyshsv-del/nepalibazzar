package repository

import (
	"fmt"
	"sync"
	"time"

	"nepalibazzar-yorleek/internal/domain"
)

// InMemoryOrderRepository implements domain.OrderRepository
type InMemoryOrderRepository struct {
	mu     sync.RWMutex
	orders map[string]*domain.Order
}

// NewInMemoryOrderRepository creates a new in-memory order repository
func NewInMemoryOrderRepository() *InMemoryOrderRepository {
	return &InMemoryOrderRepository{
		orders: make(map[string]*domain.Order),
	}
}

// SaveOrder saves a new order
func (r *InMemoryOrderRepository) SaveOrder(order *domain.Order) error {
	if order == nil {
		return fmt.Errorf("order cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.orders[order.ID]; exists {
		return fmt.Errorf("order with ID %s already exists", order.ID)
	}

	r.orders[order.ID] = order
	return nil
}

// GetOrderByID retrieves an order by ID
func (r *InMemoryOrderRepository) GetOrderByID(id string) (*domain.Order, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	order, exists := r.orders[id]
	if !exists {
		return nil, fmt.Errorf("order with ID %s not found", id)
	}

	return order, nil
}

// GetOrdersByCustomerID retrieves all orders for a customer
func (r *InMemoryOrderRepository) GetOrdersByCustomerID(customerID string) ([]*domain.Order, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var orders []*domain.Order
	for _, order := range r.orders {
		// In the current Order model, we use BuyerID instead of CustomerID
		if order.BuyerID == customerID {
			orders = append(orders, order)
		}
	}

	return orders, nil
}

// GetOrdersByStatus retrieves all orders with a specific status
func (r *InMemoryOrderRepository) GetOrdersByStatus(status domain.OrderStatus) ([]*domain.Order, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var orders []*domain.Order
	for _, order := range r.orders {
		if order.Status == status {
			orders = append(orders, order)
		}
	}

	// Sort by created date descending (newest first)
	for i := 0; i < len(orders)-1; i++ {
		for j := i + 1; j < len(orders); j++ {
			if orders[j].CreatedAt.After(orders[i].CreatedAt) {
				orders[i], orders[j] = orders[j], orders[i]
			}
		}
	}

	return orders, nil
}

// ListAllOrders retrieves all orders
func (r *InMemoryOrderRepository) ListAllOrders() ([]*domain.Order, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	orders := make([]*domain.Order, 0, len(r.orders))
	for _, order := range r.orders {
		orders = append(orders, order)
	}

	// Sort by created date descending (newest first)
	for i := 0; i < len(orders)-1; i++ {
		for j := i + 1; j < len(orders); j++ {
			if orders[j].CreatedAt.After(orders[i].CreatedAt) {
				orders[i], orders[j] = orders[j], orders[i]
			}
		}
	}

	return orders, nil
}

// UpdateOrder updates an existing order
func (r *InMemoryOrderRepository) UpdateOrder(order *domain.Order) error {
	if order == nil {
		return fmt.Errorf("order cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.orders[order.ID]; !exists {
		return fmt.Errorf("order with ID %s not found", order.ID)
	}

	order.UpdatedAt = time.Now()
	r.orders[order.ID] = order
	return nil
}

// UpdateOrderStatus updates only the status of an order
func (r *InMemoryOrderRepository) UpdateOrderStatus(orderID string, status domain.OrderStatus) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	order, exists := r.orders[orderID]
	if !exists {
		return fmt.Errorf("order with ID %s not found", orderID)
	}

	order.Status = status
	order.UpdatedAt = time.Now()
	r.orders[orderID] = order
	return nil
}

// DeleteOrder removes an order
func (r *InMemoryOrderRepository) DeleteOrder(id string) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.orders[id]; !exists {
		return fmt.Errorf("order with ID %s not found", id)
	}

	delete(r.orders, id)
	return nil
}
