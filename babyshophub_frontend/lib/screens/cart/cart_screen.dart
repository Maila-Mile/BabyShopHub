
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/order_model.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../checkout/checkout_screen.dart';
import '../orders/order_history_screen.dart';
import '../products/products_screen.dart';
import '../tracking/tracking_order_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController =
      TextEditingController();

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _cityController =
      TextEditingController(text: 'Karachi');

  @override
  void dispose() {
    _promoController.dispose();
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  String _pkr(int v) =>
      'PKR ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  List<OrderItem> _mapCartToOrderItems(BoutiqueStore store) {
    return store.cartItems.map((item) {
      final unitPrice = item.quantity > 0
          ? item.totalPkr / item.quantity
          : item.totalPkr;

      return OrderItem(
        productId: item.product.id.toString(),
        productName: '${item.product.name} (${item.size})',
        unitPrice: _toDouble(unitPrice),
        quantity: item.quantity,
        imageUrl: item.product.imageUrl,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return BoutiquePageShell(
      currentRoute: 'CART',
      bottomNavIndex: 3,
      headerHeight: width >= 960 ? 92 : 82,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 36),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 44 : 16,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: store.cartItems.isEmpty
                  ? const _EmptyBagCard()
                  : isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _buildCartList(store),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 4,
                              child: _buildSummaryCard(context, store),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _buildCartList(store),
                            const SizedBox(height: 20),
                            _buildSummaryCard(context, store),
                          ],
                        ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCartList(BoutiqueStore store) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.babyPink,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: AppColors.royalPurple,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Shopping Bag (${store.cartCount})',
                style: GoogleFonts.fredoka(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepPurple,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const OrderHistoryScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.history_rounded, size: 18),
              label: const Text('Orders'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: store.cartItems.length,
          separatorBuilder: (_, index) =>
              const SizedBox(height: 12),
          itemBuilder: (_, idx) {
            final item = store.cartItems[idx];

            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderPink),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepPurple.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BoutiquePhoto(
                    url: item.product.imageUrl,
                    height: 90,
                    width: 90,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.babyPink,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Size: ${item.size}',
                            style: GoogleFonts.nunito(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.royalPurple,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _pkr(item.totalPkr),
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.royalPurple,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () => store.removeCartItem(idx),
                        icon: const Icon(Icons.delete_outline_rounded),
                        color: AppColors.textMuted,
                        iconSize: 20,
                        tooltip: 'Remove',
                      ),
                      const SizedBox(height: 4),
                      _QuantityStepper(
                        quantity: item.quantity,
                        onMinus: () => store.updateQuantity(idx, -1),
                        onPlus: () => store.updateQuantity(idx, 1),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    BoutiqueStore store,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.babyPink,
            AppColors.lavender,
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.9),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.royalPurple,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Order Summary',
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoController,
                  decoration: const InputDecoration(
                    hintText: 'Promo code (BABY10)',
                    isDense: true,
                    prefixIcon: Icon(
                      Icons.local_offer_outlined,
                      size: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final ok = store.applyPromoCode(
                    _promoController.text,
                  );

                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor: AppColors.deepPurple,
                        content: Text(
                          ok
                              ? '10% promo discount applied!'
                              : 'Try code BABY10',
                          style: GoogleFonts.nunito(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                ),
                child: const Text('Apply'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Parent Name',
              isDense: true,
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _cityController,
            decoration: const InputDecoration(
              labelText: 'City (Pakistan)',
              isDense: true,
              prefixIcon: Icon(
                Icons.location_on_outlined,
                size: 18,
              ),
            ),
          ),
          const Divider(
            height: 24,
            color: AppColors.white,
          ),
          _row('Subtotal', _pkr(store.cartSubtotalPkr)),
          if (store.discountAmountPkr > 0)
            _row(
              'Discount',
              '- ${_pkr(store.discountAmountPkr)}',
            ),
          _row(
            'Delivery',
            store.shippingFeePkr == 0
                ? 'FREE'
                : _pkr(store.shippingFeePkr),
          ),
          const SizedBox(height: 8),
          _row(
            'Total',
            _pkr(store.cartGrandTotalPkr),
            bold: true,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutScreen(
                      items: _mapCartToOrderItems(store),
                      totalAmount: _toDouble(
                        store.cartGrandTotalPkr,
                      ),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepPurple,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(
                Icons.shopping_cart_checkout_rounded,
                size: 18,
              ),
              label: const Text('Proceed to Checkout'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                final placed = store.placeOrder(
                  city: _cityController.text,
                  customerName: _nameController.text,
                );

                if (placed != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TrackingOrderScreen(),
                    ),
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.deepPurple,
                side: const BorderSide(
                  color: AppColors.deepPurple,
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
              ),
              label: const Text('Place Boutique Order'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String val, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.nunito(
              fontWeight: bold
                  ? FontWeight.w900
                  : FontWeight.w700,
              fontSize: bold ? 16 : 14,
              color: AppColors.deepPurple,
            ),
          ),
          Text(
            val,
            style: GoogleFonts.nunito(
              fontWeight: bold
                  ? FontWeight.w900
                  : FontWeight.w700,
              fontSize: bold ? 16 : 14,
              color: AppColors.royalPurple,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QuantityStepper({
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.babyPink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onMinus,
            borderRadius: BorderRadius.circular(16),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.remove_rounded,
                size: 16,
                color: AppColors.royalPurple,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$quantity',
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.deepPurple,
              ),
            ),
          ),
          InkWell(
            onTap: onPlus,
            borderRadius: BorderRadius.circular(16),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.add_rounded,
                size: 16,
                color: AppColors.royalPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBagCard extends StatelessWidget {
  const _EmptyBagCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderPink),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.babyPink,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 34,
              color: AppColors.royalPurple,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your Boutique Bag is Empty ♡',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.deepPurple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Browse our soft-cotton collections and add a little something.',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProductsScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
            ),
            label: const Text('Explore Boutique Items'),
          ),
        ],
      ),
    );
  }
}
