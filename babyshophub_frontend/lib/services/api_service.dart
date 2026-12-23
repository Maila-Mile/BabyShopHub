
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ApiService {
  // Web par localhost, Android emulator par 10.0.2.2
  static const String baseUrl =
      kIsWeb ? 'http://localhost:5241' : 'http://10.0.2.2:5241';
  static String? token;

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      'Status: ${response.statusCode}, Response: ${response.body}',
    );
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      token = data['token'];
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data['message'] ?? 'Login failed');
  }

  static Future<List<dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/products'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Failed to load products: ${response.body}');
  }

  static Future<List<dynamic>> getUsers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Failed to load users: ${response.body}');
  }

  static Future<void> addUser({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to add user: ${response.body}');
    }
  }

  static Future<List<dynamic>> getOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/orders'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Failed to load orders: ${response.body}');
  }

  static Future<void> updateOrder({
    required String id,
    required Map<String, dynamic> order,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/orders/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(order),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update order: ${response.body}');
    }
  }

  static Future<void> deleteOrder({
    required String id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/orders/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete order: ${response.body}');
    }
  }

  static Future<void> createProduct({
    required String name,
    required String brand,
    required String category,
    required String description,
    required double price,
    required int stock,
    required String imageUrl,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/products'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'brand': brand,
        'category': category,
        'description': description,
        'price': price,
        'stock': stock,
        'imageUrl': imageUrl,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Failed to create product: ${response.body}',
      );
    }
  }

  static Future<void> updateProduct({
    required String id,
    required String name,
    required String brand,
    required String category,
    required String description,
    required double price,
    required int stock,
    required String imageUrl,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'brand': brand,
        'category': category,
        'description': description,
        'price': price,
        'stock': stock,
        'imageUrl': imageUrl,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update product: ${response.body}',
      );
    }
  }

  static Future<void> updateUser({
    required String id,
    required String fullName,
    required String email,
    required String role,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/users/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'role': role,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update user: ${response.body}');
    }
  }

  static Future<void> deleteProduct({
    required String id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/products/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete product: ${response.body}');
    }
  }

  static Future<void> deleteUser({
    required String id,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/users/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete user: ${response.body}');
    }
  }

}
