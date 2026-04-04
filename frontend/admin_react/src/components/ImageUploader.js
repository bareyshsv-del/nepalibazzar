import React, { useState } from 'react';
import axios from 'axios';
import { API_BASE_URL, getAuthConfig } from '../config/api';
import imageUploadService from '../services/imageUploadService';
import '../styles/ImageUploader.css';

const ImageUploader = ({ productId, images, onImagesChange, onThumbnailChange, currentThumbnail }) => {
  const [uploading, setUploading] = useState(false);
  const [uploadError, setUploadError] = useState('');
  const [dragOver, setDragOver] = useState(false);
  const [draggedIndex, setDraggedIndex] = useState(null);
  const [uploadProgress, setUploadProgress] = useState(0);

  // Convert relative image URLs to absolute backend URLs
  const getAbsoluteImageUrl = (url) => {
    if (!url) return '';
    // If already absolute URL, return as-is
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    // If relative path, prepend backend server URL
    if (url.startsWith('/')) {
      // Extract backend URL from API_BASE_URL (remove /api/v1)
      const backendUrl = API_BASE_URL.replace('/api/v1', '');
      return `${backendUrl}${url}`;
    }
    return url;
  };

  // Ensure images have proper structure with IDs and URL fields
  const normalizeImages = (imgs) => {
    console.log('🔍 Normalizing images input:', JSON.stringify(imgs, null, 2));
    
    if (!imgs || !Array.isArray(imgs)) {
      console.warn('⚠️  Images is not an array:', typeof imgs);
      return [];
    }

    const normalized = imgs.map((img, idx) => {
      if (!img) {
        console.warn(`  Image ${idx}: is null/undefined`);
        return null;
      }
      
      // Handle both API response format (capitalized from Go) and our format (lowercase)
      // Try all possible field name variations
      const imageUrl = 
        img.url || 
        img.URL || 
        img.image_url || 
        img.ImageURL ||
        img.media_url || 
        img.MediaURL || 
        '';
      
      // Convert relative path to absolute backend URL
      const absoluteUrl = getAbsoluteImageUrl(imageUrl);
      
      console.log(`  Image ${idx}:`, {
        raw: img,
        relativeUrl: imageUrl,
        absoluteUrl: absoluteUrl,
        found_in: img.url ? 'url' : (img.URL ? 'URL' : (img.image_url ? 'image_url' : 'NOT_FOUND'))
      });

      if (!absoluteUrl) {
        console.warn(`  ⚠️  Image ${idx} has NO URL found in:`, Object.keys(img));
        return null;
      }

      return {
        id: img.id || img.ID || `img-${idx}-${Date.now()}`,
        url: absoluteUrl,
        image_url: absoluteUrl,
        name: img.name || img.Name || `Image ${idx + 1}`,
        order: img.order !== undefined ? img.order : (img.Order !== undefined ? img.Order : idx),
        caption: img.caption || img.Caption || null,
      };
    }).filter(img => img && img.url);
    
    console.log('✅ Normalized images:', {
      count: normalized.length,
      images: normalized.map(n => ({ id: n.id, url: n.url.substring(0, 50) + '...' }))
    });
    
    return normalized;
  };

  const handleImageUpload = async (e) => {
    const files = e.target.files;
    if (!files.length) return;
    await processFiles(Array.from(files));
  };

  const processFiles = async (files) => {
    setUploading(true);
    setUploadError('');

    try {
      if (!productId) {
        setUploadError('Product ID is required. Please save the product first.');
        setUploading(false);
        return;
      }

      const newImages = [];

      // Upload files and get URLs from backend
      for (let i = 0; i < files.length; i++) {
        const file = files[i];

        // Validate file
        if (!file.type.startsWith('image/')) {
          setUploadError(`${file.name} is not a valid image`);
          continue;
        }

        // Validate file size (5MB max)
        if (file.size > 5 * 1024 * 1024) {
          setUploadError(`${file.name} exceeds 5MB limit`);
          continue;
        }

        try {
          // Upload file to backend (GCS or local storage)
          console.log(`📤 Uploading ${file.name}...`);
          const imageUrl = await imageUploadService.uploadImage(productId, file);

          const newImage = {
            id: `img-${Date.now()}-${Math.random()}`,
            url: imageUrl, // Use the URL from backend instead of base64
            image_url: imageUrl, // Support both field names
            name: file.name,
            order: images.length + newImages.length,
          };
          newImages.push(newImage);
          console.log(`✅ Uploaded: ${file.name} → ${imageUrl}`);

          // Update progress
          setUploadProgress(Math.round(((i + 1) / files.length) * 100));
        } catch (uploadErr) {
          console.error(`❌ Failed to upload ${file.name}:`, uploadErr);
          setUploadError(`Failed to upload ${file.name}: ${uploadErr.message}`);
        }
      }

      // Add all successfully uploaded images to the gallery
      if (newImages.length > 0) {
        onImagesChange([...images, ...newImages]);
      }

      setUploadProgress(0);
    } catch (err) {
      setUploadError(err.message || 'Failed to process images');
    } finally {
      setUploading(false);
    }
  };

  const handleDragOver = (e) => {
    e.preventDefault();
    e.stopPropagation();
    setDragOver(true);
  };

  const handleDragLeave = (e) => {
    e.preventDefault();
    e.stopPropagation();
    setDragOver(false);
  };

  const handleDrop = (e) => {
    e.preventDefault();
    e.stopPropagation();
    setDragOver(false);

    const files = e.dataTransfer.files;
    if (files.length) {
      processFiles(Array.from(files));
    }
  };

  const handleRemoveImage = (imageId, imageUrl) => {
    const updated = images.filter(img => img.id !== imageId);
    // Recalculate order
    updated.forEach((img, idx) => {
      img.order = idx;
    });
    onImagesChange(updated);
    
    if (currentThumbnail === imageUrl) {
      onThumbnailChange(null);
    }
  };

  const handleSetThumbnail = (imageUrl) => {
    onThumbnailChange(imageUrl);
  };

  const handleDragStart = (e, index) => {
    setDraggedIndex(index);
    e.dataTransfer.effectAllowed = 'move';
  };

  const handleDragEnd = () => {
    setDraggedIndex(null);
  };

  const handleDragOverImage = (e) => {
    e.preventDefault();
    e.stopPropagation();
  };

  const handleDropOnImage = (e, dropIndex) => {
    e.preventDefault();
    e.stopPropagation();
    
    if (draggedIndex === null || draggedIndex === dropIndex) return;

    const newImages = [...images];
    const draggedImage = newImages[draggedIndex];
    
    // Remove from old position
    newImages.splice(draggedIndex, 1);
    // Insert at new position
    newImages.splice(dropIndex, 0, draggedImage);
    
    // Update order
    newImages.forEach((img, idx) => {
      img.order = idx;
    });
    
    onImagesChange(newImages);
    setDraggedIndex(null);
  };

  return (
    <div className="image-uploader">
      <h3>📸 Product Gallery</h3>
      
      {/* Drag and Drop Zone */}
      <div
        className={`dropzone ${dragOver ? 'drag-over' : ''} ${uploading ? 'uploading' : ''}`}
        onDragOver={handleDragOver}
        onDragLeave={handleDragLeave}
        onDrop={handleDrop}
      >
        <input
          type="file"
          id="image-input"
          multiple
          accept="image/*"
          onChange={handleImageUpload}
          disabled={uploading}
          style={{ display: 'none' }}
        />
        <label htmlFor="image-input" className="dropzone-label">
          <span className="dropzone-icon">📁</span>
          <span className="dropzone-text">
            {dragOver ? 'Drop images here' : 'Drag images here or click to select'}
          </span>
          <span className="dropzone-hint">Supports multiple images at once</span>
        </label>
      </div>

      {uploadError && (
        <div className="upload-error">⚠️ {uploadError}</div>
      )}

      {uploading && (
        <div className="upload-progress">
          <span>⏳ Uploading images...</span>
          {uploadProgress > 0 && <span className="progress-percent">{uploadProgress}%</span>}
        </div>
      )}

      {/* Images Gallery */}
      <div className="images-container">
        {images && images.length > 0 && (
          <>
            <div className="gallery-info">
              {images.length} image{images.length !== 1 ? 's' : ''}
              {currentThumbnail && ' • Thumbnail: ⭐'}
            </div>
            
            <div className="images-gallery">
              {normalizeImages(images).map((image, index) => {
                const imageUrl = image.url || image.image_url;
                console.log(`🖼️  Rendering image ${index + 1}:`, { id: image.id, url: imageUrl, name: image.name });
                return (
                  <div
                    key={image.id || index}
                    className={`gallery-item ${draggedIndex === index ? 'dragging' : ''}`}
                    draggable
                    onDragStart={(e) => handleDragStart(e, index)}
                    onDragEnd={handleDragEnd}
                    onDragOver={handleDragOverImage}
                    onDrop={(e) => handleDropOnImage(e, index)}
                  >
                    <div className="item-image-wrapper">
                      <img
                        src={imageUrl}
                        alt={image.name || `Image ${index + 1}`}
                        className="item-image"
                        onError={(e) => {
                          console.error(`❌ Image failed to load: ${imageUrl}`, e);
                          e.target.style.display = 'none';
                        }}
                        onLoad={() => {
                          console.log(`✅ Image loaded: ${imageUrl}`);
                        }}
                      />
                      <div className="item-order">{index + 1}</div>
                      
                      {currentThumbnail === imageUrl && (
                        <div className="thumbnail-indicator">⭐ Thumbnail</div>
                      )}
                    </div>

                    {/* Image Actions */}
                    <div className="item-actions">
                      <button
                        type="button"
                        className={`action-btn btn-thumbnail ${
                          currentThumbnail === imageUrl ? 'active' : ''
                        }`}
                        onClick={() => handleSetThumbnail(imageUrl)}
                        title="Set as thumbnail"
                      >
                        ⭐
                      </button>
                      <button
                        type="button"
                        className="action-btn btn-delete"
                        onClick={() => handleRemoveImage(image.id, imageUrl)}
                        title="Delete image"
                      >
                        🗑️
                      </button>
                    </div>
                  </div>
                );
              })}
            </div>
          </>
        )}

        {(!images || images.length === 0) && !uploading && (
          <div className="empty-gallery">
            <p>📷 No images yet</p>
            <p>Drag and drop images above to get started</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default ImageUploader;
