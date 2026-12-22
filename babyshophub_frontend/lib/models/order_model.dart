class OrderItem {
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final String? imageUrl;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: (json['productId'] ?? json['id'] ?? '').toString(),
      productName:
      (json['productName'] ?? json['name'] ?? '').toString(),
      unitPrice:
      (json['unitPrice'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble() ??
          0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: json['imageUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'unitPrice': unitPrice,
      'quantity': quantity,
    };
  }
}

class OrderModel {
  final String? id;
  final String customerName;
  final String phone;
  final String shippingAddress;
  final String city;
  final String paymentMethod;
  final String status;
  final double totalAmount;
  final List<OrderItem> items;
  final DateTime? createdAt;

  OrderModel({
    this.id,
    required this.customerName,
    required this.phone,
    required this.shippingAddress,
    this.city = 'Karachi',
    required this.paymentMethod,
    this.status = 'Pending',
    required this.totalAmount,
    required this.items,
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return OrderModel(
      id: (json['id'] ?? json['_id'] ?? json['orderId'])?.toString(),
      customerName: (json['customerName'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      shippingAddress: (json['shippingAddress'] ?? '').toString(),
      city: (json['city'] ?? 'Karachi').toString(),
      paymentMethod: (json['paymentMethod'] ?? 'COD').toString(),
      status: (json['status'] ?? 'Pending').toString(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      items: rawItems
          .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerName': customerName,
      'phone': phone,
      'shippingAddress': shippingAddress,
      'city': city,
      'paymentMethod': paymentMethod,
      'status': status,
      'totalAmount': totalAmount,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }
}