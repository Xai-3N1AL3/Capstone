const express = require('express');
const router = express.Router();
const upload = require('../middleware/upload');
const { 
  register, 
  login, 
  getSecurityQuestions,
  resetPassword,
  getProfile,
  getSecurityQuestionsList,
  updateProfile
} = require('../controllers/authController');
const { protect } = require('../middleware/auth');

// Public routes
router.post('/register', register);
router.post('/login', login);
router.get('/security-questions', getSecurityQuestionsList);
router.post('/forgot-password', getSecurityQuestions);
router.post('/reset-password', resetPassword);

// Protected routes
router.get('/profile', protect, getProfile);
router.put('/profile', 
  protect, 
  (req, res, next) => {
    console.log('\n=== PROFILE UPDATE REQUEST ===');
    console.log('Method:', req.method);
    console.log('URL:', req.originalUrl);
    console.log('Headers:', JSON.stringify(req.headers, null, 2));
    console.log('Body:', JSON.stringify(req.body, null, 2));
    console.log('==========================\n');
    next();
  },
  upload.single('profileImage'),
  (err, req, res, next) => {
    if (err) {
      console.error('\n=== UPLOAD MIDDLEWARE ERROR ===');
      console.error('Error:', err.message);
      console.error('Stack:', err.stack);
      console.error('Request Headers:', JSON.stringify(req.headers, null, 2));
      console.error('Request Body:', JSON.stringify(req.body, null, 2));
      console.error('File:', req.file);
      console.error('==============================\n');
      
      return res.status(400).json({
        success: false,
        message: err.message || 'File upload failed',
        error: process.env.NODE_ENV === 'development' ? err.message : undefined
      });
    }
    next();
  },
  updateProfile
);

module.exports = router;
