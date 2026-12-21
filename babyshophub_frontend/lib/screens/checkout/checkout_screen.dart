// lib/screens/checkout/checkout_screen.dart
import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/order_api_service.dart';
import '../orders/order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<OrderItem> items;
  final double totalAmount;

  const CheckoutScreen({
    super.key,
    required this.items,
    required this.totalAmount,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Karachi');

  String _paymentMethod = 'COD';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final order = OrderModel(
        customerName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        shippingAddress: _addressCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        paymentMethod: _paymentMethod,
        status: 'Pending',
        totalAmount: widget.totalAmount,
        items: widget.items,
      );

      final created = await OrderApiService().createOrder(order);
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(order: created),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order nahi ho saka: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Naam likhein' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Phone likhein' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Shipping Address'),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Address likhein' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cityCtrl,
              decoration: const InputDecoration(labelText: 'City'),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'City likhein' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              decoration: const InputDecoration(labelText: 'Payment Method'),
              items: const [
                DropdownMenuItem(
                  value: 'COD',
                  child: Text('Cash on Delivery (COD)'),
                ),
                DropdownMenuItem(value: 'Card', child: Text('Card')),
              ],
              onChanged: (v) => setState(() => _paymentMethod = v ?? 'COD'),
            ),
            const SizedBox(height: 20),
            Text(
              'Total: ${widget.totalAmount.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _placeOrder,
              child: _isSubmitting
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Place Order'),
            ),
          ],
        ),
      ),
    );
  }
}