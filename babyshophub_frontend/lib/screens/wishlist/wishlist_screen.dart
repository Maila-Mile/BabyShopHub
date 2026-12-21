
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../products/products_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final items = store.wishlistProducts;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final cols = width >= 1120 ? 4 : (width >= 700 ? 3 : 2);
    final horizontalPad = isWide ? 32.0 : 16.0;

    return BoutiquePageShell(
      currentRoute: 'WISHLIST',
      bottomNavIndex: 1,
      headerHeight: width >= 960 ? 92 : 82,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 28),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: items.isEmpty
                  ? Column(
                children: [
                  const SizedBox(height: 24),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 480),
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: AppColors.borderPink,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.royalPurple.withValues(
                            alpha: 0.10,
                          ),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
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
                            Icons.favorite_border_rounded,
                            color: AppColors.royalPurple,
                            size: 34,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'Your wishlist is empty.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepPlum,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Tap the heart on any product to save it here '
                              'for later.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 18),

                        ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProductsScreen(),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.royalPurple,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          icon: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                          ),
                          label: const Text('Explore Boutique'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 18),

                  Text(
                    'Saved for later ♡',
                    style: GoogleFonts.fredoka(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepPlum,
                    ),
                  ),

                  const SizedBox(height: 14),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio:
                      width >= 700 ? 0.72 : 0.66,
                    ),
                    itemBuilder: (_, idx) =>
                        BoutiqueProductCard(product: items[idx]),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
