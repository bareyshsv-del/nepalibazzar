# Category & Product Management - Admin Dashboard

## Overview

The admin dashboard now includes complete Category and Product management interfaces built with React. These pages integrate with the backend API to provide full CRUD (Create, Read, Update, Delete) functionality.

## Features Available

### Category Management (`/categories`)
- **View Category Tree**: Hierarchical display of all categories
- **Create Categories**: Add new parent or child categories
- **Delete Categories**: Remove categories from the system
- **Expandable Tree View**: Click the arrow to expand/collapse category hierarchies
- **Form Validation**: Required fields for name, slug, and display order

### Product Management (`/products`)
- **List All Products**: View all products in a table format
- **Create Products**: Add new products with detailed information
- **Delete Products**: Remove products from the catalog
- **Product Details**: Price, quantity, shipping weight, tags, keywords
- **Status Tracking**: Mark products as active/inactive
- **Minimum Order Quantity**: Set purchase constraints

## Accessing the Pages

### From Dashboard
1. Log in at `http://localhost:3000/login`
   - Email: `admin@nepalibazzar.com`
   - Password: `TestAdminPass123!`

2. From the Dashboard, click:
   - **Manage Categories** → Navigate to `/categories`
   - **Manage Products** → Navigate to `/products`

### Direct URLs
- Categories: `http://localhost:3000/categories`
- Products: `http://localhost:3000/products`

## Creating a Category

1. Click **+ New Category** button
2. Fill in the form:
   - **Name**: Display name (e.g., "Textiles & Wearables")
   - **Slug**: URL-friendly identifier (e.g., "textiles-wearables")
   - **Description**: Optional description
   - **Display Order**: Number to control sort order (1, 2, 3, etc)
3. Click **Create Category**
4. Category appears in the tree view

## Creating a Product

1. Click **+ New Product** button
2. Fill in the required form fields:
   - **Title**: Product name
   - **Price (USD)**: Base price
   - **Quantity Available**: Stock count
   - **Description**: Detailed product description
   - **Tags**: Comma-separated tags (e.g., "handmade, luxury, traditional")
   - **Keywords**: Comma-separated search keywords
3. Optional fields:
   - **Minimum Order Qty**: Lowest order quantity
   - **Weight (kg)**: Shipping weight
   - **Active**: Status checkbox
4. Click **Create Product**
5. Product appears in the product list

## Data Seeding

The backend includes seed data for:
- **Categories**: Full hierarchy with 100+ categories from:
  - Textiles & Wearables
  - Home Décor & Furnishings
  - Art & Crafts
  - Jewelry & Accessories
  - Food & Beverages
  - And more...

- **Products**: Sample products with:
  - Handwoven Pashmina Shawls
  - Traditional Dhaka Hats
  - Natural Wool Carpets
  - Copper Engraved Bowls
  - And more...

### Loading Seed Data

The backend automatically loads seed data on startup from:
- `seeds/categories_seed.json` - Category hierarchy
- `seeds/products_seed.json` - Product catalog

## API Endpoints Used

### Categories
- `GET /api/v1/admin/categories/tree` - Get category tree
- `GET /api/v1/admin/categories/list/all` - Get flat list
- `POST /api/v1/admin/categories` - Create category
- `PUT /api/v1/admin/categories/:id` - Update category
- `DELETE /api/v1/admin/categories/:id` - Delete category

### Products
- `GET /api/v1/admin/products` - List products
- `GET /api/v1/admin/products/:id` - Get product details
- `POST /api/v1/admin/products` - Create product
- `PUT /api/v1/admin/products/:id` - Update product
- `DELETE /api/v1/admin/products/:id` - Delete product

## Technical Details

### Frontend Stack
- React 18.2.0
- Axios for HTTP requests
- React Router for navigation
- Pure CSS for styling

### Backend Stack
- Go with Gin framework
- PostgreSQL 14 via GCP Cloud SQL
- JWT authentication
- Repository pattern for data access

## Authentication

All protected routes require a valid JWT token:
- Token stored in `localStorage` as `adminToken`
- User data stored as `adminUser` (JSON)
- Token automatically included in all API requests via `Authorization: Bearer <token>` header
- Token expires in 24 hours

## Development Notes

### Running the Stack

**Backend**:
```bash
cd backend
set -a && source .env.gcp && set +a
./bin/server
```

**Frontend**:
```bash
cd frontend/admin_react
npm start
```

**Cloud SQL Proxy** (if not running):
```bash
cloud-sql-proxy -instances=nepalibazzar-yorleek:us-central1:nepalibazzar-postgres=tcp:5432
```

### Environment Variables

**Frontend** (`.env`):
```
REACT_APP_API_URL=http://localhost:8080/api/v1
```

**Backend** (`.env.gcp`):
```
DB_USER=nepalibazzar_user
DB_PASSWORD=<generated secure password>
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=nepalibazzar_db
DB_SSL_MODE=disable
JWT_SECRET=<generated secure secret>
PORT=8080
```

## Troubleshooting

### Products/Categories not loading
1. Check backend is running: `curl http://localhost:8080/api/v1/health`
2. Verify authentication token is valid
3. Check browser console for API error messages

### Login fails
1. Verify admin credentials are correct
2. Check backend database contains admin user
3. Verify `DB_USER` and `DB_PASSWORD` in `.env.gcp`

### Port conflicts
1. **Port 3000 (React)**: Kill other processes on port 3000
2. **Port 8080 (Backend)**: Kill other processes on port 8080
3. **Port 5432 (PostgreSQL)**: Cloud SQL Proxy needs this for tunneling

## Next Steps

Planned features:
- [ ] Product image upload
- [ ] Category image management
- [ ] Bulk product import
- [ ] Category ordering interface
- [ ] Product analytics
- [ ] Inventory management
- [ ] Price management by region
