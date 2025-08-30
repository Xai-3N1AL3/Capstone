const mongoose = require('mongoose');

const menuItemSchema = new mongoose.Schema({
    name: {
        type: String,
        required: [true, 'Please provide a name for the menu item'],
        trim: true
    },
    category: {
        type: String,
        required: [true, 'Please provide a category'],
        enum: ['Chaopan', 'Bilao', 'Snacks', 'Platter']
    },
    price: {
        type: Number,
        required: [true, 'Please provide a price'],
        min: [0, 'Price cannot be negative']
    },
    description: {
        type: String,
        required: [true, 'Please provide a description']
    },
    image: {
        type: String,
        default: 'default.jpg'
    },
    isAvailable: {
        type: Boolean,
        default: true
    },
    ingredients: [String],
    spiceLevel: {
        type: String,
        enum: ['Mild', 'Medium', 'Spicy'],
        default: 'Medium'
    },
    servingSize: String,
    includes: [String],
    createdAt: {
        type: Date,
        default: Date.now
    }
});

// Create text index for search functionality
menuItemSchema.index({ name: 'text', description: 'text', category: 'text' });

module.exports = mongoose.model('MenuItem', menuItemSchema);
