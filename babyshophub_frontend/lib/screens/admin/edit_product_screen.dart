
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditProductScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _imageUrlController;

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameController = TextEditingController(text: product['name']?.toString() ?? '');
    _brandController = TextEditingController(text: product['brand']?.toString() ?? '');
    _categoryController = TextEditingController(text: product['category']?.toString() ?? '');
    _descriptionController = TextEditingController(text: product['description']?.toString() ?? '');
    _priceController = TextEditingController(text: product['price']?.toString() ?? '');
    _stockController = TextEditingController(text: product['stock']?.toString() ?? '');
    _imageUrlController = TextEditingController(text: product['imageUrl']?.toString() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final id = widget.product['id']?.toString();

      if (id == null || id.isEmpty) {
        throw Exception('Product ID is missing.');
      }

      await ApiService.updateProduct(
        id: id,
        name: _nameController.text.trim(),
        brand: _brandController.text.trim(),
        category: _categoryController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        stock: int.parse(_stockController.text.trim()),
        imageUrl: _imageUrlController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully!')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (label == 'Price' &&
              (double.tryParse(value) == null ||
                  double.parse(value) <= 0)) {
            return 'Enter a valid price';
          }

          if (label == 'Stock' &&
              (int.tryParse(value) == null ||
                  int.parse(value) < 0)) {
            return 'Enter a valid stock quantity';
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        title: const Text('Edit Product'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field('Product Name', _nameController),
              _field('Brand', _brandController),
              _field('Category', _categoryController),
              _field('Description', _descriptionController, maxLines: 3),
              _field(
                'Price',
                _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              _field(
                'Stock',
                _stockController,
                keyboardType: TextInputType.number,
              ),
              _field('Image URL', _imageUrlController),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _updateProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE85D9E),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _loading ? 'Updating...' : 'Update Product',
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
