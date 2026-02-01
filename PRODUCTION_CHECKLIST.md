# Production Readiness Checklist

## Phase 1: Local Development ✓
- [x] Admin app UI complete with all features
- [x] Form validation working
- [x] Data persistence working (in-memory)
- [x] Navigation fixed (back button, save, delete)
- [ ] Backend API endpoints defined
- [ ] Backend models implemented
- [ ] Database migrations created

## Phase 2: Database Setup
- [ ] Create PostgreSQL database locally for testing
- [ ] Run migrations locally
- [ ] Verify schema created correctly
- [ ] Create test data
- [ ] Create Cloud SQL instance (GCP)
- [ ] Set up Cloud SQL backups
- [ ] Test database connection from Cloud Run

## Phase 3: Backend API Integration
- [ ] Implement API endpoints for admin operations
  - [ ] Craftsman CRUD endpoints
  - [ ] Company CRUD endpoints
  - [ ] Category CRUD endpoints
  - [ ] Product CRUD endpoints
  - [ ] Admin authentication
- [ ] Add JWT authentication middleware
- [ ] Implement error handling and logging
- [ ] Add request validation
- [ ] Test all endpoints locally
- [ ] Deploy to Cloud Run

## Phase 4: Admin App Integration
- [ ] Update API base URL configuration
  - [ ] localhost:8080 for local dev
  - [ ] Cloud Run URL for production
- [ ] Implement API service/client
  - [ ] HTTP client wrapper
  - [ ] Error handling
  - [ ] JWT token management
  - [ ] Request/response logging
- [ ] Replace mock data with API calls
  - [ ] Craftsman endpoints
  - [ ] Company endpoints
  - [ ] Category endpoints
  - [ ] Product endpoints
- [ ] Implement authentication
  - [ ] Login page (or use Firebase)
  - [ ] Token storage
  - [ ] Logout functionality
  - [ ] Session management
- [ ] Add loading states and error dialogs
- [ ] Test all CRUD operations with real API

## Phase 5: Firebase Setup (if using)
- [ ] Set up Firebase project
- [ ] Enable Firestore (optional, for real-time)
- [ ] Configure Firebase Storage for media uploads
- [ ] Set up Firebase Authentication (optional)
- [ ] Configure Firebase security rules
- [ ] Update app configuration with Firebase keys

## Phase 6: File Uploads
- [ ] Implement product photo upload to Cloud Storage
- [ ] Implement progress tracking for uploads
- [ ] Implement image preview before upload
- [ ] Test file uploads with various sizes
- [ ] Configure CORS headers for file access

## Phase 7: Security & Configuration
- [ ] Create environment configuration files
  - [ ] .env.development
  - [ ] .env.production
  - [ ] Example .env
- [ ] Implement secrets management
  - [ ] Store JWT secret in Secret Manager
  - [ ] Store database URL in Secret Manager
  - [ ] Store API keys in Secret Manager
- [ ] Configure CORS headers properly
- [ ] Implement rate limiting
- [ ] Set up HTTPS/SSL certificates
- [ ] Configure security headers

## Phase 8: GCP Setup
- [ ] Create GCP project
- [ ] Enable required APIs
- [ ] Set up service accounts
- [ ] Create Cloud SQL instance
- [ ] Create Cloud Storage buckets
- [ ] Create Secrets in Secret Manager
- [ ] Configure IAM roles and permissions

## Phase 9: Containerization & Deployment
- [ ] Create Dockerfile for backend
- [ ] Create cloudbuild.yaml for CI/CD
- [ ] Test Docker build locally
- [ ] Deploy backend to Cloud Run
- [ ] Build Flutter web
- [ ] Deploy frontend to Cloud Storage
- [ ] Enable Cloud CDN

## Phase 10: Domain & DNS
- [ ] Reserve domain (nepalibazzar-yorleek.com)
- [ ] Set up DNS records
  - [ ] api.nepalibazzar-yorleek.com → Cloud Run
  - [ ] admin.nepalibazzar-yorleek.com → Cloud Storage/CDN
- [ ] Configure SSL certificates
  - [ ] API SSL cert
  - [ ] Admin SSL cert
- [ ] Test HTTPS access

## Phase 11: Monitoring & Logging
- [ ] Set up Cloud Logging
- [ ] Create log sinks for errors
- [ ] Set up Cloud Monitoring
- [ ] Create uptime checks for API
- [ ] Create alerts for errors and latency
- [ ] Configure Cloud Trace for performance monitoring

## Phase 12: Backup & Disaster Recovery
- [ ] Configure Cloud SQL backups
  - [ ] Daily backups
  - [ ] 7-day retention
  - [ ] Point-in-time recovery
- [ ] Test backup restoration
- [ ] Document recovery procedures
- [ ] Create disaster recovery runbook

## Phase 13: Testing
- [ ] Unit tests for backend
- [ ] Integration tests for API
- [ ] E2E tests for admin workflows
  - [ ] Create craftsman → Create company → Create product
  - [ ] Edit existing entities
  - [ ] Delete entities
  - [ ] Filter and search
  - [ ] File uploads
- [ ] Load testing
- [ ] Security testing
  - [ ] SQL injection attempts
  - [ ] XSS attempts
  - [ ] CSRF protection
  - [ ] Authentication bypass attempts

## Phase 14: Documentation
- [ ] API documentation (Swagger/OpenAPI)
- [ ] Deployment guide (DONE - PRODUCTION_SETUP.md)
- [ ] Configuration guide
- [ ] Admin user guide
- [ ] Troubleshooting guide
- [ ] Architecture documentation

## Phase 15: Pre-Launch Verification
- [ ] Run through all admin workflows end-to-end
- [ ] Verify all data persists correctly
- [ ] Check error handling for edge cases
- [ ] Verify logging captures important events
- [ ] Check performance under load
- [ ] Verify backups working
- [ ] Test failover procedures
- [ ] Review security checklist

## Phase 16: Launch Preparation
- [ ] Set up monitoring dashboards
- [ ] Create on-call schedule
- [ ] Prepare incident response playbooks
- [ ] Brief team on deployment process
- [ ] Plan rollback procedures
- [ ] Set up status page (optional)

## Phase 17: Post-Launch
- [ ] Monitor error rates (target: < 0.5%)
- [ ] Monitor latency (target: P99 < 500ms)
- [ ] Monitor Cloud SQL performance
- [ ] Monitor Cloud Storage usage
- [ ] Collect user feedback
- [ ] Plan improvements based on metrics

---

## Success Criteria

✓ **Production Ready** when:
1. All database migrations applied
2. All API endpoints implemented and tested
3. Admin app integrated with real API
4. All CRUD operations working end-to-end
5. Error handling and validation in place
6. Monitoring and logging configured
7. Backups tested and verified
8. Documentation complete
9. Security review completed
10. Load testing passed

---

## Quick Command Reference

```bash
# Set up environment
export PROJECT_ID="nepalibazzar-yorleek-prod"
export REGION="asia-south1"
gcloud config set project $PROJECT_ID

# Create database
gcloud sql instances create nepalibazzar-yorleek-db \
  --database-version=POSTGRES_15 \
  --tier=db-f1-micro \
  --region=$REGION

# Run migrations
cloud_sql_proxy -instances=$PROJECT_ID:$REGION:nepalibazzar-yorleek-db=tcp:5432 &
psql -h localhost -U nbapp -d nepalibazzar-yorleek < backend/migrations/001_initial_schema.sql

# Deploy backend
./deploy.sh

# View logs
gcloud run services logs read nepalibazzar-yorleek-api --region=$REGION

# Verify API
curl https://api.nepalibazzar-yorleek.com/v1/health
```

---

**Last Updated**: January 2026
**Status**: Ready for implementation
