import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/order_model.dart';

class OrderApiService {
  static String get baseUrl => kIsWeb
      ? 'http://localhost:5241/api/Orders'
      : 'http://10.0.2.2:5241/api/Orders';

  Future<OrderModel> createOrder(OrderModel order) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(order.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return OrderModel.fromJson(decoded);
      }
      return order;
    }
    throw Exception(
      'Could not create order (${response.statusCode}): ${response.body}',
    );
  }

  Future<List<OrderModel>> getOrders() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final list = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> && decoded['data'] is List
          ? decoded['data'] as List
          : <dynamic>[]);
      return list
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    throw Exception('Could not load orders (${response.statusCode})');
  }

  Future<OrderModel> getOrderById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return OrderModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body) as Map),
      );
    }
    throw Exception('Could not load order details (${response.statusCode})');
  }
}