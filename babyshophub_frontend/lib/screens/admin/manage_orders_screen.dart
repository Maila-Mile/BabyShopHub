import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_order_screen.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  List<dynamic> orders = [];
  bool isLoading = true;
  String? errorMessage;
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  static const Color pink = Color(0xFFE85D9E);
  static const Color lightPink = Color(0xFFFFE6F0);
  static const Color dark = Color(0xFF30243A);

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  List<dynamic> get filteredOrders {
    if (searchQuery.trim().isEmpty) {
      return orders;
    }

    final query = searchQuery.toLowerCase().trim();

    return orders.where((order) {
      return order['customerName']
          .toString()
          .toLowerCase()
          .contains(query) ||
          order['phone']
              .toString()
              .toLowerCase()
              .contains(query) ||
          order['id']
              .toString()
              .toLowerCase()
              .contains(query) ||
          order['status']
              .toString()
              .toLowerCase()
              .contains(query);
    }).toList();
  }

  Future<void> fetchOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getOrders();

      if (!mounted) return;

      setState(() {
        orders = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> editOrder(Map<String, dynamic> order) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditOrderScreen(order: order),
      ),
    );

    if (result == true) {
      fetchOrders();
    }
  }

  Future<void> deleteOrder(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Order'),
        content: const Text(
          'Are you sure you want to delete this order?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteOrder(id: id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order deleted successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      fetchOrders();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return 'Date unavailable';
    }
  }

  String formatAmount(dynamic amount) {
    final value = double.tryParse(amount?.toString() ?? '') ?? 0;
    return 'Rs. ${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FB),
      appBar: AppBar(
        title: const Text(
          'Manage Orders',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: dark),
        actions: [
          IconButton(
            onPressed: fetchOrders,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh orders',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: pink),
      )
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 45,
              ),
              const SizedBox(height: 12),
              const Text(
                'Could not load orders',
                style: TextStyle(
                  color: dark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: fetchOrders,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : orders.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 65,
              color: pink.withOpacity(0.7),
            ),
            const SizedBox(height: 12),
            const Text(
              'No orders yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Customer orders will appear here.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        color: pink,
        onRefresh: fetchOrders,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightPink,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.receipt_long,
                    color: pink,
                    size: 30,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Orders',
                        style: TextStyle(
                          color: dark,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${orders.length}',
                        style: const TextStyle(
                          color: dark,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search Bar
            const SizedBox(height: 18),
            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search orders by name, phone, ID or status...',
                prefixIcon: const Icon(Icons.search, color: pink),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      searchQuery = '';
                    });
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 18),
            ...filteredOrders.asMap().entries.map((entry) {
              final index = entry.key;
              final order =
              Map<String, dynamic>.from(entry.value as Map);

              final items = order['items'] is List
                  ? order['items'] as List
                  : [];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #${index + 1}',
                            style: const TextStyle(
                              color: dark,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: lightPink,
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              order['status']?.toString() ??
                                  'Pending',
                              style: const TextStyle(
                                color: pink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Placed on: ${formatDate(order['createdAt'])}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const Divider(height: 24),
                      const Text(
                        'Customer Details',
                        style: TextStyle(
                          color: dark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _detailRow(
                        Icons.person_outline,
                        order['customerName']?.toString() ??
                            'N/A',
                      ),
                      _detailRow(
                        Icons.phone_outlined,
                        order['phone']?.toString() ?? 'N/A',
                      ),
                      _detailRow(
                        Icons.location_on_outlined,
                        '${order['shippingAddress'] ?? 'N/A'}, ${order['city'] ?? ''}',
                      ),
                      _detailRow(
                        Icons.payment_outlined,
                        'Payment: ${order['paymentMethod'] ?? 'N/A'}',
                      ),
                      const Divider(height: 24),
                      const Text(
                        'Order Items',
                        style: TextStyle(
                          color: dark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (items.isEmpty)
                        const Text('No item details available')
                      else
                        ...items.map((item) {
                          final product =
                          Map<String, dynamic>.from(
                              item as Map);

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    product['productName']
                                        ?.toString() ??
                                        'Product',
                                    style: const TextStyle(
                                      color: dark,
                                    ),
                                  ),
                                ),
                                Text(
                                  'x${product['quantity'] ?? 1}',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  formatAmount(
                                    (double.tryParse(
                                        product['unitPrice']
                                            ?.toString() ??
                                            '') ??
                                        0) *
                                        (int.tryParse(
                                            product['quantity']
                                                ?.toString() ??
                                                '') ??
                                            1),
                                  ),
                                  style: const TextStyle(
                                    color: dark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount',
                            style: TextStyle(
                              color: dark,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            formatAmount(order['totalAmount']),
                            style: const TextStyle(
                              color: pink,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => editOrder(order),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Edit'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: pink,
                                side: const BorderSide(color: pink),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => deleteOrder(order['id'].toString()),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Delete'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: pink),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: dark),
            ),
          ),
        ],
      ),
    );
  }
}