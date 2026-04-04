import React, { useState, useEffect } from 'react';
import axios from 'axios';
import SellerSelector from '../components/SellerSelector';
import CategorySelector from '../components/CategorySelector';
import ImageUploader from '../components/ImageUploader';
import { API_BASE_URL, getAuthConfig } from '../config/api';
import '../styles/ProductDetailModal.css';

// Helper function to convert ISO date strings to datetime-local format
const formatDateForInput = (isoDateString) => {
  if (!isoDateString) return '';
  try {
    // Remove 'Z' and convert to local datetime format (YYYY-MM-DDTHH:mm)
    const date = new Date(isoDateString);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hours = String(date.getHours()).padStart(2, '0');
    const minutes = String(date.getMinutes()).padStart(2, '0');
    return `${year}-${month}-${day}T${hours}:${minutes}`;
  } catch (error) {
    console.error('❌ Error formatting date:', isoDateString, error);
    return '';
  }
};

const ProductDetailModal = ({ product, isOpen, onClose, onSave }) => {
  const [formData, setFormData] = useState({
    title: '',
    description: '',
    basePriceUSD: 0,
    quantityAvailable: 0,
    category: '',
    sellerId: '',
    ownershipType: 'NB_OWNED',
    discountPercentage: 0,
    discountStartDate: '',
    discountEndDate: '',
    minimumOrderQty: 1,
    shippingWeightKg: 0,
    isActive: true,
  });
  const [images, setImages] = useState([]);
  const [thumbnail, setThumbnail] = useState('');
  const [metadata, setMetadata] = useState([]); // Array of {key, value} objects
  const [options, setOptions] = useState([]); // Array of {name, type, simpleValues, pricedValues}
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  // Debug: Track when formData changes
  useEffect(() => {
    console.log('🔴 FORMDATA CHANGED:', { title: formData.title, price: formData.basePriceUSD, seller: formData.sellerId });
    console.trace('  Stack trace of what changed formData:');
  }, [formData]);

  useEffect(() => {
    console.log('🔄 useEffect triggered - product:', product?.id || 'null', 'isOpen:', isOpen);
    
    if (product && isOpen) {
      console.log('🔧 ProductDetailModal - Loading product:', product);
      console.log('  - Product ID:', product.id);
      console.log('  - Title:', product.title || product.name);
      console.log('  - Media count:', product.media?.length || 0);
      console.log('  - Thumbnail:', product.thumbnail_url || product.mainPhotoUrl);
      const newFormData = {
        title: product.title || product.name || '',
        description: product.description || '',
        basePriceUSD: product.basePriceUSD || product.price || 0,
        quantityAvailable: product.quantityAvailable || product.stock || 0,
        category: product.category || product.primary_category_id || product.category_id || '',
        sellerId: product.sellerId || product.seller_id || '',
        ownershipType: product.ownershipType || product.ownership_type || 'NB_OWNED',
        discountPercentage: product.discount_percentage || product.discountPercentage || 0,
        discountStartDate: formatDateForInput(product.discount_start_date || product.discountStartDate) || '',
        discountEndDate: formatDateForInput(product.discount_end_date || product.discountEndDate) || '',
        minimumOrderQty: product.minimum_order_qty || product.minimumOrderQty || 1,
        shippingWeightKg: product.shipping_weight_kg || product.shippingWeightKg || 0,
        isActive: product.isActive !== false,
      };
      console.log('📝 Setting formData to:', newFormData);
      console.log('📍 Specifically - minQty:', newFormData.minimumOrderQty, 'weight:', newFormData.shippingWeightKg, 'discountPct:', newFormData.discountPercentage);
      setFormData(newFormData);
      setThumbnail(product.thumbnail_url || product.mainPhotoUrl || '');
      const productMedia = product.media || [];
      console.log('🖼️  Product media loaded:', productMedia);
      setImages(productMedia);
      
      // Load metadata from product.attributes
      const metadataArray = product.attributes 
        ? Object.entries(product.attributes).map(([key, value]) => ({ key, value }))
        : [];
      console.log('📋 Metadata loaded:', metadataArray);
      setMetadata(metadataArray);
      
      // Load options from product.option_groups
      const optionsArray = product.option_groups || [];
      console.log('🎯 Options loaded:', optionsArray);
      setOptions(optionsArray);
      
      setError('');
      setSuccess('');
    } else {
      console.log('⏭️  useEffect skipped - product:', !!product, 'isOpen:', isOpen);
      // Reset form when modal closes to clear old data
      console.log('🧹 Clearing form data');
      const emptyFormData = {
        title: '',
        description: '',
        basePriceUSD: 0,
        quantityAvailable: 0,
        category: '',
        sellerId: '',
        discountPercentage: 0,
        discountStartDate: '',
        discountEndDate: '',
        minimumOrderQty: 1,
        shippingWeightKg: 0,
        isActive: true,
      };
      setFormData(emptyFormData);
      setThumbnail('');
      setImages([]);
      setMetadata([]);
      setOptions([]);
    }
  }, [product, isOpen]);

  const handleInputChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData({
      ...formData,
      [name]: type === 'checkbox' ? checked : value,
    });
  };

  const handleSave = async () => {
    console.log('💾 SAVE CLICKED - Current formData:', formData);
    if (!formData.title || !formData.description || parseFloat(formData.basePriceUSD) <= 0) {
      setError('Please fill in all required fields');
      console.error('❌ Validation failed - missing required fields');
      return;
    }

    setLoading(true);
    try {
      // Format media array - ensure proper structure
      const mediaArray = images.map((img, index) => {
        const normalized = {
          type: 'photo',
          // Handle both API formats (capitalized and lowercase)
          url: img.url || img.URL || img.image_url || img.media_url || '',
          order: img.order !== undefined ? img.order : (img.Order !== undefined ? img.Order : index),
          caption: img.caption || img.Caption || null,
        };
        console.log(`  Media item ${index}: url=${normalized.url}, order=${normalized.order}`);
        return normalized;
      }).filter(m => m.url); // Only include images with URLs

      console.log('🎬 Formatted media array for save:', mediaArray, `(${mediaArray.length} items)`);

      // Convert metadata array to object
      const attributesObject = {};
      metadata.forEach(item => {
        if (item.key && item.value) {
          attributesObject[item.key] = item.value;
        }
      });
      console.log('📋 Metadata for save:', attributesObject);

      // Prepare option_groups with proper naming
      const optionGroupsForApi = options.map(opt => ({
        name: opt.name,
        type: opt.type, // "simple" or "priced"
        simple_values: opt.simpleValues || [],
        priced_values: opt.pricedValues || {},
      }));
      console.log('🎯 Options for save:', optionGroupsForApi);

      const payload = {
        name: formData.title,
        description: formData.description,
        price: parseFloat(formData.basePriceUSD),
        stock: parseInt(formData.quantityAvailable),
        category: formData.category,
        seller_id: formData.sellerId,
        ownership_type: formData.ownershipType,
        discount_percentage: parseFloat(formData.discountPercentage),
        discount_start_date: formData.discountStartDate ? new Date(formData.discountStartDate).toISOString() : null,
        discount_end_date: formData.discountEndDate ? new Date(formData.discountEndDate).toISOString() : null,
        minimum_order_qty: parseInt(formData.minimumOrderQty),
        shipping_weight_kg: parseFloat(formData.shippingWeightKg),
        thumbnail_url: thumbnail,
        media: mediaArray,
        attributes: attributesObject,
        option_groups: optionGroupsForApi,
      };

      console.log('📤 Sending request to:', product?.id ? `${API_BASE_URL}/admin/products/${product.id}` : `${API_BASE_URL}/admin/products`);
      console.log('📦 Payload:', JSON.stringify(payload, null, 2));
      console.log('📷 Media array items:', mediaArray.length);

      if (product?.id) {
        // Update existing product
        const response = await axios.put(
          `${API_BASE_URL}/admin/products/${product.id}`,
          payload,
          getAuthConfig()
        );
        console.log('✅ PUT response:', response);
        console.log('✅ Response data:', response.data);
        setSuccess('Product updated successfully!');
      } else {
        // Create new product
        const response = await axios.post(
          `${API_BASE_URL}/admin/products`,
          payload,
          getAuthConfig()
        );
        console.log('✅ POST response:', response);
        console.log('✅ Response data:', response.data);
        setSuccess('Product created successfully!');
      }

      setTimeout(() => {
        setSuccess('');
        onSave();
        onClose();
      }, 1500);
    } catch (err) {
      console.error('❌ Error saving product:', err);
      console.error('Error response status:', err.response?.status);
      console.error('Error response data:', err.response?.data);
      setError(err.response?.data?.error || 'Failed to save product');
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async () => {
    if (!window.confirm('Are you sure you want to delete this product?')) return;

    setLoading(true);
    try {
      await axios.delete(
        `${API_BASE_URL}/admin/products/${product.id}`,
        getAuthConfig()
      );
      setSuccess('Product deleted successfully!');
      setTimeout(() => {
        onSave();
        onClose();
      }, 1500);
    } catch (err) {
      setError(err.response?.data?.error || 'Failed to delete product');
    } finally {
      setLoading(false);
    }
  };

  if (!isOpen) return null;

  console.log('✅ RENDER: Modal is rendering with formData:', { title: formData.title, price: formData.basePriceUSD, desc: formData.description?.substring(0, 20) });

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-content" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <h2>{product?.id ? 'Edit Product' : 'Create New Product'}{product?.id ? `: ${formData.title || '[EMPTY]'}` : ''}</h2>
          <button className="close-btn" onClick={onClose}>×</button>
        </div>

        {error && <div className="error-message">{error}</div>}
        {success && <div className="success-message">{success}</div>}

        <div className="modal-body">
          <div className="form-section">
            <h3>Basic Information</h3>
            <div style={{fontSize: '12px', background: '#ffe6e6', padding: '8px', marginBottom: '10px', borderRadius: '4px'}}>
              🔍 DEBUG: title="{formData.title || '(empty)'}" | desc="{formData.description?.substring(0, 30) || '(empty)'}..." | price={formData.basePriceUSD || 0}
            </div>
            <div className="form-row">
              <div className="form-group">
                <label>Title *</label>
                <input
                  type="text"
                  name="title"
                  value={formData.title}
                  onChange={(e) => {
                    console.log('📝 Title input changed from:', formData.title, 'to:', e.target.value);
                    handleInputChange(e);
                  }}
                  required
                  placeholder="Product title"
                />
                {formData.title && <small style={{color: 'green'}}>✓ {formData.title}</small>}
              </div>
              <div className="form-group">
                <label>SKU/ID</label>
                <input type="text" value={product?.id || ''} disabled placeholder="Auto-generated" />
              </div>
            </div>

            <div className="form-group">
              <label>Description *</label>
              <textarea
                name="description"
                value={formData.description}
                onChange={handleInputChange}
                required
                placeholder="Product description"
                rows="4"
              />
              {formData.description && <small style={{color: 'green'}}>✓ {formData.description.substring(0, 50)}...</small>}
            </div>

            <div className="form-row">
              <div className="form-group">
                <label>Price (USD) *</label>
                <input
                  type="number"
                  name="basePriceUSD"
                  step="0.01"
                  value={formData.basePriceUSD}
                  onChange={handleInputChange}
                  required
                />
                {formData.basePriceUSD > 0 && <small style={{color: 'green'}}>✓ ${formData.basePriceUSD}</small>}
              </div>
              <div className="form-group">
                <label>Quantity Available *</label>
                <input
                  type="number"
                  name="quantityAvailable"
                  value={formData.quantityAvailable}
                  onChange={handleInputChange}
                  required
                  min="0"
                />
              </div>
              <div className="form-group">
                <label>Status</label>
                <label className="checkbox">
                  <input
                    type="checkbox"
                    name="isActive"
                    checked={formData.isActive}
                    onChange={handleInputChange}
                  />
                  Active
                </label>
              </div>
            </div>
          </div>

          <div className="form-section">
            <h3>Seller & Category</h3>
            <div className="form-row">
              <div className="form-group">
                <SellerSelector
                  value={formData.sellerId}
                  onChange={(id) => setFormData({ ...formData, sellerId: id })}
                />
              </div>
              <div className="form-group">
                <label>Category *</label>
                <CategorySelector
                  value={formData.category}
                  onChange={(id) => setFormData({ ...formData, category: id })}
                />
              </div>
            </div>

            <div className="form-row">
              <div className="form-group">
                <label>Ownership Type *</label>
                <select
                  name="ownershipType"
                  value={formData.ownershipType}
                  onChange={handleInputChange}
                  required
                >
                  <option value="NB_OWNED">NepaliBazzar Owned</option>
                  <option value="SELLER_OWNED">Seller Owned</option>
                  <option value="NB_REPRESENTED">NepaliBazzar Represented</option>
                </select>
              </div>
            </div>

            <h3 style={{ marginTop: '20px' }}>Pricing & Discounts</h3>
            <div className="form-row">
              <div className="form-group">
                <label>Discount (%)</label>
                <input
                  type="number"
                  name="discountPercentage"
                  value={formData.discountPercentage}
                  onChange={handleInputChange}
                  min="0"
                  max="100"
                  step="0.01"
                />
              </div>
              <div className="form-group">
                <label>Discount Start Date</label>
                <input
                  type="datetime-local"
                  name="discountStartDate"
                  value={formData.discountStartDate}
                  onChange={handleInputChange}
                />
              </div>
              <div className="form-group">
                <label>Discount End Date</label>
                <input
                  type="datetime-local"
                  name="discountEndDate"
                  value={formData.discountEndDate}
                  onChange={handleInputChange}
                />
              </div>
            </div>
          </div>

          <div className="form-section">
            <h3>Shipping & Logistics</h3>
            <div style={{fontSize: '12px', background: '#e6f3ff', padding: '8px', marginBottom: '10px', borderRadius: '4px'}}>
              🔍 DEBUG: minQty={formData.minimumOrderQty || '(empty)'} | weight={formData.shippingWeightKg || '(empty)'}
            </div>
            <div className="form-row">
              <div className="form-group">
                <label>Minimum Order Qty</label>
                <input
                  type="number"
                  name="minimumOrderQty"
                  value={formData.minimumOrderQty}
                  onChange={handleInputChange}
                  min="1"
                />
              </div>
              <div className="form-group">
                <label>Weight (kg)</label>
                <input
                  type="number"
                  name="shippingWeightKg"
                  step="0.1"
                  value={formData.shippingWeightKg}
                  onChange={handleInputChange}
                />
              </div>
            </div>
          </div>

          <div className="form-section">
            <h3>📋 Product Metadata</h3>
            <p style={{fontSize: '12px', color: '#666', marginBottom: '15px'}}>
              Add custom attributes (e.g., material=wood, height=2ft) to describe product specifications
            </p>
            
            {metadata.length > 0 && (
              <div className="metadata-list" style={{marginBottom: '15px'}}>
                {metadata.map((item, index) => (
                  <div key={index} className="metadata-item" style={{
                    display: 'flex',
                    gap: '8px',
                    marginBottom: '8px',
                    padding: '8px',
                    background: '#f5f5f5',
                    borderRadius: '4px',
                    alignItems: 'center'
                  }}>
                    <span style={{flex: 1, fontWeight: 'bold'}}>{item.key}:</span>
                    <span style={{flex: 1}}>{item.value}</span>
                    <button
                      type="button"
                      onClick={() => {
                        const newMetadata = metadata.filter((_, i) => i !== index);
                        setMetadata(newMetadata);
                      }}
                      className="btn-small"
                      style={{background: '#ff6b6b', color: 'white'}}
                      title="Remove this metadata"
                    >
                      ✕
                    </button>
                  </div>
                ))}
              </div>
            )}
            
            <div className="add-metadata" style={{
              padding: '12px',
              background: '#f9f9f9',
              border: '1px solid #ddd',
              borderRadius: '4px'
            }}>
              <div className="form-row">
                <div className="form-group" style={{flex: 1}}>
                  <label>Key</label>
                  <input
                    type="text"
                    placeholder="e.g., material"
                    id="meta-key"
                    style={{width: '100%'}}
                  />
                </div>
                <div className="form-group" style={{flex: 1}}>
                  <label>Value</label>
                  <input
                    type="text"
                    placeholder="e.g., wooden"
                    id="meta-value"
                    style={{width: '100%'}}
                  />
                </div>
                <button
                  type="button"
                  onClick={() => {
                    const keyInput = document.getElementById('meta-key');
                    const valueInput = document.getElementById('meta-value');
                    if (keyInput.value && valueInput.value) {
                      setMetadata([...metadata, {
                        key: keyInput.value,
                        value: valueInput.value
                      }]);
                      keyInput.value = '';
                      valueInput.value = '';
                    }
                  }}
                  className="btn-small"
                  style={{
                    background: '#4CAF50',
                    color: 'white',
                    marginTop: '20px',
                    alignSelf: 'flex-end'
                  }}
                  title="Add new metadata"
                >
                  + Add
                </button>
              </div>
            </div>
          </div>

          <div className="form-section">
            <h3>🎯 Product Options & Variants</h3>
            <p style={{fontSize: '12px', color: '#666', marginBottom: '15px'}}>
              Add options like Size or Color. Each option can be simple (like colors) or have price variations (like sizes)
            </p>
            
            {/* Display existing options */}
            {options.length > 0 && (
              <div className="options-list" style={{marginBottom: '20px'}}>
                {options.map((opt, optIndex) => (
                  <div key={optIndex} className="option-card" style={{
                    padding: '12px',
                    background: '#f0f7ff',
                    border: '1px solid #ddd',
                    borderRadius: '4px',
                    marginBottom: '12px'
                  }}>
                    <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px'}}>
                      <h4 style={{margin: 0}}>{opt.name} {opt.type === 'simple' && '(simple)'} {opt.type === 'priced' && '(with prices)'}</h4>
                      <button
                        type="button"
                        onClick={() => {
                          const newOptions = options.filter((_, i) => i !== optIndex);
                          setOptions(newOptions);
                        }}
                        className="btn-small"
                        style={{background: '#ff6b6b', color: 'white'}}
                        title="Remove this option"
                      >
                        ✕ Delete
                      </button>
                    </div>
                    
                    <div style={{fontSize: '12px', color: '#666', marginBottom: '8px'}}>
                      Type: <strong>
                        {opt.type === 'simple' && 'Simple (No pricing)'}
                        {opt.type === 'priced' && 'Priced (With pricing)'}
                      </strong>
                    </div>
                    
                    {/* Display simple values */}
                    {opt.type === 'simple' && opt.simpleValues && opt.simpleValues.length > 0 && (
                      <div style={{marginTop: '8px'}}>
                        <strong>Values:</strong> {opt.simpleValues.join(', ')}
                      </div>
                    )}
                    
                    {/* Display priced values */}
                    {opt.type === 'priced' && opt.pricedValues && Object.keys(opt.pricedValues).length > 0 && (
                      <div style={{marginTop: '8px'}}>
                        <strong>Values & Prices:</strong>
                        <ul style={{margin: '5px 0', paddingLeft: '20px'}}>
                          {Object.entries(opt.pricedValues).map(([key, value]) => (
                            <li key={key}>{key}: ${parseFloat(value).toFixed(2)}</li>
                          ))}
                        </ul>
                      </div>
                    )}
                  </div>
                ))}
              </div>
            )}
            
            {/* Add new option form */}
            <div className="add-option-form" style={{
              padding: '15px',
              background: '#f9f9f9',
              border: '1px solid #ddd',
              borderRadius: '4px'
            }}>
              <h4 style={{marginTop: 0}}>Add New Option</h4>
              
              <div className="form-row">
                <div className="form-group" style={{flex: 1}}>
                  <label>Option Name (e.g., Size, Color)</label>
                  <input
                    type="text"
                    placeholder="e.g., Size"
                    id="opt-name"
                    style={{width: '100%'}}
                  />
                </div>
                
                <div className="form-group" style={{flex: 1}}>
                  <label>Type</label>
                  <select id="opt-type" style={{width: '100%'}} onChange={(e) => {
                    const simpleSection = document.getElementById('simple-values-section');
                    const pricedSection = document.getElementById('priced-values-section');
                    simpleSection.style.display = 'none';
                    pricedSection.style.display = 'none';
                    
                    if (e.target.value === 'simple') {
                      simpleSection.style.display = 'block';
                    } else if (e.target.value === 'priced') {
                      pricedSection.style.display = 'block';
                    }
                  }}>
                    <option value="simple">Simple (like colors)</option>
                    <option value="priced">Priced (like sizes with prices)</option>
                  </select>
                </div>
              </div>
              
              {/* Simple values input */}
              <div id="simple-values-section">
                <div className="form-group">
                  <label>Values (comma-separated)</label>
                  <input
                    type="text"
                    placeholder="e.g., Red, Blue, Green"
                    id="opt-simple-values"
                    style={{width: '100%'}}
                  />
                  <small style={{color: '#666'}}>Separate multiple values with commas</small>
                </div>
              </div>
              
              {/* Priced values input */}
              <div id="priced-values-section" style={{display: 'none'}}>
                <div className="form-group">
                  <label>Add Value & Price</label>
                  <div style={{display: 'flex', gap: '8px', marginBottom: '8px'}}>
                    <input
                      type="text"
                      placeholder="e.g., Large"
                      id="opt-priced-name"
                      style={{flex: 1}}
                    />
                    <input
                      type="number"
                      placeholder="Price"
                      step="0.01"
                      id="opt-priced-price"
                      style={{flex: 1}}
                    />
                    <button
                      type="button"
                      onClick={() => {
                        const nameInput = document.getElementById('opt-priced-name');
                        const priceInput = document.getElementById('opt-priced-price');
                        if (nameInput.value && priceInput.value) {
                          const list = document.getElementById('priced-values-list');
                          const li = document.createElement('li');
                          const dataStr = `${nameInput.value}$${parseFloat(priceInput.value).toFixed(2)}`;
                          li.dataset.value = dataStr;
                          li.innerHTML = `<span>${nameInput.value}: $${parseFloat(priceInput.value).toFixed(2)}</span>
                            <button type="button" style="background: #ff6b6b; color: white; border: none; padding: 2px 6px; cursor: pointer;">✕</button>`;
                          li.style.display = 'flex';
                          li.style.justifyContent = 'space-between';
                          li.style.alignItems = 'center';
                          li.style.padding = '4px';
                          li.style.marginBottom = '4px';
                          li.style.background = '#fff';
                          li.style.borderRadius = '2px';
                          li.querySelector('button').onclick = () => li.remove();
                          list.appendChild(li);
                          nameInput.value = '';
                          priceInput.value = '';
                        }
                      }}
                      className="btn-small"
                      style={{background: '#4CAF50', color: 'white', padding: '6px 12px'}}
                    >
                      +
                    </button>
                  </div>
                </div>
                <div className="form-group">
                  <label>Added Values:</label>
                  <ul id="priced-values-list" style={{
                    listStyle: 'none',
                    padding: '8px',
                    background: '#fff',
                    border: '1px solid #ddd',
                    borderRadius: '2px',
                    maxHeight: '150px',
                    overflowY: 'auto'
                  }} />
                </div>
              </div>
              
              <button
                type="button"
                onClick={() => {
                  const nameInput = document.getElementById('opt-name');
                  const typeSelect = document.getElementById('opt-type');
                  const optionType = typeSelect.value;
                  
                  if (!nameInput.value) {
                    alert('Please enter an option name');
                    return;
                  }
                  
                  let newOption = {
                    name: nameInput.value,
                    type: optionType,
                    simpleValues: [],
                    pricedValues: {}
                  };
                  
                  if (optionType === 'simple') {
                    const simpleValuesInput = document.getElementById('opt-simple-values');
                    if (!simpleValuesInput.value) {
                      alert('Please enter at least one value');
                      return;
                    }
                    newOption.simpleValues = simpleValuesInput.value.split(',').map(v => v.trim()).filter(v => v);
                    simpleValuesInput.value = '';
                  } else if (optionType === 'priced') {
                    const pricesList = document.getElementById('priced-values-list');
                    if (pricesList.children.length === 0) {
                      alert('Please add at least one price variant');
                      return;
                    }
                    Array.from(pricesList.children).forEach(li => {
                      const text = li.querySelector('span').textContent;
                      const [key, priceStr] = text.split(': $');
                      newOption.pricedValues[key] = parseFloat(priceStr);
                    });
                    pricesList.innerHTML = '';
                  }
                  
                  setOptions([...options, newOption]);
                  nameInput.value = '';
                  typeSelect.value = 'simple';
                  document.getElementById('opt-simple-values').value = '';
                  document.getElementById('simple-values-section').style.display = 'block';
                  document.getElementById('priced-values-section').style.display = 'none';
                }}
                className="btn-small"
                style={{
                  background: '#4CAF50',
                  color: 'white',
                  padding: '8px 16px',
                  marginTop: '10px'
                }}
              >
                + Add Option
              </button>
            </div>
          </div>

          <div className="form-section">
            <ImageUploader
              productId={product?.id}
              images={images}
              onImagesChange={setImages}
              onThumbnailChange={setThumbnail}
              currentThumbnail={thumbnail}
            />
          </div>
        </div>

        <div className="modal-footer">
          <button
            className="btn-delete"
            onClick={handleDelete}
            disabled={loading}
          >
            🗑️ Delete Product
          </button>
          <div className="action-buttons">
            <button
              className="btn-cancel"
              onClick={onClose}
              disabled={loading}
            >
              Cancel
            </button>
            <button
              className="btn-save"
              onClick={handleSave}
              disabled={loading}
            >
              {loading ? 'Saving...' : 'Save Changes'}
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default ProductDetailModal;
