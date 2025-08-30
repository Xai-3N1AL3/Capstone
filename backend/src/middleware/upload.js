const multer = require('multer');
const path = require('path');
const fs = require('fs');

// Create uploads directory if it doesn't exist
const uploadDir = path.join(__dirname, '../../uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// Configure multer storage
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, uploadDir);
  },
  filename: function (req, file, cb) {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});

// File filter to accept only images
const fileFilter = (req, file, cb) => {
  try {
    const allowedTypes = ['image/jpeg', 'image/png', 'image/jpg'];
    const maxSize = 5 * 1024 * 1024; // 5MB
    
    console.log('\n=== FILE UPLOAD ATTEMPT ===');
    console.log('Original Name:', file.originalname);
    console.log('MIME Type:', file.mimetype);
    console.log('File Size:', file.size, 'bytes');
    
    if (!allowedTypes.includes(file.mimetype)) {
      console.error('❌ Invalid file type:', file.mimetype);
      return cb(new Error('Invalid file type. Only JPEG, JPG, and PNG files are allowed.'), false);
    }
    
    if (file.size > maxSize) {
      console.error('❌ File too large:', file.size, 'bytes (max:', maxSize, 'bytes)');
      return cb(new Error('File size exceeds the 5MB limit'), false);
    }
    
    console.log('✅ File accepted:', file.originalname);
    console.log('==========================\n');
    cb(null, true);
    
  } catch (error) {
    console.error('❌ File filter error:', error);
    cb(error, false);
  }
};

// Initialize multer with configuration
const upload = multer({
  storage: storage,
  fileFilter: fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024 // 5MB limit
  }
});

module.exports = upload;
