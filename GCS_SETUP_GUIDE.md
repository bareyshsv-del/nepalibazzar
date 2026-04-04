# Google Cloud Storage (GCS) Image Upload Setup Guide

## Overview
Images now support upload to **Google Cloud Storage** with fallback to local storage. This provides:
- 📈 **Scalability**: Handle unlimited images
- 💰 **Cost-efficient**: Pay only for what you use  
- 🚀 **CDN Integration**: Automatic Global CDN with Cloud CDN
- ⚡ **Fast**: Multiple regions, edge caching
- 🔒 **Secure**: Service account authentication

## Architecture

### Upload Flow
```
Frontend (React)
    ↓
ImageUploader.js (shows drag-drop, progress)
    ↓
imageUploadService.js (multipart form upload)
    ↓
Backend /admin/products/:id/upload-image-gcs
    ↓
Google Cloud Storage (GCS Bucket)
    ↓
Public URL returned to frontend
    ↓
Stored in product.media array
```

### Fallback Logic
If GCS upload fails → Automatically falls back to local storage at `/uploads/products/`

## Setup Steps

### 1. Create Google Cloud Project
```bash
# Set your GCP project ID
export GCP_PROJECT_ID="your-project-id"

# Create GCS bucket for images
gsutil mb -l us-central1 gs://your-project-images
```

### 2. Create Service Account
```bash
# Create service account
gcloud iam service-accounts create nepalibazzar-image-uploader \
  --display-name="Nepal Bazzar Image Uploader"

# Get the service account email
SERVICE_ACCOUNT_EMAIL=$(gcloud iam service-accounts list \
  --filter="displayName:Nepal Bazzar Image Uploader" \
  --format="value(email)")
echo "Service Account: $SERVICE_ACCOUNT_EMAIL"
```

### 3. Grant GCS Permissions
```bash
# Grant Storage Admin permission to service account
gsutil iam ch serviceAccount:$SERVICE_ACCOUNT_EMAIL:objectAdmin \
  gs://your-project-images

gsutil iam ch serviceAccount:$SERVICE_ACCOUNT_EMAIL:legacyBucketOwner \
  gs://your-project-images

# Make objects publicly readable (optional - for public images)
gsutil uniformbucketlevelaccess set on gs://your-project-images
gsutil iam ch allUsers:objectViewer gs://your-project-images
```

### 4. Configure Authentication
Two options:

#### Option A: Using Service Account Key File (Development)
```bash
# Create service account key
gcloud iam service-accounts keys create ~/nepalibazzar-gcs-key.json \
  --iam-account=$SERVICE_ACCOUNT_EMAIL

# Set environment variable
export GOOGLE_APPLICATION_CREDENTIALS=$HOME/nepalibazzar-gcs-key.json
```

#### Option B: Using Default Credentials (CloudRun/GKE - Production)
```bash
# Service account automatically authenticated when running on Google Cloud
# No need to set GOOGLE_APPLICATION_CREDENTIALS
```

### 5. Configure Application

Set environment variables before starting backend:

**Development (local)**
```bash
export GCP_PROJECT_ID="your-project-id"
export GCS_BUCKET_NAME="your-project-images"
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/nepalibazzar-gcs-key.json"

# Start backend
cd backend && ./bin/server
```

**Production (CloudRun/GKE)**
```bash
# Set via Cloud environment or deployment
gcloud run deploy nepalibazzar-api \
  --set-env-vars GCP_PROJECT_ID=your-project-id \
  --set-env-vars GCS_BUCKET_NAME=your-project-images
```

### 6. Test Image Upload

1. Log in to admin panel: http://localhost:3000
2. Edit or create a product
3. Drag and drop images in the gallery
4. Check browser console for logs:
   - ✅ Success: "Image uploaded to GCS: https://storage.googleapis.com/..."
   - ⚠️  Fallback: "GCS upload failed, falling back to local storage"

## Bucket Configuration

### Option 1: Public Images (Recommended)
Make bucket public so anyone can access images:
```bash
# Make all objects publicly readable
gsutil uniformbucketlevelaccess set on gs://your-project-images

# Add allUsers as objectViewer
gsutil iam ch allUsers:objectViewer gs://your-project-images

# URLs: https://storage.googleapis.com/your-project-images/images/products/...
```

### Option 2: Private Images with Signed URLs (More Secure)
```bash
# Keep bucket private
gsutil uniformbucketlevelaccess set on gs://your-project-images

# Backend generates signed URLs (7-day default)
# Update imageUploadService.js to use signed URLs if needed
```

## Backend Environment Variables

```bash
# Required for GCS
GCP_PROJECT_ID=your-project-id
GCS_BUCKET_NAME=your-project-images

# Optional
GOOGLE_APPLICATION_CREDENTIALS=/path/to/key.json  # Only needed if not using default credentials

# Existing variables
DB_USER=nepalibazzar_user
DB_PASSWORD=...
PORT=8080
```

## File Structure in GCS

Images are organized as:
```
gs://your-project-images/
├── images/
│   └── products/
│       ├── {productId1}/
│       │   ├── 1708789234567.jpg
│       │   └── 1708789235891.png
│       └── {productId2}/
│           └── 1708789236123.jpg
```

## API Endpoints

### Upload Image to GCS
```bash
POST /api/v1/admin/products/{productId}/upload-image-gcs
Content-Type: multipart/form-data

# Form data:
# - image: <binary image file>

# Response:
{
  "message": "Image uploaded successfully to GCS",
  "data": {
    "image_url": "https://storage.googleapis.com/your-bucket/images/products/...",
    "object": "images/products/{productId}/1708789234567.jpg"
  }
}
```

### Fallback to Local Storage
```bash
POST /api/v1/admin/products/{productId}/upload
Content-Type: multipart/form-data

# Response:
{
  "message": "Image uploaded successfully",
  "data": {
    "image_url": "/uploads/products/{productId}_1708789234567_image.jpg"
  }
}
```

## Cost Estimation (Monthly)

**Assuming 100 products × 5 images each = 500 images**

| Service | Pricing | Monthly Cost |
|---------|---------|--------------|
| Storage | $0.020/GB | ~$1-2 |
| Operations | $0.005/10k ops | ~$0.25-0.50 |
| Data Transfer (egress) | $0.12/GB | Varies |
| **Total** | | **~$5-10/month** |

*Costs vary by region and usage. See: https://cloud.google.com/storage/pricing*

## Monitoring

### View Upload Logs
```bash
# Backend logs show upload status
# Check Docker Compose logs:
docker-compose logs api | grep -i "gcs\|upload\|image"

# Or view Cloud Logging:
gcloud logging read "resource.type=cloud_run_revision 
  AND resource.labels.service_name=nepalibazzar-api
  AND (textPayload=~'GCS.*upload|Image uploaded')" \
  --limit 50 \
  --format=json
```

### Monitor GCS Bucket
```bash
# List all uploaded images
gsutil ls -r gs://your-project-images/images/products/

# Check bucket size
gsutil du -sh gs://your-project-images/

# View billing/usage
gcloud compute project-info describe --project=$GCP_PROJECT_ID | grep "QUOTA"
```

## Troubleshooting

### ❌ "GCS not configured"
- Check `GCS_BUCKET_NAME` and `GCP_PROJECT_ID` environment variables
- Verify service account has required permissions

### ❌ "Failed to create GCS client"
- Verify `GOOGLE_APPLICATION_CREDENTIALS` points to valid key file
- Check service account has `roles/storage.admin` permission
- For CloudRun: ensure workload identity is configured

### ❌ "403 Permission Denied"
- Service account lacks permissions on bucket
- Run: `gsutil iam ch serviceAccount:$EMAIL:objectAdmin gs://bucket`

### ⚠️  Upload times out
- Check network connectivity to Google Cloud
- Increase timeout in imageUploadService.js (default: 30s)
- For large images: Consider client-side compression

## Configuration Checklist

- [ ] Create GCS bucket
- [ ] Create and configure service account
- [ ] Grant permissions to service account
- [ ] Set up authentication (key file or default credentials)
- [ ] Set `GCP_PROJECT_ID` environment variable
- [ ] Set `GCS_BUCKET_NAME` environment variable
- [ ] Test upload in admin panel
- [ ] Monitor logs and bucket usage
- [ ] (Optional) Enable Cloud CDN for faster image delivery

## Next Steps (Optional Enhancements)

### 1. Optimize Images
```javascript
// Compress images on client before upload
const compressImage = async (file) => {
  // Use pino-image-compress or similar library
  return compressedBlob;
};
```

### 2. Generate Thumbnails
```go
// Backend generates thumbnails automatically
func generateThumbnail(gcsClient, objectName) {
  // Use Golang image library to resize
}
```

### 3. Enable Cloud CDN
```bash
gcloud compute backend-buckets create images-backend \
  --gcs-bucket-name=your-project-images

# Cache images for 32 days
gcloud compute backend-buckets update images-backend \
  --global --cache-mode=CACHE_ALL_STATIC
```

### 4. Set Up Image Serving Domain
```bash
# Use a CDN with custom domain
# Example: images.nepalibazzar.com → GCS bucket
```

---

**Questions or issues?** Check backend logs:
```bash
# Local development
tail -f backend_output.log | grep -i image

# Production (Google Cloud)
gcloud logging read "textPayload=~'upload|image'" --limit=100
```
