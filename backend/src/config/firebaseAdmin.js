const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

let initialized = false;

function initFirebaseAdmin() {
  if (initialized || admin.apps.length > 0) {
    return admin;
  }

  try {
    // Method 1: Use FIREBASE_SERVICE_ACCOUNT_JSON environment variable (JSON string)
    if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
      const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        projectId: process.env.FIREBASE_PROJECT_ID || serviceAccount.project_id,
      });
      console.log('✅ Firebase Admin initialized via FIREBASE_SERVICE_ACCOUNT_JSON');
    } 
    // Method 2: Use GOOGLE_APPLICATION_CREDENTIALS file path
    else if (process.env.GOOGLE_APPLICATION_CREDENTIALS && 
             fs.existsSync(path.resolve(process.env.GOOGLE_APPLICATION_CREDENTIALS))) {
      
      const credPath = path.resolve(process.env.GOOGLE_APPLICATION_CREDENTIALS);
      
      // Security Fix: Validate it's a file, not a directory
      if (!fs.statSync(credPath).isFile()) {
        throw new Error(
          `GOOGLE_APPLICATION_CREDENTIALS points to a directory, not a file: ${credPath}. ` +
          `Please ensure serviceAccountKey.json is a JSON file, not a folder.`
        );
      }
      
      const serviceAccount = JSON.parse(fs.readFileSync(credPath, 'utf8'));
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        projectId: process.env.FIREBASE_PROJECT_ID || serviceAccount.project_id,
      });
      console.log(`✅ Firebase Admin initialized using credentials file at ${credPath}`);
    } 
    // Method 3: Application Default Credentials (for GCP environments)
    else if (process.env.FIREBASE_PROJECT_ID) {
      admin.initializeApp({
        credential: admin.credential.applicationDefault(),
        projectId: process.env.FIREBASE_PROJECT_ID,
      });
      console.log(`✅ Firebase Admin initialized using ADC for project: ${process.env.FIREBASE_PROJECT_ID}`);
    } 
    // Automated tests use mock tokens and never call Firebase, so no credentials are needed
    else if (process.env.NODE_ENV === 'test') {
      admin.initializeApp({ projectId: 'test-project' });
    }
    // Not configured: fail loudly instead of starting without token verification
    else {
      throw new Error(
        'Firebase Admin SDK not configured. Please set either:\n' +
        '  1. GOOGLE_APPLICATION_CREDENTIALS (path to serviceAccountKey.json file)\n' +
        '  2. FIREBASE_SERVICE_ACCOUNT_JSON (JSON string)\n' +
        '  3. FIREBASE_PROJECT_ID (for Application Default Credentials)'
      );
    }
    
    initialized = true;
  } catch (error) {
    console.error(`❌ Firebase Admin initialization failed: ${error.message}`);
    throw error;
  }

  return admin;
}

const firebaseAdmin = initFirebaseAdmin();

module.exports = firebaseAdmin;
