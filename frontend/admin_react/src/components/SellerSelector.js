import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { API_BASE_URL, getAuthConfig } from '../config/api';

const SellerSelector = ({ value, onChange }) => {
  const [sellers, setSellers] = useState([]);
  const [loading, setLoading] = useState(false);
  const [autoSelectDone, setAutoSelectDone] = useState(false);

  useEffect(() => {
    loadSellers();
  }, []);  // Only run once on mount

  const loadSellers = async () => {
    try {
      setLoading(true);
      console.log('🔍 Fetching sellers from:', `${API_BASE_URL}/admin/sellers`);
      const response = await axios.get(
        `${API_BASE_URL}/admin/sellers`,
        getAuthConfig()
      );
      console.log('✅ Full API response:', response);
      console.log('Response status:', response.status);
      console.log('Response data:', response.data);
      
      // Handle different response formats
      let sellersList = [];
      if (response.data && response.data.sellers && Array.isArray(response.data.sellers)) {
        sellersList = response.data.sellers;
      } else if (Array.isArray(response.data)) {
        sellersList = response.data;
      }
      
      console.log('Parsed sellers list:', sellersList);
      console.log('Sellers count:', sellersList.length);
      
      setSellers(sellersList);
    } catch (err) {
      console.error('❌ Failed to load sellers:', err);
      console.error('Error status:', err.response?.status);
      console.error('Error data:', err.response?.data);
      console.error('Full error:', err);
    } finally {
      setLoading(false);
    }
  };

  // Separate effect for auto-selection to avoid stale closure issues
  useEffect(() => {
    if (!autoSelectDone && !value && sellers.length > 0) {
      const nbSeller = sellers.find(s => s.business_name === 'Nepali Bazzar');
      console.log('🔧 Nepali Bazzar auto-select check - found:', !!nbSeller, 'value:', value);
      if (nbSeller) {
        console.log('🔧 Auto-selecting Nepali Bazzar seller for new product, calling onChange with id:', nbSeller.id);
        onChange(nbSeller.id);
        setAutoSelectDone(true);
      }
    }
  }, [sellers, value, onChange, autoSelectDone]);

  return (
    <div className="form-group">
      <label>Seller/Vendor *</label>
      <select
        value={value}
        onChange={(e) => onChange(e.target.value)}
        required
        disabled={loading}
      >
        <option value="">Select a seller...</option>
        {sellers.map((seller) => (
          <option key={seller.id} value={seller.id}>
            {seller.business_name}
          </option>
        ))}
      </select>
      {loading && <small className="loading-text">Loading sellers...</small>}
    </div>
  );
};

export default SellerSelector;
