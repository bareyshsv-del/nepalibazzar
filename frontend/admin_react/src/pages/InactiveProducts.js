import React, { useState, useEffect, useRef } from 'react';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import SellerSelector from '../components/SellerSelector';
import '../styles/InactiveProducts.css';
import { API_BASE_URL, getAuthConfig } from '../config/api';

const InactiveProducts = ({ user, onLogout }) => {
  const navigate = useNavigate();
  const hasLoadedRef = useRef(false);
  const [products, setProducts] = useState([]);
  const [sellers, setSellers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [searchTerm, setSearchTerm] = useState('');
  const [sortBy, setSortBy] = useState('title');
  const [sortOrder, setSortOrder] = useState('asc');

  useEffect(() => {
    // Prevent React StrictMode from calling twice in development
    if (!hasLoadedRef.current) {
      hasLoadedRef.current = true;
      loadSellers();
      loadInactiveProducts();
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
    }
  };

  const getSellerName = (sellerId) => {
    if (!sellerId) return 'Unassigned';
    const seller = sellers.find(s => s.id === sellerId);
    return seller ? seller.business_name : 'Unknown Seller';
  };

  const loadInactiveProducts = async () => {
    try {
      setLoading(true);
      const response = await axios.get(
        `${API_BASE_URL}/admin/products`,
        getAuthConfig()
      );
      const productsData = response.data.products || [];
      const mappedProducts = productsData
        .filter(p => p.isActive === false) // Only inactive products
        .map(p => ({
          id: p.id,
          title: p.name || p.title,
          description: p.description,
          basePriceUSD: p.price || p.basePriceUSD,
          quantityAvailable: p.stock || p.quantityAvailable,
          sellerId: p.seller_id || p.sellerID || '',
          discountPercentage: p.discount_percentage || p.discountPercentage || 0,
          discountStartDate: p.discount_start_date || p.discountStartDate || '',
          discountEndDate: p.discount_end_date || p.discountEndDate || '',
          minimumOrderQty: p.minimum_order_qty || p.minimumOrderQty || 1,
          shippingWeightKg: p.shipping_weight_kg || p.shippingWeightKg || 0,
          thumbnail_url: p.thumbnail_url || p.mainPhotoUrl || '',
          media: p.media || [],
          isActive: false,
        }));
      setProducts(mappedProducts);
      setError('');
    } catch (err) {
      console.error('Failed to load inactive products:', err);
      setError('Failed to load archived products');
    } finally {
      setLoading(false);
    }
  };

  const handleActivateProduct = async (product) => {
    if (window.confirm(`Activate "${product.title}"?`)) {
      try {
        await axios.put(
          `${API_BASE_URL}/admin/products/${product.id}`,
          { isActive: true },
          getAuthConfig()
        );
        setSuccess('Product activated successfully!');
        loadInactiveProducts();
        setTimeout(() => setSuccess(''), 3000);
      } catch (err) {
        setError(err.response?.data?.error || 'Failed to activate product');
      }
    }
  };

  const handleCopyAsNewProduct = async (product) => {
    try {
      const newProduct = {
        title: `${product.title} (Copy)`,
        description: product.description,
        basePriceUSD: product.basePriceUSD,
        quantityAvailable: product.quantityAvailable,
        sellerId: product.sellerId,
        discountPercentage: product.discountPercentage,
        discountStartDate: product.discountStartDate,
        discountEndDate: product.discountEndDate,
        minimumOrderQty: product.minimumOrderQty,
        shippingWeightKg: product.shippingWeightKg,
        isActive: true, // New product is active
      };

      const response = await axios.post(
        `${API_BASE_URL}/admin/products`,
        newProduct,
        getAuthConfig()
      );

      setSuccess(`Created new product from "${product.title}"`);
      loadInactiveProducts();
      // Optionally navigate to active products after successful copy
      setTimeout(() => {
        navigate('/products');
      }, 1500);
    } catch (err) {
      setError(err.response?.data?.error || 'Failed to copy product');
    }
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
      getSellerName(p.sellerId).toLowerCase().includes(searchTerm.toLowerCase())
    );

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
    <div className="inactive-products-container">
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

      <div className="inactive-products-content">
        <div className="header">
          <div className="header-title">
            <button className="back-button" onClick={goToDashboard}>
              ← Back to Dashboard
            </button>
            <h2>📦 Archived Products</h2>
            <button
              className="btn-active-products"
              onClick={() => navigate('/products')}
            >
              → Active Products
            </button>
          </div>
        </div>

        {error && <div className="error-message">{error}</div>}
        {success && <div className="success-message">{success}</div>}

        <div className="products-table-container">
          {loading ? (
            <div className="loading-message">Loading archived products...</div>
          ) : products.length === 0 ? (
            <div className="empty-message">
              No archived products. All products are active! 🎉
            </div>
          ) : (
            <>
              {/* Search and Sort Controls */}
              <div className="table-controls">
                <div className="search-box">
                  <input
                    type="text"
                    placeholder="🔍 Search archived products..."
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
                Showing {getFilteredAndSortedProducts().length} of {products.length} archived products
              </div>

              <table className="products-table">
                <thead>
                  <tr>
                    <th className="thumbnail-col">Image</th>
                    <th>Title</th>
                    <th>Seller</th>
                    <th>Price (USD)</th>
                    <th>Stock</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {getFilteredAndSortedProducts().map((product) => (
                    <tr key={product.id} className="product-row">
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
                      <td>{getSellerName(product.sellerId)}</td>
                      <td>${product.basePriceUSD?.toFixed(2) || '0.00'}</td>
                      <td>{product.quantityAvailable || 0}</td>
                      <td className="actions-cell">
                        <button
                          className="btn-action btn-activate"
                          onClick={() => handleActivateProduct(product)}
                          title="Mark as active"
                        >
                          ✓ Activate
                        </button>
                        <button
                          className="btn-action btn-copy"
                          onClick={() => handleCopyAsNewProduct(product)}
                          title="Create new product from this"
                        >
                          + Copy
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </>
          )}
        </div>
      </div>
    </div>
  );
};

export default InactiveProducts;
