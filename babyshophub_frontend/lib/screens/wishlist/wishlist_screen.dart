// lib/screens/wishlist/wishlist_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../products/products_screen.dart';
import '../profile/profile_screen.dart';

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

    return Scaffold(
      drawer: buildBoutiqueDrawer(context),
      backgroundColor: AppColors.cloudWhite,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              _HomeLikeHeader(store: store),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: items.isEmpty
                        ? Column(
                      children: [
                        const SizedBox(height: 24),
                        Container(
                          constraints:
                          const BoxConstraints(maxWidth: 480),
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(28),
                            border:
                            Border.all(color: AppColors.borderPink),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.royalPurple
                                    .withValues(alpha: 0.10),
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
                                    builder: (_) =>
                                    const ProductsScreen(),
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
                        const SizedBox(height: 22),
                        _FooterBar(),
                      ],
                    )
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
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
                          physics:
                          const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            childAspectRatio:
                            width >= 700 ? 0.72 : 0.66,
                          ),
                          itemBuilder: (_, idx) =>
                              BoutiqueProductCard(product: items[idx]),
                        ),
                        const SizedBox(height: 22),
                        _FooterBar(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildBoutiqueBottomNav(context, 1),
    );
  }
}

// Shared header + footer (same code as Tracking page)
class _HomeLikeHeader extends StatelessWidget {
  final BoutiqueStore store;
  const _HomeLikeHeader({required this.store});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cloudWhite,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => InkWell(
              onTap: () => Scaffold.of(ctx).openDrawer(),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderPink),
                ),
                child: const Icon(
                  Icons.menu_rounded,
                  color: AppColors.deepPlum,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'BabyShopHub',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.fredoka(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepPlum,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.favorite_rounded,
                      size: 14,
                      color: AppColors.royalPurple,
                    ),
                  ],
                ),
                Text(
                  'Little Happiness, Big Smiles ♡',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.royalPurple,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _TopIcon(
            icon: Icons.favorite_border_rounded,
            badge: store.wishlistCount,
            onTap: () {},
          ),
          const SizedBox(width: 6),
          _TopIcon(
            icon: Icons.shopping_bag_rounded,
            badge: store.cartCount,
            onTap: () {},
          ),
          const SizedBox(width: 6),
          _TopIcon(
            icon: Icons.person_rounded,
            badge: 0,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopIcon extends StatelessWidget {
  final IconData icon;
  final int badge;
  final VoidCallback onTap;
  const _TopIcon({required this.icon, required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderPink),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.royalPurple.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: AppColors.royalPurple, size: 21),
            ),
            if (badge > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 18),
                  decoration: BoxDecoration(
                    color: AppColors.darkPink,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cloudWhite, width: 1.5),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: AppColors.white,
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

class _FooterBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderPink),
      ),
      child: Column(
        children: [
          Text(
            '© 2026 BabyShopHub Boutique',
            style: GoogleFonts.nunito(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Little Happiness, Big Smiles ♡',
            style: GoogleFonts.nunito(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.royalPurple,
            ),
          ),
        ],
      ),
    );
  }
}