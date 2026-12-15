// lib/screens/products/products_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;
    final cols = width >= 1100 ? 4 : (width >= 700 ? 3 : 2);

    return Scaffold(
      drawer: !isDesktop ? buildBoutiqueDrawer(context) : null,
      bottomNavigationBar: buildBoutiqueBottomNav(context, 1), // ✅ Show on all screens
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
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 40 : 16,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Shop Collections',
                                style: GoogleFonts.fredoka(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepPurple,
                                ),
                              ),
                              Text(
                                '${store.filteredProducts.length} items',
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.royalPurple,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Category Filter Chips
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              'All',
                              'Toys',
                              'Food',
                              'Baby Boy',
                              'Baby Girl',
                              'Newborn',
                              'Accessories',
                            ].map((c) {
                              final active = store.selectedCategory == c;
                              return ChoiceChip(
                                label: Text(c),
                                selected: active,
                                selectedColor: AppColors.royalPurple,
                                backgroundColor: AppColors.babyPink,
                                side: BorderSide(
                                  color: active
                                      ? AppColors.royalPurple
                                      : AppColors.borderPink,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                labelStyle: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w800,
                                  color: active
                                      ? AppColors.white
                                      : AppColors.deepPurple,
                                ),
                                onSelected: (_) {
                                  store.setCategory(c);
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 24),

                          // Products Grid
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: store.filteredProducts.length,
                            gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 16,
                              childAspectRatio: width >= 700 ? 0.74 : 0.68,
                            ),
                            itemBuilder: (_, idx) => BoutiqueProductCard(
                              product: store.filteredProducts[idx],
                            ),
                          ),
                          const SizedBox(height: 24),
                          const BoutiqueFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}