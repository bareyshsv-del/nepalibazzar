import React, { useState, useEffect, useRef } from 'react';
import axios from 'axios';
import { API_BASE_URL, getAuthConfig } from '../config/api';
import '../styles/CategorySelector.css';

const CategorySelector = ({ value, onChange }) => {
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');
  const [isOpen, setIsOpen] = useState(false);
  const wrapperRef = useRef(null);

  useEffect(() => {
    loadCategories();
  }, []);

  useEffect(() => {
    // Close dropdown when clicking outside
    const handleClickOutside = (event) => {
      if (wrapperRef.current && !wrapperRef.current.contains(event.target)) {
        setIsOpen(false);
      }
    };

    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  const loadCategories = async () => {
    try {
      setLoading(true);
      console.log('🔍 Fetching categories from:', `${API_BASE_URL}/admin/categories/tree`);
      const response = await axios.get(
        `${API_BASE_URL}/admin/categories/tree`,
        getAuthConfig()
      );
      console.log('✅ Categories loaded:', response.data);
      
      // Handle different response formats
      let categoriesList = [];
      if (response.data && response.data.categories && Array.isArray(response.data.categories)) {
        categoriesList = response.data.categories;
      } else if (Array.isArray(response.data)) {
        categoriesList = response.data;
      }
      
      setCategories(categoriesList);
    } catch (err) {
      console.error('❌ Failed to load categories:', err);
    } finally {
      setLoading(false);
    }
  };

  // Flatten nested categories into a single list
  const flattenCategories = (items, prefix = '') => {
    let result = [];
    items?.forEach(cat => {
      result.push({
        id: cat.id,
        name: prefix ? `${prefix} → ${cat.name}` : cat.name,
        depth: prefix ? (prefix.match(/→/g)?.length || 0) + 1 : 0,
      });
      if (cat.children && cat.children.length > 0) {
        result = result.concat(flattenCategories(cat.children, prefix ? `${prefix} → ${cat.name}` : cat.name));
      }
    });
    return result;
  };

  const flatCategories = flattenCategories(categories);

  // Filter categories based on search term
  const filteredCategories = flatCategories.filter(cat =>
    cat.name.toLowerCase().includes(searchTerm.toLowerCase())
  );

  // Get selected category name
  const selectedCategory = flatCategories.find(cat => cat.id === value);

  const handleSelect = (categoryId) => {
    onChange(categoryId);
    setSearchTerm('');
    setIsOpen(false);
  };

  return (
    <div className="category-selector-wrapper" ref={wrapperRef}>
      <div 
        className="category-selector-input"
        onClick={() => setIsOpen(!isOpen)}
      >
        <input
          type="text"
          placeholder={loading ? 'Loading categories...' : 'Search categories...'}
          value={isOpen ? searchTerm : (selectedCategory?.name || '')}
          onChange={(e) => {
            setSearchTerm(e.target.value);
            setIsOpen(true);
          }}
          onFocus={() => setIsOpen(true)}
          disabled={loading}
          className="category-input"
        />
        <span className="dropdown-arrow">▼</span>
      </div>

      {isOpen && !loading && (
        <div className="category-dropdown">
          {filteredCategories.length > 0 ? (
            filteredCategories.map((cat) => (
              <div
                key={cat.id}
                className={`category-option ${value === cat.id ? 'selected' : ''}`}
                onClick={() => handleSelect(cat.id)}
                style={{ paddingLeft: `${8 + cat.depth * 16}px` }}
              >
                {cat.name}
              </div>
            ))
          ) : (
            <div className="category-option disabled">No categories found</div>
          )}
        </div>
      )}
    </div>
  );
};

export default CategorySelector;

