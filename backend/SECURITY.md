# Security Configuration Guide

This document outlines the security requirements and best practices for deploying the Personal Expense Tracker backend.

## 🔒 Security Features

### 1. Firebase Authentication Configuration

#### Proper File Structure
- **Service Account Key**: Must be a JSON **file**, not a directory
- **Location**: `backend/serviceAccountKey.json`
- **Git**: MUST be listed in `.gitignore` (never commit to version control)

#### Configuration Methods

**Method 1: File Path (Development)**
```env
GOOGLE_APPLICATION_CREDENTIALS=./serviceAccountKey.json
```

**Method 2: JSON String (Production/Serverless)**
```env
FIREBASE_SERVICE_ACCOUNT_JSON={"type":"service_account","project_id":"...","private_key":"..."}
```

**Method 3: Application Default Credentials (GCP)**
```env
FIREBASE_PROJECT_ID=your-project-id
```

#### Security Checklist
- [ ] Service account key is a file, not a directory
- [ ] `serviceAccountKey.json` is in `.gitignore`
- [ ] File permissions are restrictive (not world-readable)
- [ ] Service account has minimum required permissions

---

### 2. MongoDB Connection Security

#### URI Format Requirements
MongoDB connection URI **MUST** include:
1. **Database name** (explicit, not default)
2. **Connection options** for data durability

**Correct Format:**
```
mongodb+srv://username:password@cluster.mongodb.net/DATABASE_NAME?retryWrites=true&w=majority
```

**Incorrect Format (Missing database name):**
```
mongodb+srv://username:password@cluster.mongodb.net/
```

#### Security Checklist
- [ ] URI includes explicit database name
- [ ] `retryWrites=true` is set for transaction safety
- [ ] `w=majority` is set for write durability
- [ ] Credentials are not committed to git
- [ ] IP whitelist is configured in MongoDB Atlas
- [ ] Strong password is used (min 12 characters)

---

### 3. CORS Configuration

#### Security Policy
- **Development**: Localhost and 127.0.0.1 with any port allowed
- **Production**: **NO WILDCARDS** - explicit domain list only

#### Configuration Examples

**Development:**
```env
CORS_ORIGIN=http://localhost:3000,http://127.0.0.1:3000,http://localhost:8080
```

**Production:**
```env
CORS_ORIGIN=https://expense-tracker.com,https://www.expense-tracker.com,https://app.expense-tracker.com
```

**❌ NEVER in Production:**
```env
CORS_ORIGIN=*
```

#### How It Works
- **No origin header** (mobile apps): Always allowed
- **Whitelisted origins**: Explicitly allowed with CORS headers
- **Non-whitelisted origins**: Rejected with CORS error
- **Development mode**: Localhost/127.0.0.1 with any port allowed

#### Security Checklist
- [ ] No wildcard (*) in production
- [ ] All frontend domains explicitly listed
- [ ] HTTPS origins in production (not HTTP)
- [ ] Subdomains explicitly listed if needed

---

### 4. Rate Limiting

#### Two-Tier Strategy

**Global Rate Limit** (All endpoints):
- **Limit**: 300 requests per 15 minutes per IP
- **Purpose**: Prevent general API abuse and DDoS

**Authentication Rate Limit** (`/api/v1/auth/*`):
- **Limit**: 10 requests per 15 minutes per IP
- **Purpose**: Prevent brute force and credential stuffing attacks

#### Protected Endpoints
- `/api/v1/auth/signup`
- `/api/v1/auth/login`
- `/api/v1/auth/sync`
- `/api/v1/auth/me`

#### Security Checklist
- [ ] Authentication endpoints have strict rate limit (10 req/15min)
- [ ] Global rate limit protects all endpoints (300 req/15min)
- [ ] Rate limit messages are informative but not revealing
- [ ] Consider adding exponential backoff for repeated violations

---

## 🚀 Pre-Production Security Checklist

Before deploying to production, verify all security configurations:

### Environment Configuration
- [ ] `NODE_ENV=production`
- [ ] Strong `PORT` configured (not default 5000 if exposed)

### Firebase
- [ ] ✅ Firebase credentials properly configured (file or JSON string)
- [ ] ✅ `serviceAccountKey.json` NOT committed to git
- [ ] Service account has minimum required permissions
- [ ] Firebase project has production security rules

### MongoDB
- [ ] ✅ MongoDB URI includes database name
- [ ] ✅ Connection options include `retryWrites=true&w=majority`
- [ ] IP whitelist configured in MongoDB Atlas
- [ ] Database user has minimum required permissions
- [ ] Strong password used (12+ characters, mixed case, symbols)

### CORS
- [ ] ✅ No wildcard (*) in `CORS_ORIGIN`
- [ ] ✅ All frontend domains explicitly listed
- [ ] HTTPS origins used (not HTTP)
- [ ] Mobile app requests tested (no origin header)

### Rate Limiting
- [ ] ✅ Global rate limit active (300 req/15min)
- [ ] ✅ Auth rate limit active (10 req/15min)
- [ ] Rate limit thresholds appropriate for expected traffic

### General Security
- [ ] All secrets in environment variables (not hardcoded)
- [ ] `.env` file NOT committed to git
- [ ] `.gitignore` properly configured
- [ ] Helmet security headers enabled
- [ ] HTTPS enforced in production
- [ ] Logging configured (without exposing secrets)
- [ ] Error messages don't reveal internal details

---

## 🛡️ Security Best Practices

### Credential Management
1. **Never commit secrets to git**
2. Use environment variables for all sensitive data
3. Rotate credentials regularly
4. Use different credentials for dev/staging/prod
5. Implement secret management solution (AWS Secrets Manager, etc.)

### Monitoring
1. Monitor rate limit violations
2. Log authentication failures
3. Alert on suspicious patterns
4. Regular security audits
5. Keep dependencies updated

### Incident Response
1. Have a plan for credential rotation
2. Know how to revoke compromised tokens
3. Document emergency contacts
4. Regular backup and recovery testing

---

## 📞 Security Issues

If you discover a security vulnerability:
1. **DO NOT** open a public GitHub issue
2. Email security contact privately
3. Include detailed reproduction steps
4. Allow reasonable time for patching before disclosure

---

## 🔄 Last Updated
December 2026

**Version**: 1.0.0
