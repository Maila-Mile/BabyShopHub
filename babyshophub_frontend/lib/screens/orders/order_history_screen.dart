import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/order_api_service.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<OrderModel>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = OrderApiService().getOrders();
  }

  Future<void> _refresh() async {
    setState(() {
      _ordersFuture = OrderApiService().getOrders();
    });
    await _ordersFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<OrderModel>>(
          future: _ordersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final orders = snapshot.data ?? const [];
            if (orders.isEmpty) {
              return const Center(child: Text('Abhi koi order nahi mila.'));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final o = orders[index];
                return Card(
                  child: ListTile(
                    title: Text('Order #${o.id ?? (index + 1)} • ${o.status}'),
                    subtitle: Text(
                      '${o.customerName} • ${o.paymentMethod}\n${o.shippingAddress}',
                    ),
                    trailing: Text(o.totalAmount.toStringAsFixed(0)),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}