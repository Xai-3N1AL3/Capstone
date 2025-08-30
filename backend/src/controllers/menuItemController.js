const MenuItem = require('../models/MenuItem');
const AppError = require('../utils/appError');
const catchAsync = require('../utils/catchAsync');

// @desc    Create a new menu item
// @route   POST /api/menu
// @access  Public (Temporarily enabled for testing)
exports.createMenuItem = catchAsync(async (req, res, next) => {
    const newItem = await MenuItem.create(req.body);
    
    res.status(201).json({
        success: true,
        data: newItem
    });
});

// Sample menu items data
const sampleMenuItems = [
  {
    _id: '1',
    name: 'Chao Fan Special',
    category: 'Chaopan',
    price: 120.00,
    description: 'Special fried rice with mixed seafood, chicken, and vegetables',
    image: 'chao_fan_special.jpg',
    isAvailable: true,
    ingredients: ['rice', 'shrimp', 'chicken', 'vegetables', 'eggs'],
    spiceLevel: 'Medium'
  },
  {
    _id: '2',
    name: 'Yang Chow Fried Rice',
    category: 'Chaopan',
    price: 110.00,
    description: 'Classic Chinese fried rice with ham, shrimp, and vegetables',
    image: 'yang_chow.jpg',
    isAvailable: true,
    ingredients: ['rice', 'ham', 'shrimp', 'carrots', 'peas', 'eggs'],
    spiceLevel: 'Mild'
  },
  {
    _id: '3',
    name: 'Bilao Special',
    category: 'Bilao',
    price: 800.00,
    servingSize: 'Good for 4-5 persons',
    description: 'Assorted fried and grilled dishes served on a bilao',
    image: 'bilao_special.jpg',
    isAvailable: true,
    includes: ['grilled liempo', 'fried chicken', 'pancit', 'lumpia', 'steamed rice']
  },
  {
    _id: '4',
    name: 'Lumpiang Shanghai',
    category: 'Snacks',
    price: 150.00,
    servingSize: '12 pieces',
    description: 'Crispy pork spring rolls with sweet chili sauce',
    image: 'lumpia.jpg',
    isAvailable: true
  }
];

// @desc    Get all menu items
// @route   GET /api/menu
// @access  Public
exports.getMenuItems = catchAsync(async (req, res, next) => {
    // Filtering
    const queryObj = { ...req.query };
    const excludedFields = ['page', 'sort', 'limit', 'fields'];
    excludedFields.forEach(el => delete queryObj[el]);

    // Advanced filtering
    let queryStr = JSON.stringify(queryObj);
    queryStr = queryStr.replace(/\b(gte|gt|lte|lt)\b/g, match => `$${match}`);
    
    let query = MenuItem.find(JSON.parse(queryStr));
    
    // Sorting
    if (req.query.sort) {
        const sortBy = req.query.sort.split(',').join(' ');
        query = query.sort(sortBy);
    } else {
        query = query.sort('category name');
    }

    // Field limiting
    if (req.query.fields) {
        const fields = req.query.fields.split(',').join(' ');
        query = query.select(fields);
    } else {
        query = query.select('-__v');
    }

    // Pagination
    const page = req.query.page * 1 || 1;
    const limit = req.query.limit * 1 || 100;
    const skip = (page - 1) * limit;
    
    query = query.skip(skip).limit(limit);

    const menuItems = await query;

    res.status(200).json({
        success: true,
        results: menuItems.length,
        data: menuItems
    });
});

// @desc    Get menu items by category
// @route   GET /api/menu/category/:category
// @access  Public
exports.getMenuItemsByCategory = catchAsync(async (req, res, next) => {
    const { category } = req.params;
    const items = await MenuItem.find({ 
        category: category,
        isAvailable: true 
    });
    
    res.status(200).json({
        success: true,
        results: items.length,
        data: items
    });
});

// @desc    Get single menu item
// @route   GET /api/menu/:id
// @access  Public
exports.getMenuItem = catchAsync(async (req, res, next) => {
    const item = await MenuItem.findById(req.params.id);
    
    if (!item) {
        return next(new AppError('No menu item found with that ID', 404));
    }
    
    res.status(200).json({
        success: true,
        data: item
    });
});

// @desc    Update menu item
// @route   PATCH /api/menu/:id
// @access  Private/Admin
exports.updateMenuItem = catchAsync(async (req, res, next) => {
    // Disabled for now as admin panel is under construction
    return next(new AppError('Admin panel is under construction', 503));
    
    // This code will be used when admin panel is ready
    /*
    const item = await MenuItem.findByIdAndUpdate(req.params.id, req.body, {
        new: true,
        runValidators: true
    });
    
    if (!item) {
        return next(new AppError('No menu item found with that ID', 404));
    }
    
    res.status(200).json({
        success: true,
        data: item
    });
    */
});

// @desc    Delete menu item
// @route   DELETE /api/menu/:id
// @access  Private/Admin
exports.deleteMenuItem = catchAsync(async (req, res, next) => {
    // Disabled for now as admin panel is under construction
    return next(new AppError('Admin panel is under construction', 503));
    
    // This code will be used when admin panel is ready
    /*
    const item = await MenuItem.findByIdAndDelete(req.params.id);
    
    if (!item) {
        return next(new AppError('No menu item found with that ID', 404));
    }
    
    res.status(204).json({
        success: true,
        data: null
    });
    */
});
