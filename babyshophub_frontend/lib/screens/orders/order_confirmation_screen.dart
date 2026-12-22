import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import 'order_history_screen.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final OrderModel order;

  const OrderConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.check_circle, size: 72, color: Colors.green),
            const SizedBox(height: 16),
            Text(
              'Thank you! Your order has been placed.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Text('Order ID: ${order.id ?? "Generated"}'),
            Text('Status: ${order.status}'),
            Text('Payment: ${order.paymentMethod}'),
            Text('Total Amount: ${order.totalAmount.toStringAsFixed(0)}'),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                );
              },
              child: const Text('Check Order History'),
            ),
          ],
        ),
      ),
    );
  }
}