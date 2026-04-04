package storage

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"log"
	"strings"
	"time"

	"cloud.google.com/go/storage"
	"google.golang.org/api/option"
)

type GCSClient struct {
	client     *storage.Client
	bucketName string
	projectID  string
}

// NewGCSClient creates a new GCS client
// If keyPath is empty, tries to use default credentials (service account via GOOGLE_APPLICATION_CREDENTIALS env var)
func NewGCSClient(ctx context.Context, projectID, bucketName, keyPath string) (*GCSClient, error) {
	var client *storage.Client
	var err error

	if keyPath != "" {
		client, err = storage.NewClient(ctx, option.WithCredentialsFile(keyPath))
	} else {
		client, err = storage.NewClient(ctx)
	}
	if err != nil {
		return nil, fmt.Errorf("failed to create GCS client: %w", err)
	}

	return &GCSClient{
		client:     client,
		bucketName: bucketName,
		projectID:  projectID,
	}, nil
}

// UploadImage uploads an image file to GCS
// Returns the public URL to the uploaded file
func (g *GCSClient) UploadImage(ctx context.Context, imageName string, imageData []byte, contentType string) (string, error) {
	// Ensure content type is set
	if contentType == "" {
		contentType = "image/jpeg"
	}

	// Create object handle
	wc := g.client.Bucket(g.bucketName).Object(imageName).NewWriter(ctx)
	wc.ContentType = contentType

	// Upload the file
	if _, err := io.Copy(wc, bytes.NewReader(imageData)); err != nil {
		return "", fmt.Errorf("failed to upload image: %w", err)
	}

	if err := wc.Close(); err != nil {
		return "", fmt.Errorf("failed to close writer: %w", err)
	}

	// Make object public (set ACL)
	if err := g.client.Bucket(g.bucketName).Object(imageName).ACL().Set(ctx, storage.AllUsers, storage.RoleReader); err != nil {
		log.Printf("⚠️  Warning: Failed to set public ACL: %v", err)
		// Don't fail the upload if ACL fails, just log it
	}

	// Return public URL
	publicURL := fmt.Sprintf(
		"https://storage.googleapis.com/%s/%s",
		g.bucketName,
		imageName,
	)
	return publicURL, nil
}

// GenerateSignedURL generates a signed URL for accessing a private GCS object
func (g *GCSClient) GenerateSignedURL(ctx context.Context, objectName string, duration time.Duration) (string, error) {
	opts := &storage.SignedURLOptions{
		Scheme:  storage.SigningSchemeV4,
		Method:  "GET",
		Expires: time.Now().Add(duration),
	}

	url, err := g.client.Bucket(g.bucketName).SignedURL(objectName, opts)
	if err != nil {
		return "", fmt.Errorf("failed to generate signed URL: %w", err)
	}
	return url, nil
}

// DeleteImage deletes an image from GCS
func (g *GCSClient) DeleteImage(ctx context.Context, imageName string) error {
	if err := g.client.Bucket(g.bucketName).Object(imageName).Delete(ctx); err != nil {
		return fmt.Errorf("failed to delete image: %w", err)
	}
	return nil
}

// ListImages lists all images in the bucket (for debugging)
func (g *GCSClient) ListImages(ctx context.Context, prefix string) ([]string, error) {
	var images []string
	it := g.client.Bucket(g.bucketName).Objects(ctx, &storage.Query{Prefix: prefix})

	for {
		attrs, err := it.Next()
		if err == storage.ErrObjectNotExist {
			break
		}
		if err != nil {
			return nil, fmt.Errorf("failed to list objects: %w", err)
		}
		images = append(images, attrs.Name)
	}
	return images, nil
}

// Close closes the GCS client connection
func (g *GCSClient) Close() error {
	return g.client.Close()
}

// GenerateFileName creates a unique filename for an uploaded image
// Format: products/{productID}/{timestamp}-{randomID}.{extension}
func GenerateFileName(productID, originalFilename string) string {
	timestamp := time.Now().UnixNano()
	// Extract extension from original filename
	parts := strings.Split(originalFilename, ".")
	ext := "jpg"
	if len(parts) > 1 {
		ext = parts[len(parts)-1]
	}
	// Sanitize extension
	ext = strings.ToLower(ext)

	return fmt.Sprintf("images/products/%s/%d.%s", productID, timestamp, ext)
}
