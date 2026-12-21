import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import '../models/order_model.dart';

class OrderApiService {
  static const int _apiPort = 7110;

  static String get baseUrl {
    if (kIsWeb) return 'https://localhost:$_apiPort/api/Orders';
    if (Platform.isAndroid) return 'https://10.0.2.2:$_apiPort/api/Orders';
    return 'https://localhost:$_apiPort/api/Orders';
  }

  http.Client _createClient() {
    if (kIsWeb) return http.Client();
    final ioClient = HttpClient()
      ..badCertificateCallback = (cert, host, port) =>
      host == '10.0.2.2' || host == 'localhost';
    return IOClient(ioClient);
  }

  Future<OrderModel> createOrder(OrderModel order) async {
    final client = _createClient();
    try {
      final response = await client.post(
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
        'Order create nahi ho saka (${response.statusCode}): ${response.body}',
      );
    } finally {
      client.close();
    }
  }

  Future<List<OrderModel>> getOrders() async {
    final client = _createClient();
    try {
      final response = await client.get(Uri.parse(baseUrl));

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
      throw Exception('Orders load nahi hue (${response.statusCode})');
    } finally {
      client.close();
    }
  }

  Future<OrderModel> getOrderById(String id) async {
    final client = _createClient();
    try {
      final response = await client.get(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 200) {
        return OrderModel.fromJson(
          Map<String, dynamic>.from(jsonDecode(response.body) as Map),
        );
      }
      throw Exception('Order detail nahi mili (${response.statusCode})');
    } finally {
      client.close();
    }
  }
}