// lib/screens/products/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/boutique_models.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../cart/cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final BoutiqueProduct product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedSize;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.isNotEmpty
        ? widget.product.sizes.first
        : 'Standard';
  }

  String _pkr(int v) =>
      'PKR ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final p = widget.product;
    final wishlisted = store.isWishlisted(p.id);
    final isWide = MediaQuery.sizeOf(context).width >= 860;
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Scaffold(
      drawer: !isDesktop ? buildBoutiqueDrawer(context) : null,
      bottomNavigationBar: buildBoutiqueBottomNav(context, 1),
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Column(
          children: [
            const BoutiqueHeaderBar(currentRoute: 'SHOP'),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.softWhite,
                      Color(0xFFFDF0F8),
                      Color(0xFFF6EEFF),
                    ],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 44 : 16,
                          vertical: 24,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1120),
                            child: Container(
                              padding: EdgeInsets.all(isWide ? 28 : 18),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: AppColors.borderPink),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.royalPurple
                                        .withValues(alpha: 0.12),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: isWide
                                  ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: BoutiquePhoto(
                                      url: p.imageUrl,
                                      height: 380,
                                      borderRadius:
                                      BorderRadius.circular(24),
                                    ),
                                  ),
                                  const SizedBox(width: 28),
                                  Expanded(
                                    child: _buildDetailsColumn(
                                      context,
                                      store,
                                      p,
                                      wishlisted,
                                    ),
                                  ),
                                ],
                              )
                                  : Column(
                                children: [
                                  BoutiquePhoto(
                                    url: p.imageUrl,
                                    height: 290,
                                    width: double.infinity,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  const SizedBox(height: 20),
                                  _buildDetailsColumn(
                                    context,
                                    store,
                                    p,
                                    wishlisted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const BoutiqueFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsColumn(
      BuildContext context,
      BoutiqueStore store,
      BoutiqueProduct p,
      bool wishlisted,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.babyPink,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                p.category,
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepPurple,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.star_rounded, color: AppColors.starGold, size: 18),
            const SizedBox(width: 4),
            Text(
              '${p.rating} (${p.reviews} reviews)',
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          p.name,
          style: GoogleFonts.fredoka(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.deepPurple,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              _pkr(p.currentPricePkr),
              style: GoogleFonts.nunito(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.royalPurple,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _pkr(p.originalPricePkr),
              style: GoogleFonts.nunito(
                fontSize: 15,
                decoration: TextDecoration.lineThrough,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          p.description,
          style: GoogleFonts.nunito(
            fontSize: 14.5,
            height: 1.55,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Select Size',
          style: GoogleFonts.fredoka(
            fontSize: 16,
            color: AppColors.deepPurple,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: p.sizes.map((sz) {
            final selected = _selectedSize == sz;
            return ChoiceChip(
              label: Text(sz),
              selected: selected,
              selectedColor: AppColors.royalPurple,
              backgroundColor: AppColors.babyPink,
              labelStyle: GoogleFonts.nunito(
                fontWeight: FontWeight.w800,
                color: selected ? AppColors.white : AppColors.deepPurple,
              ),
              onSelected: (_) => setState(() => _selectedSize = sz),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              'Quantity:',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                color: AppColors.deepPurple,
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: () =>
                  setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
              icon: const Icon(Icons.remove_circle_outline_rounded),
              color: AppColors.royalPurple,
            ),
            Text(
              '$_quantity',
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.deepPurple,
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _quantity++),
              icon: const Icon(Icons.add_circle_outline_rounded),
              color: AppColors.royalPurple,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  store.addToCart(p, size: _selectedSize, quantity: _quantity);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: AppColors.deepPurple,
                      content: Text(
                        'Added $_quantity × ${p.name} ($_selectedSize) to cart',
                        style: GoogleFonts.nunito(color: AppColors.white),
                      ),
                      action: SnackBarAction(
                        label: 'View Cart',
                        textColor: AppColors.bubblegumPink,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        ),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.shopping_bag_rounded),
                label: const Text('Add to Bag'),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.babyPink,
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                onPressed: () => store.toggleWishlist(p.id),
                icon: Icon(
                  wishlisted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: AppColors.royalPurple,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}