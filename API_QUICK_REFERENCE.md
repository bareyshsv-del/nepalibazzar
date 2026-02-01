# Admin Portal API - Quick Reference

## Base URL
```
http://localhost:8081/api/v1/admin
```

## Health Check
```
GET /health
```

## Products Management

### Create Product
```
POST /products

Request:
{
  "name": "Premium Pashmina Shawl",
  "description": "Authentic Kashmiri pashmina",
  "price": 199.99,
  "stock": 50,
  "category": "Textiles",
  "ownership_type": "NB_OWNED",  # NB_OWNED | SELLER_OWNED | NB_REPRESENTED
  "owner_id": "seller-001",
  "image_url": "https://..."
}

Response: 201 Created
{
  "message": "Product created successfully",
  "data": {
    "id": "uuid",
    "name": "Premium Pashmina Shawl",
    "description": "Authentic Kashmiri pashmina",
    "price": 199.99,
    "stock": 50,
    "category": "Textiles",
    "ownership_type": "NB_OWNED",
    "owner_id": "seller-001",
    "image_url": "https://...",
    "created_at": "2026-01-27T...",
    "updated_at": "2026-01-27T..."
  }
}
```

### List Products
```
GET /products?category=Textiles&page=1&page_size=10

Response: 200 OK
{
  "products": [
    {
      "id": "uuid",
      "name": "Product Name",
      "description": "Description",
      "price": 199.99,
      "stock": 50,
      "category": "Category",
      "ownership_type": "NB_OWNED",
      "created_at": "2026-01-27T...",
      "updated_at": "2026-01-27T..."
    }
  ],
  "total": 10,
  "page": 1,
  "page_size": 10
}
```

### Get Single Product
```
GET /products/:id

Response: 200 OK
{
  "id": "uuid",
  "name": "Product Name",
  "description": "Description",
  "price": 199.99,
  "stock": 50,
  "category": "Category",
  "ownership_type": "NB_OWNED",
  "created_at": "2026-01-27T...",
  "updated_at": "2026-01-27T..."
}
```

### Update Product
```
PUT /products/:id

Request:
{
  "name": "Updated Name",
  "description": "Updated Description",
  "price": 249.99,
  "stock": 40,
  "category": "Textiles",
  "image_url": "https://..."
}

Response: 200 OK
{
  "message": "Product updated successfully",
  "data": { ... }
}
```

### Delete Product
```
DELETE /products/:id

Response: 200 OK
{
  "message": "Product deleted successfully"
}
```

## Vendor Partnership Management

### Add Vendor
```
POST /vendors

Request:
{
  "seller_id": "seller-001",
  "seller_name": "Kathmandu Crafts Inc.",
  "commission_percent": 15.0
}

Response: 201 Created
{
  "message": "Vendor added successfully",
  "data": {
    "id": "uuid",
    "seller_id": "seller-001",
    "seller_name": "Kathmandu Crafts Inc.",
    "commission_percent": 15.0,
    "is_active": true,
    "created_at": "2026-01-27T...",
    "updated_at": "2026-01-27T..."
  }
}
```

### List Vendors
```
GET /vendors?page=1&page_size=10

Response: 200 OK
{
  "vendors": [
    {
      "id": "uuid",
      "seller_id": "seller-001",
      "seller_name": "Kathmandu Crafts Inc.",
      "commission_percent": 15.0,
      "is_active": true,
      "created_at": "2026-01-27T...",
      "updated_at": "2026-01-27T..."
    }
  ],
  "total": 5,
  "page": 1,
  "page_size": 10
}
```

### Get Single Vendor
```
GET /vendors/:id

Response: 200 OK
{
  "id": "uuid",
  "seller_id": "seller-001",
  "seller_name": "Kathmandu Crafts Inc.",
  "commission_percent": 15.0,
  "is_active": true,
  "created_at": "2026-01-27T...",
  "updated_at": "2026-01-27T..."
}
```

### Update Vendor
```
PUT /vendors/:id

Request:
{
  "commission_percent": 18.0,
  "is_active": true
}

Response: 200 OK
{
  "message": "Vendor updated successfully",
  "data": { ... }
}
```

### Deactivate Vendor
```
DELETE /vendors/:id

Response: 200 OK
{
  "message": "Vendor deactivated successfully"
}
```

## Commissions Management (Coming Soon)

```
GET /commissions              - List commissions
GET /commissions/:vendor_id   - Get vendor commissions
POST /commissions/:id/payout  - Process payout
```

## Error Responses

```json
{
  "error": "error_code",
  "status_code": 400,
  "message": "Human readable error message"
}
```

### Common Error Codes
- `validation_error` - Request validation failed
- `not_found` - Resource not found
- `unauthorized` - Authentication required
- `forbidden` - Permission denied
- `conflict` - Resource already exists
- `internal_error` - Server error

## Authentication (Future)
```
Header: Authorization: Bearer {jwt_token}
```

## Rate Limiting (Future)
```
Header: X-RateLimit-Limit: 100
Header: X-RateLimit-Remaining: 99
Header: X-RateLimit-Reset: 1234567890
```

## Usage Examples

### Create a product using curl
```bash
curl -X POST http://localhost:8081/api/v1/admin/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Nepalese Wool Blanket",
    "description": "Authentic hand-woven wool blanket",
    "price": 89.99,
    "stock": 100,
    "category": "Textiles",
    "ownership_type": "NB_OWNED"
  }'
```

### List all products
```bash
curl http://localhost:8081/api/v1/admin/products
```

### Add a vendor partner
```bash
curl -X POST http://localhost:8081/api/v1/admin/vendors \
  -H "Content-Type: application/json" \
  -d '{
    "seller_id": "vendor-42",
    "seller_name": "Alpine Mountain Goods",
    "commission_percent": 12.5
  }'
```

### List all vendors
```bash
curl http://localhost:8081/api/v1/admin/vendors
```

---

## Implementation Timeline

| Phase | Task | Status |
|-------|------|--------|
| 1 | API structure & endpoints | ✅ Complete |
| 2 | Database integration | 🔄 In Progress |
| 3 | Business logic & services | ⏳ Pending |
| 4 | Authentication & security | ⏳ Pending |
| 5 | Testing & deployment | ⏳ Pending |

---
**Last Updated:** January 27, 2026
