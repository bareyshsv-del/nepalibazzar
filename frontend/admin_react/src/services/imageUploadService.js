import axios from 'axios';
import { API_BASE_URL, getAuthConfig } from '../config/api';

/**
 * Service for uploading images to Google Cloud Storage via backend
 */
const imageUploadService = {
  /**
   * Upload image to GCS (preferred) or local storage fallback
   * @param {string} productId - Product ID for organizing storage
   * @param {File} file - Image file to upload
   * @returns {Promise<string>} - URL to the uploaded image
   */
  uploadImage: async (productId, file) => {
    try {
      if (!productId) {
        throw new Error('Product ID is required for image upload');
      }

      // Create FormData for multipart upload
      const formData = new FormData();
      formData.append('image', file);

      // Try GCS upload first (preferred)
      try {
        const response = await axios.post(
          `${API_BASE_URL}/admin/products/${productId}/upload-image-gcs`,
          formData,
          {
            ...getAuthConfig(),
            headers: {
              ...getAuthConfig().headers,
              'Content-Type': 'multipart/form-data',
            },
          }
        );

        console.log('✅ Image uploaded to GCS:', response.data.data.image_url);
        return response.data.data.image_url;
      } catch (gcsError) {
        console.warn('⚠️  GCS upload failed, falling back to local storage:', gcsError.message);
        
        // Fallback to local storage
        const localResponse = await axios.post(
          `${API_BASE_URL}/admin/products/${productId}/upload`,
          formData,
          {
            ...getAuthConfig(),
            headers: {
              ...getAuthConfig().headers,
              'Content-Type': 'multipart/form-data',
            },
          }
        );

        console.log('✅ Image uploaded to local storage:', localResponse.data.data.image_url);
        return localResponse.data.data.image_url;
      }
    } catch (error) {
      console.error('❌ Image upload failed:', error);
      throw error;
    }
  },

  /**
   * Upload multiple images in parallel
   * @param {string} productId - Product ID
   * @param {File[]} files - Array of image files
   * @returns {Promise<string[]>} - Array of image URLs
   */
  uploadMultipleImages: async (productId, files) => {
    const uploadPromises = files.map((file) =>
      imageUploadService.uploadImage(productId, file)
    );
    return Promise.all(uploadPromises);
  },
};

export default imageUploadService;
