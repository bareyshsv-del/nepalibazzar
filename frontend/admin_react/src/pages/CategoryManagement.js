import React, { useState, useEffect, useRef } from 'react';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import '../styles/CategoryManagement.css';
import { API_BASE_URL, getAuthConfig } from '../config/api';

const CategoryManagement = ({ user, onLogout }) => {
  const navigate = useNavigate();
  const hasLoadedRef = useRef(false);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [showForm, setShowForm] = useState(false);
  const [expandedIds, setExpandedIds] = useState(new Set());
  const [searchTerm, setSearchTerm] = useState('');
  const [openMenuId, setOpenMenuId] = useState(null);
  const [showDialog, setShowDialog] = useState(false);
  const [editingCategory, setEditingCategory] = useState(null);
  const [thumbnail, setThumbnail] = useState('');
  const [thumbnailFile, setThumbnailFile] = useState(null);
  const [formData, setFormData] = useState({
    name: '',
    slug: '',
    description: '',
    parentId: '',
    displayOrder: 1,
    level: 0,
  });
  const [formError, setFormError] = useState('');
  const [formLoading, setFormLoading] = useState(false);

  useEffect(() => {
    // Prevent React StrictMode from calling twice in development
    if (!hasLoadedRef.current) {
      hasLoadedRef.current = true;
      loadCategories();
    }
  }, []);

  const loadCategories = async () => {
    try {
      setLoading(true);
      const response = await axios.get(
        `${API_BASE_URL}/admin/categories/tree`,
        getAuthConfig()
      );
      // API returns categories directly as an array in response.data
      const categoriesData = Array.isArray(response.data) ? response.data : (response.data.categories || response.data.data || []);
      setCategories(categoriesData);
      setError('');
    } catch (err) {
      console.error('Failed to load categories:', err);
      setError('Failed to load categories');
    } finally {
      setLoading(false);
    }
  };

  const handleCreateCategory = async (e) => {
    e.preventDefault();
    setFormError('');

    if (!formData.name.trim()) {
      setFormError('Category name is required');
      return;
    }

    // Auto-generate slug if not already set
    const finalSlug = formData.slug || generateSlug(formData.name);
    if (!finalSlug) {
      setFormError('Category name must be valid to generate slug');
      return;
    }

    setFormLoading(true);
    try {
      // Build API payload with snake_case field names
      const apiPayload = {
        name: formData.name,
        slug: finalSlug,
        description: formData.description,
        display_order: formData.displayOrder,
      };
      
      // Only include parent_category_id if it's a subcategory (non-empty)
      if (formData.parentId) {
        apiPayload.parent_category_id = formData.parentId;
      }

      const isUpdating = !!editingCategory;
      const url = isUpdating 
        ? `${API_BASE_URL}/admin/categories/${editingCategory.id}`
        : `${API_BASE_URL}/admin/categories`;
      
      // Only allow FormData with thumbnail on POST (new categories)
      // PUT (updates) only supports JSON
      if (thumbnailFile && !isUpdating) {
        const formDataMultipart = new FormData();
        formDataMultipart.append('name', formData.name);
        formDataMultipart.append('slug', finalSlug);
        formDataMultipart.append('description', formData.description);
        // Convert to string for FormData
        formDataMultipart.append('display_order', String(formData.displayOrder));
        if (formData.parentId) {
          formDataMultipart.append('parent_category_id', formData.parentId);
        }
        formDataMultipart.append('thumbnail', thumbnailFile);

        // Don't set Content-Type header - let axios handle it automatically with FormData
        await axios.post(
          url,
          formDataMultipart,
          getAuthConfig()
        );
      } else {
        // Use JSON for updates (no thumbnail) or creates (no thumbnail selected)
        const method = isUpdating ? axios.put : axios.post;
        await method(
          url,
          apiPayload,
          getAuthConfig()
        );
      }

      setSuccess(isUpdating ? 'Category updated successfully!' : 'Category created successfully!');
      resetForm();
      loadCategories();
      setTimeout(() => setSuccess(''), 3000);
    } catch (err) {
      setFormError(err.response?.data?.error || 'Failed to save category');
    } finally {
      setFormLoading(false);
    }
  };

  const resetForm = () => {
    setFormData({ name: '', slug: '', description: '', parentId: '', displayOrder: 1, level: 0 });
    setThumbnail('');
    setThumbnailFile(null);
    setFormError('');
    setShowForm(false);
    setShowDialog(false);
  };

  // Helper function to generate slug from name
  const generateSlug = (name) => {
    return name
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '');
  };

  const handleOpenCreateDialog = (parentId = null, parentLevel = -1) => {
    setEditingCategory(null);
    setThumbnail('');
    setThumbnailFile(null);
    setFormError('');
    const newLevel = parentLevel + 1;
    setFormData({
      name: '',
      slug: '',
      description: '',
      parentId: parentId || '',
      displayOrder: 1,
      level: newLevel,
    });
    setShowDialog(true);
  };

  const handleThumbnailChange = (e) => {
    const file = e.target.files?.[0];
    if (file) {
      if (!file.type.startsWith('image/')) {
        setFormError('Please select a valid image file');
        return;
      }
      if (file.size > 5 * 1024 * 1024) {
        setFormError('Image size must be less than 5MB');
        return;
      }
      setThumbnailFile(file);
      const reader = new FileReader();
      reader.onload = (event) => {
        setThumbnail(event.target?.result || '');
      };
      reader.readAsDataURL(file);
      setFormError('');
    }
  };

  const handleDeleteCategory = async (id) => {
    if (window.confirm('Are you sure you want to delete this category?')) {
      try {
        await axios.delete(
          `${API_BASE_URL}/admin/categories/${id}`,
          getAuthConfig()
        );
        setSuccess('Category deleted successfully!');
        loadCategories();
        setTimeout(() => setSuccess(''), 3000);
      } catch (err) {
        setError(err.response?.data?.error || 'Failed to delete category');
      }
    }
  };

  const toggleExpanded = (id) => {
    const newExpanded = new Set(expandedIds);
    if (newExpanded.has(id)) {
      newExpanded.delete(id);
    } else {
      newExpanded.add(id);
    }
    setExpandedIds(newExpanded);
  };

  const handleLogout = () => {
    onLogout();
    navigate('/login');
  };

  const goToDashboard = () => {
    navigate('/dashboard');
  };

  // Filter categories based on search term (recursive)
  const filterCategories = (cats, search) => {
    if (!search.trim()) return cats;
    
    return cats.filter(cat => {
      const nameMatch = cat.name.toLowerCase().includes(search.toLowerCase());
      const childrenMatch = cat.children && cat.children.length > 0 && filterCategories(cat.children, search).length > 0;
      return nameMatch || childrenMatch;
    }).map(cat => ({
      ...cat,
      children: cat.children ? filterCategories(cat.children, search) : cat.children
    }));
  };

  // Sort categories by name
  const sortCategories = (cats) => {
    const sorted = [...cats].sort((a, b) => a.name.localeCompare(b.name));
    return sorted.map(cat => ({
      ...cat,
      children: cat.children ? sortCategories(cat.children) : cat.children
    }));
  };

  const renderCategoryTree = (cats, level = 0) => {
    return cats.map((cat, index) => {
      const hasChildren = cat.children && cat.children.length > 0;
      const isExpanded = expandedIds.has(cat.id);
      
      return [
        <tr 
          key={cat.id} 
          className={`category-row level-${level}`}
          data-category-id={cat.id}
        >
          <td className="category-cell">
            <div className="category-cell-content" style={{ paddingLeft: `${level * 30}px` }}>
              {hasChildren && (
                <button
                  className={`expand-btn has-children ${isExpanded ? 'expanded' : ''}`}
                  onClick={() => toggleExpanded(cat.id)}
                  title={isExpanded ? 'Collapse' : 'Expand'}
                >
                  {isExpanded ? '▼' : '▶'}
                </button>
              )}
              <span className="category-name" onClick={() => handleEditCategory(cat)}>
                {cat.name}
              </span>
            </div>
          </td>
          <td className="description-cell">{cat.description || '—'}</td>
          <td className="actions-cell">
            <div className="actions-menu-container">
              <button
                className="actions-menu-btn"
                onClick={() => setOpenMenuId(openMenuId === cat.id ? null : cat.id)}
                title="More actions"
              >
                ⋮
              </button>
              {openMenuId === cat.id && (
                <div className="actions-dropdown">
                  <button
                    className="menu-item menu-add"
                    onClick={() => {
                      handleOpenCreateDialog(cat.id, level);
                      setOpenMenuId(null);
                    }}
                  >
                    ➕ Add Subcategory
                  </button>
                  <button
                    className="menu-item menu-edit"
                    onClick={() => {
                      handleEditCategory(cat);
                      setOpenMenuId(null);
                    }}
                  >
                    ✏️ Edit
                  </button>
                  <button
                    className="menu-item menu-delete"
                    onClick={() => {
                      handleDeleteCategory(cat.id);
                      setOpenMenuId(null);
                    }}
                  >
                    🗑️ Delete
                  </button>
                </div>
              )}
            </div>
          </td>
        </tr>,
        ...(isExpanded && hasChildren ? renderCategoryTree(cat.children, level + 1) : [])
      ];
    }).flat();
  };

  const handleEditCategory = (category) => {
    setEditingCategory(category);
    setFormError('');
    setFormData({
      name: category.name,
      slug: category.slug,
      description: category.description || '',
      parentId: category.parentId || '',
      displayOrder: category.displayOrder || 1,
      level: category.level || 0,
    });
    // Don't load thumbnail for edit - thumbnail updates not supported on PUT
    setThumbnail('');
    setThumbnailFile(null);
    setShowDialog(true);
  };

  return (
    <div className="category-management-container">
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

      <div className="category-management-content">
        <div className="header">
          <div className="header-title">
            <button className="back-button" onClick={goToDashboard}>
              ← Back to Dashboard
            </button>
            <h2>Manage Categories</h2>
            <button
              className="btn-primary"
              onClick={() => handleOpenCreateDialog()}
            >
              + New Category
            </button>
          </div>
          <div className="search-container">
            <input
              type="text"
              className="search-input"
              placeholder="🔍 Search categories..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
        </div>

        {error && <div className="error-message">{error}</div>}
        {success && <div className="success-message">{success}</div>}

        {/* Add/Edit Category Dialog */}
        {showDialog && (
          <div className="modal-overlay" onClick={() => resetForm()}>
            <div className="modal-dialog" onClick={(e) => e.stopPropagation()}>
              <div className="modal-header">
                <h3>{editingCategory ? 'Edit Category' : 'Add New Category'}</h3>
                <button
                  className="modal-close-btn"
                  onClick={() => resetForm()}
                  type="button"
                >
                  ×
                </button>
              </div>

              {formError && <div className="form-error-message">{formError}</div>}

              <form onSubmit={handleCreateCategory} className="category-form">
                {/* Name */}
                <div className="form-group">
                  <label>Category Name *</label>
                  <input
                    type="text"
                    value={formData.name}
                    onChange={(e) => {
                      const name = e.target.value;
                      setFormData({ 
                        ...formData, 
                        name: name,
                        slug: generateSlug(name)
                      });
                    }}
                    required
                    placeholder="e.g., Textiles & Wearables"
                  />
                </div>

                {/* Description */}
                <div className="form-group">
                  <label>Description</label>
                  <textarea
                    value={formData.description}
                    onChange={(e) =>
                      setFormData({ ...formData, description: e.target.value })
                    }
                    placeholder="Category description"
                    rows="3"
                  />
                </div>

                {/* Thumbnail Upload - Only for New Categories */}
                {!editingCategory && (
                  <div className="form-group">
                    <label>Category Thumbnail</label>
                    <div className="thumbnail-upload">
                      {thumbnail && (
                        <div className="thumbnail-preview">
                          <img src={thumbnail} alt="Thumbnail preview" />
                          <button
                            type="button"
                            className="remove-thumbnail-btn"
                            onClick={() => {
                              setThumbnail('');
                              setThumbnailFile(null);
                            }}
                          >
                            Remove
                          </button>
                        </div>
                      )}
                      {!thumbnail && (
                        <label className="file-input-label">
                          <input
                            type="file"
                            accept="image/*"
                            onChange={handleThumbnailChange}
                            className="file-input-hidden"
                          />
                          <span className="file-input-text">
                            📷 Choose an image
                          </span>
                        </label>
                      )}
                    </div>
                    <small>Upload a thumbnail image (PNG, JPG, GIF). Max 5MB</small>
                  </div>
                )}

                {/* Display Order */}
                <div className="form-group">
                  <label>Display Order</label>
                  <input
                    type="number"
                    value={formData.displayOrder}
                    onChange={(e) =>
                      setFormData({
                        ...formData,
                        displayOrder: parseInt(e.target.value),
                      })
                    }
                    min="1"
                  />
                </div>

                {/* Form Actions */}
                <div className="modal-actions">
                  <button
                    type="button"
                    className="btn-cancel"
                    onClick={() => resetForm()}
                    disabled={formLoading}
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="btn-submit"
                    disabled={formLoading}
                  >
                    {formLoading ? (editingCategory ? 'Updating...' : 'Creating...') : (editingCategory ? 'Update Category' : 'Create Category')}
                  </button>
                </div>
              </form>
            </div>
          </div>
        )}

        <div className="categories-view">
          {loading ? (
            <div className="loading-message">Loading categories...</div>
          ) : categories.length === 0 ? (
            <div className="empty-message">No categories found. Create one to get started!</div>
          ) : (
            <table className="categories-table">
              <thead>
                <tr>
                  <th className="category-col">Category Name</th>
                  <th className="description-col">Description</th>
                  <th className="actions-col">Actions</th>
                </tr>
              </thead>
              <tbody>
                {renderCategoryTree(sortCategories(filterCategories(categories, searchTerm)))}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </div>
  );
};

export default CategoryManagement;
