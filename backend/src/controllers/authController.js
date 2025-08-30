const User = require('../models/User');
const jwt = require('jsonwebtoken');

// Security Questions
const SECURITY_QUESTIONS = [
  'What was the name of your first pet?',
  'What city were you born in?',
  'What is your mother\'s maiden name?',
  'What was the make of your first car?',
  'What is the name of your favorite teacher?'
];

// Generate JWT Token
const generateToken = (id) => {
  return jwt.sign(
    { id },
    process.env.JWT_SECRET,
    { expiresIn: '24h' }
  );
};

// @desc    Register a new user
// @route   POST /api/register
// @access  Public
exports.register = async (req, res) => {
  try {
    const { name, email, password, securityQuestions } = req.body;
    
    // Validate input
    if (!name || !email || !password || !securityQuestions) {
      return res.status(400).json({ 
        success: false, 
        message: 'All fields are required' 
      });
    }

    // Check if user exists
    const userExists = await User.findOne({ email });
    if (userExists) {
      return res.status(400).json({ 
        success: false, 
        message: 'User already exists' 
      });
    }

    // Create user
    const user = await User.create({
      name,
      email,
      password,
      securityQuestions: securityQuestions.map(q => ({
        question: q.question,
        answer: q.answer.toLowerCase().trim()
      }))
    });

    // Generate token
    const token = generateToken(user._id);

    res.status(201).json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email
      }
    });

  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: process.env.NODE_ENV === 'development' ? error.message : undefined
    });
  }
};

// @desc    Login user
// @route   POST /api/login
// @access  Public
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Check if user exists
    const user = await User.findOne({ email }).select('+password');
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials'
      });
    }

    // Check password
    const isMatch = await user.matchPassword(password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials'
      });
    }

    // Generate token
    const token = generateToken(user._id);

    res.json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email
      }
    });

  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
};

// @desc    Get security questions for password reset
// @route   POST /api/forgot-password
// @access  Public
exports.getSecurityQuestions = async (req, res) => {
  try {
    const { email } = req.body;
    const user = await User.findOne({ email });
    
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }
    
    res.json({
      success: true,
      email: user.email,
      securityQuestions: user.securityQuestions.map(q => q.question)
    });
  } catch (error) {
    console.error('Get security questions error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
};

// @desc    Reset password
// @route   POST /api/reset-password
// @access  Public
exports.resetPassword = async (req, res) => {
  try {
    const { email, securityAnswers, newPassword } = req.body;
    
    // Find user with security answers
    const user = await User.findOne({ email }).select('+securityQuestions.answer');
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }
    
    // Verify security answers
    const isVerified = user.securityQuestions.every((question, index) => {
      const submittedAnswer = String(securityAnswers[index] || '').toLowerCase().trim();
      const storedAnswer = String(question.answer || '').toLowerCase().trim();
      return storedAnswer === submittedAnswer;
    });
    
    if (!isVerified) {
      return res.status(400).json({
        success: false,
        message: 'Security answers do not match'
      });
    }
    
    // Update password
    user.password = newPassword;
    await user.save();
    
    res.json({
      success: true,
      message: 'Password reset successful'
    });
    
  } catch (error) {
    console.error('Reset password error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
};

// @desc    Get current user profile
// @route   GET /api/profile
// @access  Private
exports.getProfile = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    res.json({
      success: true,
      user
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error'
    });
  }
};

// @desc    Get security questions list
// @route   GET /api/security-questions
// @access  Public
exports.getSecurityQuestionsList = (req, res) => {
  res.json({ 
    success: true, 
    questions: SECURITY_QUESTIONS 
  });
};

// @desc    Update user profile
// @route   PUT /api/profile
// @access  Private
exports.updateProfile = async (req, res) => {
  try {
    const { name, email, phone, address } = req.body;
    const userId = req.user.id;

    // Find the user
    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    // Update fields if provided
    if (name) user.name = name;
    if (email) user.email = email;
    if (phone) user.phone = phone;
    if (address) user.address = address;

    // Handle file upload if present
    if (req.file) {
      // In a real app, you'd upload to cloud storage (e.g., AWS S3, Cloudinary)
      // For now, we'll just store the file path
      user.profileImage = `/uploads/${req.file.filename}`;
    }

    await user.save();

    // Return updated user data
    res.json({
      success: true,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        phone: user.phone || '',
        address: user.address || '',
        profileImage: user.profileImage || '',
        createdAt: user.createdAt
      }
    });

  } catch (error) {
    // Detailed error logging
    console.error('\n=== PROFILE UPDATE ERROR ===');
    console.error('Timestamp:', new Date().toISOString());
    console.error('Error:', error.message);
    console.error('Stack:', error.stack);
    console.error('Request Body:', JSON.stringify(req.body, null, 2));
    console.error('Request File:', req.file ? {
      fieldname: req.file.fieldname,
      originalname: req.file.originalname,
      mimetype: req.file.mimetype,
      size: req.file.size
    } : 'No file uploaded');
    console.error('User ID:', req.user?.id);
    console.error('==========================\n');
    
    res.status(500).json({
      success: false,
      message: 'Error updating profile',
      error: process.env.NODE_ENV === 'development' ? error.message : undefined
    });
  }
};
