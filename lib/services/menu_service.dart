import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MenuItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final String description;
  final String image;
  final bool isAvailable;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.image,
    required this.isAvailable,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      isAvailable: json['isAvailable'] ?? false,
    );
  }
}

class MenuService {
  // Development server URL - use the appropriate one for your environment
  // For web development in Chrome: use http://localhost:3000/api
  // For Android emulator: use http://10.0.2.2:3000/api
  // For iOS simulator: use http://localhost:3000/api
  static const String baseUrl = 'http://localhost:3000/api';

  // No sample data - using only data from the backend

  static Future<List<MenuItem>> getMenuItems() async {
    try {
      if (kDebugMode) {
        print('Fetching menu items from: $baseUrl/menu');
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/menu'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      
      if (kDebugMode) {
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Handle different response formats
        List<dynamic> items = [];
        if (data is Map) {
          if (data.containsKey('data')) {
            items = data['data'] is List ? data['data'] : [data['data']];
          } else if (data.containsKey('items') && data['items'] is List) {
            items = data['items'];
          } else if (data.isNotEmpty) {
            items = [data];
          }
        } else if (data is List) {
          items = data;
        }
        
        // Convert to MenuItem objects
        return items.map((item) => MenuItem.fromJson(item)).toList();
      }
      
      throw Exception('Failed to load menu items: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching menu items: $e');
      }
      rethrow;
    }
  }

  static Future<List<MenuItem>> getMenuItemsByCategory(String category) async {
    try {
      if (kDebugMode) {
        print('Fetching items for category: $category');
      }
      
      final url = '$baseUrl/menu/category/${Uri.encodeComponent(category)}';
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      
      if (kDebugMode) {
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Handle different response formats
        List<dynamic> items = [];
        if (data is Map) {
          if (data.containsKey('data')) {
            items = data['data'] is List ? data['data'] : [data['data']];
          } else if (data.containsKey('items') && data['items'] is List) {
            items = data['items'];
          } else if (data.isNotEmpty) {
            items = [data];
          }
        } else if (data is List) {
          items = data;
        }
        
        // Convert to MenuItem objects
        return items.map((item) => MenuItem.fromJson(item)).toList();
      }
      
      throw Exception('Failed to load menu items for category $category: ${response.statusCode}');
    } catch (e, stackTrace) {
      print('Error fetching menu items by category $category: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }
}
