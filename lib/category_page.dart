import 'package:flutter/material.dart';
import 'package:capstone_proj/pages/settings_page.dart';
import 'package:capstone_proj/pages/profile_page.dart';
import 'package:capstone_proj/pages/logout_page.dart';
import 'package:capstone_proj/pages/order_tracking_page.dart';
import 'package:capstone_proj/pages/product_details_page.dart';
import 'package:capstone_proj/services/menu_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:capstone_proj/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:capstone_proj/providers/language_provider.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  bool _isLoading = true;
  List<MenuItem> _menuItems = [];
  List<MenuItem> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
    // Add listener for language changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      languageProvider.addListener(_onLanguageChanged);
    });
  }

  @override
  void dispose() {
    // Remove listener when the widget is disposed
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    languageProvider.removeListener(_onLanguageChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onLanguageChanged() {
    // Reload menu items when language changes
    if (mounted) {
      _loadMenuItems();
    }
  }

  Future<void> _loadMenuItems() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      print('Loading items for category: $selectedCategory');
      final items = await MenuService.getMenuItemsByCategory(selectedCategory);
      print('Items loaded: ${items.length}');

      if (!mounted) return;

      print('Successfully loaded ${items.length} items');
      setState(() {
        _menuItems = items;
        _filteredItems = items;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('Error loading menu items: $e');
      print('Stack trace: $stackTrace');

      if (!mounted) return;

      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.translate('failed_to_load_menu') ??
                  'Failed to load menu items. Please try again.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterItems(String query) {
    setState(() {
      _filteredItems = _menuItems.where((item) {
        return item.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  // Helper method to build tab buttons
  Widget _buildTabButton(String category, bool isActive, VoidCallback onTap) {
    // Map category to localization key
    final Map<String, String> categoryToKey = {
      'Chaopan': 'category_chaopan',
      'Bilao': 'category_bilao',
      'Snacks': 'category_snacks',
      'Platter': 'category_platter',
    };

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFD9B56B) : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            AppLocalizations.of(
                  context,
                )!.translate(categoryToKey[category] ?? category) ??
                category,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey[600],
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  String selectedCategory = 'Chaopan';
  final TextEditingController _searchController = TextEditingController();

  Widget _buildMenuItemCard(MenuItem item) {
    final heroTag = 'item_${item.id}';
    final imageUrl = item.image.isNotEmpty
        ? '${MenuService.baseUrl.replaceAll('/api', '')}/uploads/${item.image}'
        : 'https://via.placeholder.com/150';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image
          Expanded(
            flex: 3,
            child: Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            ),
          ),
          // Details
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '₱${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailsPage(
                            menuItem: item,
                            heroTag: heroTag,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD9B56B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.translate('add_to_cart') ??
                          'Add to Cart',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Locale? _currentLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newLocale = Localizations.localeOf(context);
    if (_currentLocale != newLocale) {
      _currentLocale = newLocale;
      _loadMenuItems();
      if (mounted) setState(() {});
    }
  }

  // Get localized category name
  String getLocalizedCategory(String category) {
    // This will force the widget to rebuild when locale changes
    final _ = Localizations.localeOf(context);
    // Get translation directly
    final translation = AppLocalizations.of(context)!.translate('category_${category.toLowerCase()}');
    return translation ?? category;
  }

  // Category keys (these should match your translation keys)
  static const List<String> _categoryKeys = [
    'Chaopan',
    'Bilao',
    'Platter',
    'Snacks',
  ];

  // Get the list of categories with current locale
  List<String> get categories => _categoryKeys;

  @override
  Widget build(BuildContext context) {
    // The widget will automatically rebuild when the locale changes

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          backgroundColor: const Color(0xFFD9B56B),
          title: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Image.asset('asset/logo.png', height: 45),
          ),
          centerTitle: true,
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
          ],
        ),
      ),
      endDrawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.restaurant_menu),
                title: Text(
                  AppLocalizations.of(context)!.translate('menu') ?? 'Menu',
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const CategoryPage()),
                    (route) => false,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(
                  AppLocalizations.of(context)!.translate('profile') ??
                      'Profile',
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(
                  AppLocalizations.of(context)!.translate('settings') ??
                      'Settings',
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  );
                },
              ),
              const Spacer(),
              const Divider(thickness: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  AppLocalizations.of(context)!.translate('sign_out') ?? 'Sign Out',
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(
                        AppLocalizations.of(context)!.translate('sign_out') ?? 'Sign Out',
                      ),
                      content: Text(
                        AppLocalizations.of(context)!.translate('sign_out_confirmation') ?? 
                            'Are you sure you want to sign out?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            AppLocalizations.of(context)!.translate('cancel') ??
                                'Cancel',
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LogoutPage(),
                              ),
                            );
                          },
                          child: Text(
                            AppLocalizations.of(context)!.translate('sign_out') ?? 'Sign Out',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                hintText:
                    AppLocalizations.of(
                      context,
                    )!.translate('search_menu_items') ??
                    'Search menu items...',
                hintStyle: const TextStyle(color: Colors.grey),
                fillColor: Colors.grey[100],
                filled: true,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(
                    color: Color(0xFFD9B56B),
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) {
                _filterItems(value);
              },
            ),
          ),

          // Categories and Track Order Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTabButton(
                  AppLocalizations.of(context)!.translate('categories') ??
                      'Categories',
                  true,
                  () {
                    // Refresh the current category
                    _loadMenuItems();
                  },
                ),
                _buildTabButton(
                  AppLocalizations.of(context)!.translate('track_order') ??
                      'Track Order',
                  false,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OrderTrackingPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // Category tabs with automatic language update
          Container(
            color: const Color(0xFFD9B56B),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: categories.map((category) {
                final isSelected = selectedCategory == category;
                return TextButton(
                  onPressed: () {
                    setState(() {
                      selectedCategory = category;
                      _loadMenuItems();
                    });
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: isSelected
                        ? const Color(0xFFF8E3AD)
                        : Colors.transparent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: Text(
                    getLocalizedCategory(category),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
            ),
          ),
          // Category subtitle
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              AppLocalizations.of(context)!.translate(selectedCategory) ??
                  selectedCategory,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4E342E),
                letterSpacing: 1.2,
                fontFamily: 'Georgia',
              ),
            ),
          ),
          // Menu Items Grid
          _isLoading
              ? const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFD9B56B),
                      ),
                    ),
                  ),
                )
              : _filteredItems.isEmpty
              ? Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.fastfood_outlined,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(
                                context,
                              )!.translate('no_items_found') ??
                              'No items found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailsPage(
                                menuItem: item,
                                heroTag: 'item_${item.id}',
                              ),
                            ),
                          );
                        },
                        child: _buildMenuItemCard(item),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
