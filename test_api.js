const axios = require('axios');

async function testMenuApi() {
  try {
    // Test getting all menu items
    console.log('Testing GET /api/menu');
    const allItems = await axios.get('http://localhost:3000/api/menu');
    console.log('Response status:', allItems.status);
    console.log('Response data structure:', Object.keys(allItems.data));
    
    // Test getting items by category
    console.log('\nTesting GET /api/menu/category/Chaopan');
    const byCategory = await axios.get('http://localhost:3000/api/menu/category/Chaopan');
    console.log('Response status:', byCategory.status);
    console.log('Response data structure:', Object.keys(byCategory.data));
    
    // Log the first item if available
    if (byCategory.data.data && byCategory.data.data.length > 0) {
      console.log('First item:', JSON.stringify(byCategory.data.data[0], null, 2));
    }
    
  } catch (error) {
    console.error('Error testing API:', error.message);
    if (error.response) {
      console.error('Response status:', error.response.status);
      console.error('Response data:', error.response.data);
    }
  }
}

testMenuApi();
