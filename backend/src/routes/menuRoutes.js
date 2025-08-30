const express = require('express');
const menuItemController = require('../controllers/menuItemController');
const { protect } = require('../middleware/auth');

const router = express.Router();

// Public routes
router.get('/', menuItemController.getMenuItems);
router.get('/category/:category', menuItemController.getMenuItemsByCategory);
router.get('/:id', menuItemController.getMenuItem);

// Temporarily enable POST for adding products (without authentication)
router.post('/', menuItemController.createMenuItem);

// Protected routes (Admin only) - for future use
router.use(protect);

router.patch('/:id', (req, res) => {
  res.status(503).json({
    success: false,
    message: 'Admin panel is under construction'
  });
});

router.delete('/:id', (req, res) => {
  res.status(503).json({
    success: false,
    message: 'Admin panel is under construction'
  });
});

module.exports = router;
