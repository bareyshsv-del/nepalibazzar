import React, { useState, useEffect, useRef } from 'react';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import ProductDetailModal from './ProductDetailModal';
import SellerSelector from '../components/SellerSelector';
import '../styles/ProductManagement.css';
import { API_BASE_URL, getAuthConfig } from '../config/api';

const ProductManagement = ({ user, onLogout }) => {
  const navigate = useNavigate();
  const hasLoadedRef = useRef(false);
  const [products, setProducts] = useState([]);
  const [sellers, setSellers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [selectedProduct, setSelectedProduct] = useState(null);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');
  const [sortBy, setSortBy] = useState('title'); // title, price, stock, created
  const [sortOrder, setSortOrder] = useState('asc'); // asc, desc

  useEffect(() => {
    // Prevent React StrictMode from calling twice in development
    if (!hasLoadedRef.current) {
      hasLoadedRef.current = true;
      loadSellers();
      loadProducts();
    }
  }, []);

  const loadSellers = async () => {
    try {
      const response = await axios.get(
        `${API_BASE_URL}/admin/sellers`,
        getAuthConfig()
      );
      const sellersData = response.data.sellers || [];
      setSellers(sellersData);
    } catch (err) {
      console.error('Failed to load sellers:', err);
      // Don't set error as it's not critical
    }
  };

  const getSellerName = (product) => {
    // For lightweight grid response, seller name is already included
    if (product.seller) return product.seller;
    // Fallback for old responses
    if (!product.sellerId) return 'Unassigned';
    const seller = sellers.find(s => s.id === product.sellerId);
    return seller ? seller.business_name : 'Unknown Seller';
  };

  const loadProducts = async () => {
    try {
      setLoading(true);
      console.log('📦 Loading products from lightweight grid endpoint:', `${API_BASE_URL}/admin/products/grid`);
      const response = await axios.get(
        `${API_BASE_URL}/admin/products/grid`,
        getAuthConfig()
      );
      console.log('✅ Products API response:', response.data);
      // API returns products in response.data.products
      const productsData = response.data.products || [];
      console.log('📊 Products data (lightweight):', productsData);
      const mappedProducts = productsData.map(p => ({
        id: p.id,
        title: p.name,
        description: '', // Not included in lightweight response
        basePriceUSD: p.price,
        quantityAvailable: p.stock,
        soldQuantity: p.sold_quantity || 0,
        sellerId: '', // Not included in lightweight response
        seller: p.seller, // Seller name from grid endpoint
        discountPercentage: p.discount_percentage || 0,
        discountStartDate: '',
        discountEndDate: '',
        minimumOrderQty: 1,
        shippingWeightKg: 0,
        thumbnail_url: p.thumbnail_url,
        media: [],
        attributes: {},
        option_groups: [],
        isActive: true, // Not included in lightweight response
      }));
      setProducts(mappedProducts);
      setError('');
    } catch (err) {
      console.error('❌ Failed to load products:', err.response?.data || err.message);
      console.error('🔍 Full error object:', err);
      setError('Failed to load products');
    } finally {
      setLoading(false);
    }
  };

  
  const handleDeleteProduct = async (id) => {
    if (window.confirm('Are you sure you want to delete this product?')) {
      try {
        await axios.delete(
          `${API_BASE_URL}/admin/products/${id}`,
          getAuthConfig()
        );
        setSuccess('Product deleted successfully!');
        loadProducts();
        setTimeout(() => setSuccess(''), 3000);
      } catch (err) {
        setError(err.response?.data?.error || 'Failed to delete product');
      }
    }
  };

  const handleProductClick = async (product) => {
    console.log('📦 Product clicked:', product);
    console.log(`📋 Fetching full details for product: ${product.id} - ${product.title}`);
    try {
      setLoading(true);
      const response = await axios.get(
        `${API_BASE_URL}/admin/products/${product.id}`,
        getAuthConfig()
      );
      const fullProduct = response.data.data || response.data;
      console.log('✅ Full product details loaded:', fullProduct);
      setSelectedProduct(fullProduct);
      setIsModalOpen(true);
    } catch (err) {
      console.error('❌ Failed to load product details:', err);
      setError('Failed to load product details');
    } finally {
      setLoading(false);
    }
  };

  const closeModal = () => {
    console.log('❌ Closing modal, resetting selectedProduct');
    setIsModalOpen(false);
    setSelectedProduct(null);
  };

  const handleModalSave = async () => {
    loadProducts();
    closeModal();
  };

  const handleLogout = () => {
    onLogout();
    navigate('/login');
  };

  const goToDashboard = () => {
    navigate('/dashboard');
  };



  // Filter and sort products
  const getFilteredAndSortedProducts = () => {
    let filtered = products.filter(p => 
      p.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
      getSellerName(p).toLowerCase().includes(searchTerm.toLowerCase())
    );

    // Sort
    filtered.sort((a, b) => {
      let compareValue = 0;
      switch(sortBy) {
        case 'price':
          compareValue = a.basePriceUSD - b.basePriceUSD;
          break;
        case 'stock':
          compareValue = a.quantityAvailable - b.quantityAvailable;
          break;
        case 'title':
        default:
          compareValue = a.title.localeCompare(b.title);
      }
      return sortOrder === 'asc' ? compareValue : -compareValue;
    });

    return filtered;
  };

  return (
    <div className="product-management-container">
      <nav className="navbar">
        <div className="navbar-left">
          <h1 className="navbar-title">Nepal Bazaar Admin</h1>
        </div>
        <div className="navbar-right">
          <span className="user-email">{user?.email}</span>
          <button className="logout-button" onClick={handleLogout}>
            Logout
          </button>
        </div>
      </nav>

      <div className="product-management-content">
        <div className="header">
          <div className="header-title">
            <button className="back-button" onClick={goToDashboard}>
              ← Back to Dashboard
            </button>
            <h2>Manage Products</h2>
            <button
              className="btn-primary"
              onClick={() => {
                setSelectedProduct(null);
                setIsModalOpen(true);
              }}
            >
              + New Product
            </button>
          </div>
        </div>

        {error && <div className="error-message">{error}</div>}
        {success && <div className="success-message">{success}</div>}

        <div className="products-table-container">
          {loading ? (
            <div className="loading-message">Loading products...</div>
          ) : products.length === 0 ? (
            <div className="empty-message">
              No products found. Create one to get started!
            </div>
          ) : (
            <>
              {/* Search and Sort Controls */}
              <div className="table-controls">
                <div className="search-box">
                  <input
                    type="text"
                    placeholder="🔍 Search products by name or seller..."
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                    className="search-input"
                  />
                </div>
                <div className="sort-controls">
                  <select 
                    value={sortBy}
                    onChange={(e) => setSortBy(e.target.value)}
                    className="sort-select"
                  >
                    <option value="title">Sort by Name</option>
                    <option value="price">Sort by Price</option>
                    <option value="stock">Sort by Stock</option>
                  </select>
                  <button 
                    className="sort-order-btn"
                    onClick={() => setSortOrder(sortOrder === 'asc' ? 'desc' : 'asc')}
                    title={`Currently sorting ${sortOrder === 'asc' ? 'ascending' : 'descending'}`}
                  >
                    {sortOrder === 'asc' ? '↑' : '↓'}
                  </button>
                </div>
              </div>

              {/* Results Count */}
              <div className="table-info">
                Showing {getFilteredAndSortedProducts().length} of {products.length} products
              </div>

              <table className="products-table">
                <thead>
                  <tr>
                    <th className="thumbnail-col">Image</th>
                    <th>Title</th>
                    <th>Seller</th>
                    <th>Price (USD)</th>
                    <th>Discount</th>
                    <th>Quantity</th>
                  </tr>
                </thead>
                <tbody>
                  {getFilteredAndSortedProducts().map((product) => (
                    <tr 
                      key={product.id}
                      className="product-row"
                      onClick={() => handleProductClick(product)}
                      style={{ cursor: 'pointer' }}
                    >
                      <td className="thumbnail-col">
                        {product.thumbnail_url ? (
                          <img 
                            src={product.thumbnail_url.startsWith('/') 
                              ? `${API_BASE_URL.replace('/api/v1', '')}${product.thumbnail_url}`
                              : product.thumbnail_url
                            }
                            alt={product.title}
                            className="product-thumbnail"
                            onError={(e) => {
                              e.target.style.display = 'none';
                            }}
                          />
                        ) : (
                          <div className="no-image">📷</div>
                        )}
                      </td>
                      <td className="title-cell">{product.title}</td>
                    <td>{getSellerName(product)}</td>
                    <td>${product.basePriceUSD?.toFixed(2) || '0.00'}</td>
                    <td>
                      {product.discountPercentage > 0
                        ? `${product.discountPercentage}%`
                        : '-'}
                    </td>
                    <td>{product.quantityAvailable || 0}</td>
                  </tr>
                ))}
              </tbody>
            </table>
            </>
          )}
        </div>

        {isModalOpen && (
          <ProductDetailModal
            product={selectedProduct}
            isOpen={isModalOpen}
            onClose={closeModal}
            onSave={handleModalSave}
          />
        )}
      </div>
    </div>
  );
};

export default ProductManagement;
