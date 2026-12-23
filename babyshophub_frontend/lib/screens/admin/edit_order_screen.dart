
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditOrderScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const EditOrderScreen({
    super.key,
    required this.order,
  });

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  static const Color pink = Color(0xFFE85D9E);
  static const Color dark = Color(0xFF30243A);

  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController cityController;

  late String selectedStatus;
  late String selectedPayment;

  bool isSaving = false;

  final List<String> statuses = [
    'Pending',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.order['customerName']?.toString() ?? '',
    );

    phoneController = TextEditingController(
      text: widget.order['phone']?.toString() ?? '',
    );

    addressController = TextEditingController(
      text: widget.order['shippingAddress']?.toString() ?? '',
    );

    cityController = TextEditingController(
      text: widget.order['city']?.toString() ?? '',
    );

    selectedStatus = widget.order['status']?.toString() ?? 'Pending';

    if (!statuses.contains(selectedStatus)) {
      selectedStatus = 'Pending';
    }

    selectedPayment =
        widget.order['paymentMethod']?.toString() ?? 'COD';
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    super.dispose();
  }

  Future<void> saveOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      final updatedOrder = {
        'customerName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'shippingAddress': addressController.text.trim(),
        'city': cityController.text.trim(),
        'paymentMethod': selectedPayment,
        'status': selectedStatus,
        'items': widget.order['items'] ?? [],
      };

      await ApiService.updateOrder(
        id: widget.order['id'].toString(),
        order: updatedOrder,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildField(
      String label,
      TextEditingController controller,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: pink),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: pink, width: 1.5),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FB),
      appBar: AppBar(
        title: const Text(
          'Edit Order',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: dark),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Customer Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 18),

              buildField(
                'Customer Name',
                nameController,
                Icons.person_outline,
              ),

              buildField(
                'Phone Number',
                phoneController,
                Icons.phone_outlined,
              ),

              buildField(
                'Shipping Address',
                addressController,
                Icons.location_on_outlined,
              ),

              buildField(
                'City',
                cityController,
                Icons.location_city_outlined,
              ),

              const SizedBox(height: 8),

              const Text(
                'Payment Method',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: selectedPayment,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.payment_outlined,
                    color: pink,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: ['COD', 'Cash on Delivery', 'Card', 'Online']
                    .map((method) => DropdownMenuItem(
                  value: method,
                  child: Text(method),
                ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedPayment = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 22),

              const Text(
                'Order Status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.local_shipping_outlined,
                    color: pink,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: statuses
                    .map((status) => DropdownMenuItem(
                  value: status,
                  child: Text(status),
                ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : const Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
