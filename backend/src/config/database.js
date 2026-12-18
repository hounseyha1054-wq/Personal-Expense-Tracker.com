const mongoose = require('mongoose');

const connectDB = async () => {
  const uri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/expense_tracker';
  
  try {
    // Security Fix: Validate database name in URI (for MongoDB Atlas URIs)
    if (uri.includes('mongodb+srv://') || uri.includes('mongodb://')) {
      const uriWithoutProtocol = uri.replace(/^mongodb(\+srv)?:\/\//, '');
      const afterHost = uriWithoutProtocol.split('/')[1] || '';
      const dbName = afterHost.split('?')[0];
      
      if (!dbName || dbName.trim() === '') {
        throw new Error(
          'MongoDB URI is missing database name. ' +
          'Please add database name: mongodb+srv://user:pass@host/DATABASE_NAME?retryWrites=true&w=majority'
        );
      }
      console.log(`[MongoDB] Connecting to database: ${dbName}`);
    }
    
    // Connect with recommended options
    const conn = await mongoose.connect(uri, {
      autoIndex: true,
      retryWrites: true,
      w: 'majority'
    });
    
    console.log(`✅ MongoDB Connected: ${conn.connection.host} / ${conn.connection.name}`);
    return conn;
  } catch (error) {
    console.error(`❌ MongoDB Connection Error: ${error.message}`);
    // Let the caller decide (server.js retries); never kill the process here.
    throw error;
  }
};

module.exports = connectDB;
