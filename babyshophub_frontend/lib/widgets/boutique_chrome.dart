// lib/widgets/boutique_chrome.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../models/boutique_models.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/products/product_detail_screen.dart';
import '../screens/products/products_screen.dart';
import '../screens/tracking/tracking_order_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';
import '../services/boutique_store.dart';

// ─── Currency formatter ────────────────────────────────────────────────
String formatPkr(int amount) {
  final str = amount.toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    buf.write(str[i]);
    final rem = str.length - 1 - i;
    if (rem > 0 && rem % 3 == 0) buf.write(',');
  }
  return 'PKR $buf';
}

// ─── Network photo with loader + fallback ──────────────────────────────
class BoutiquePhoto extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const BoutiquePhoto({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final img = Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          width: width,
          height: height,
          color: AppColors.blushSurface,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.royalPurple,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: AppColors.babyPink,
        alignment: Alignment.center,
        child: const Icon(
          Icons.child_care_rounded,
          color: AppColors.royalPurple,
          size: 36,
        ),
      ),
    );
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}

// ─── Simple centred heading ────────────────────────────────────────────
class BoutiqueSectionHeading extends StatelessWidget {
  final String title;
  const BoutiqueSectionHeading({super.key, required this.title});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite, size: 15, color: AppColors.darkPink),
            const SizedBox(width: 10),
            Text(
              title,
              style: GoogleFonts.fredoka(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.favorite, size: 15, color: AppColors.darkPink),
          ],
        ),
      ],
    );
  }
}

// ─── Flat, bright header — matches Home page ───────────────────────────
class BoutiqueHeaderBar extends StatelessWidget {
  final String currentRoute;
  const BoutiqueHeaderBar({super.key, this.currentRoute = 'HOME'});

  void _go(BuildContext context, String route, Widget page) {
    if (currentRoute == route) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Container(
      color: AppColors.cloudWhite,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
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
                child: InkWell(
                  onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (_) => false,
                  ),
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
              ),
              if (isDesktop) ...[
                _HeaderLink(
                  label: 'HOME',
                  active: currentRoute == 'HOME',
                  onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (_) => false,
                  ),
                ),
                _HeaderLink(
                  label: 'SHOP',
                  active: currentRoute == 'SHOP',
                  onTap: () => _go(context, 'SHOP', const ProductsScreen()),
                ),
                _HeaderLink(
                  label: 'TRACKING',
                  active: currentRoute == 'TRACKING',
                  onTap: () =>
                      _go(context, 'TRACKING', const TrackingOrderScreen()),
                ),
                const SizedBox(width: 10),
              ],
              _HeaderIconBtn(
                icon: Icons.favorite_border_rounded,
                badge: store.wishlistCount,
                onTap: () => _go(context, 'WISHLIST', const WishlistScreen()),
              ),
              const SizedBox(width: 6),
              _HeaderIconBtn(
                icon: Icons.shopping_bag_rounded,
                badge: store.cartCount,
                onTap: () => _go(context, 'CART', const CartScreen()),
              ),
              const SizedBox(width: 6),
              _HeaderIconBtn(
                icon: Icons.person_rounded,
                badge: 0,
                onTap: () => _go(context, 'PROFILE', const ProfileScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderLink extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _HeaderLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: active ? AppColors.white : AppColors.deepPlum,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: active
                  ? AppColors.royalPurple.withValues(alpha: 0.6)
                  : Colors.transparent,
              width: 1.2,
            ),
          ),
          backgroundColor:
          active ? AppColors.royalPurple : Colors.transparent,
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            fontWeight: active ? FontWeight.w900 : FontWeight.w800,
            fontSize: 12.5,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}

class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  final int badge;
  final VoidCallback onTap;
  const _HeaderIconBtn({
    required this.icon,
    required this.badge,
    required this.onTap,
  });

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
                  padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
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

// ─── Drawer ─────────────────────────────────────────────────────────────
Widget buildBoutiqueDrawer(BuildContext context) {
  return Drawer(
    backgroundColor: AppColors.cloudWhite,
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'BABYSHOPHUB',
            style: GoogleFonts.fredoka(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.deepPlum,
            ),
          ),
          const Divider(height: 24),
          ListTile(
            leading:
            const Icon(Icons.home_outlined, color: AppColors.royalPurple),
            title: const Text('Home'),
            onTap: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (_) => false,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined,
                color: AppColors.royalPurple),
            title: const Text('Shop'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_shipping_outlined,
                color: AppColors.royalPurple),
            title: const Text('Tracking Order'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TrackingOrderScreen()),
              );
            },
          ),
          const Divider(height: 24),
          ListTile(
            leading: const Icon(Icons.favorite_border_rounded,
                color: AppColors.darkPink),
            title: const Text('Wishlist'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined,
                color: AppColors.darkPink),
            title: const Text('Cart'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline_rounded,
                color: AppColors.darkPink),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
    ),
  );
}

// ─── Bottom navigation — 4 tabs: Home / Shop / Track / Profile ─────────
Widget buildBoutiqueBottomNav(BuildContext context, int activeIndex) {
  const destinationCount = 4;
  final safeIndex = activeIndex.clamp(0, destinationCount - 1);

  return NavigationBar(
    selectedIndex: safeIndex,
    backgroundColor: AppColors.white,
    indicatorColor: AppColors.royalPurple.withValues(alpha: 0.15),
    onDestinationSelected: (idx) {
      if (idx == safeIndex) return;
      if (idx == 0) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
              (_) => false,
        );
      } else if (idx == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductsScreen()),
        );
      } else if (idx == 2) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TrackingOrderScreen()),
        );
      } else if (idx == 3) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        );
      }
    },
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined, color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.home_rounded, color: AppColors.deepPlum),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.grid_view_outlined, color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.grid_view_rounded, color: AppColors.deepPlum),
        label: 'Shop',
      ),
      NavigationDestination(
        icon: Icon(Icons.local_shipping_outlined,
            color: AppColors.textSecondary),
        selectedIcon:
        Icon(Icons.local_shipping_rounded, color: AppColors.deepPlum),
        label: 'Track',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline_rounded,
            color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.person_rounded, color: AppColors.deepPlum),
        label: 'Profile',
      ),
    ],
  );
}

// ─── Product card ──────────────────────────────────────────────────────
class BoutiqueProductCard extends StatefulWidget {
  final BoutiqueProduct product;
  const BoutiqueProductCard({super.key, required this.product});
  @override
  State<BoutiqueProductCard> createState() => _BoutiqueProductCardState();
}

class _BoutiqueProductCardState extends State<BoutiqueProductCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final wishlisted = store.isWishlisted(widget.product.id);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()
          ..translateByDouble(0.0, _hovered ? -8.0 : 0.0, 0.0, 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.royalPurple
                  .withValues(alpha: _hovered ? 0.25 : 0.10),
              blurRadius: _hovered ? 30 : 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: _hovered ? 0.85 : 0.65),
                AppColors.softLavender
                    .withValues(alpha: _hovered ? 0.7 : 0.5),
                AppColors.babyPink.withValues(alpha: _hovered ? 0.6 : 0.4),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.2,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: widget.product),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BoutiquePhoto(url: widget.product.imageUrl),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                            AppColors.royalPurple.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '-${widget.product.discountPercent}%',
                            style: GoogleFonts.nunito(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.8),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () =>
                                store.toggleWishlist(widget.product.id),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                wishlisted
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 15,
                                color: wishlisted
                                    ? AppColors.darkPink
                                    : AppColors.deepPlum,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepPlum,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            formatPkr(widget.product.currentPricePkr),
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: AppColors.royalPurple,
                            ),
                          ),
                          Text(
                            formatPkr(widget.product.originalPricePkr),
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: AppColors.royalPurple,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          store.addToCart(widget.product);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Added ${widget.product.name} to bag'),
                                backgroundColor: AppColors.deepPlum,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(7),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Category card ─────────────────────────────────────────────────────
class BoutiqueCategoryCard extends StatefulWidget {
  final BoutiqueCategory category;
  final VoidCallback onShopTap;
  const BoutiqueCategoryCard({
    super.key,
    required this.category,
    required this.onShopTap,
  });
  @override
  State<BoutiqueCategoryCard> createState() => _BoutiqueCategoryCardState();
}

class _BoutiqueCategoryCardState extends State<BoutiqueCategoryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()
          ..translateByDouble(0.0, _hovered ? -6.0 : 0.0, 0.0, 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.royalPurple
                  .withValues(alpha: _hovered ? 0.2 : 0.08),
              blurRadius: _hovered ? 24 : 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: _hovered ? 0.85 : 0.65),
                AppColors.softLavender
                    .withValues(alpha: _hovered ? 0.7 : 0.5),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.2,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: widget.onShopTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.fredoka(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepPlum,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Shop Now',
                            style: GoogleFonts.nunito(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.royalPurple,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.play_circle_outline_rounded,
                            size: 14,
                            color: AppColors.royalPurple,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: BoutiquePhoto(
                      url: widget.category.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Footer (bright, not purple) ───────────────────────────────────────
class BoutiqueFooter extends StatelessWidget {
  final ValueChanged<String>? onCategoryTap;
  final VoidCallback? onTrackOrderTap;
  const BoutiqueFooter({super.key, this.onCategoryTap, this.onTrackOrderTap});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 820;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderPink),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _brandColumn()),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: _categoriesColumn(context)),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: _customerCareColumn(context)),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: _newsletterColumn(context)),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _brandColumn(),
                    const SizedBox(height: 22),
                    _categoriesColumn(context),
                    const SizedBox(height: 22),
                    _customerCareColumn(context),
                    const SizedBox(height: 22),
                    _newsletterColumn(context),
                  ],
                ),
              const SizedBox(height: 22),
              Divider(color: AppColors.borderPink.withValues(alpha: 0.6)),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(
                    '© 2026 BabyShopHub Boutique. All rights reserved.',
                    style: GoogleFonts.nunito(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _trustChip('Cash on Delivery'),
                      const SizedBox(width: 8),
                      _trustChip('100% Organic Cotton'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brandColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.fredoka(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            children: const [
              TextSpan(
                text: 'BabyShop',
                style: TextStyle(color: AppColors.deepPlum),
              ),
              TextSpan(
                text: 'Hub',
                style: TextStyle(color: AppColors.royalPurple),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Curated luxury outfits, gentle newborn layettes, and dreamy '
              'nursery keepsakes crafted with love for your little ones.',
          style: GoogleFonts.nunito(
            fontSize: 13.5,
            height: 1.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _categoriesColumn(BuildContext context) {
    final cats = const ['Baby Boy', 'Baby Girl', 'Newborn', 'Accessories'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop Collections',
          style: GoogleFonts.fredoka(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.deepPlum,
          ),
        ),
        const SizedBox(height: 10),
        ...cats.map(
              (c) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                if (onCategoryTap != null) {
                  onCategoryTap!(c);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProductsScreen()),
                  );
                }
              },
              child: Text(
                c,
                style: GoogleFonts.nunito(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.royalPurple,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _customerCareColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Care',
          style: GoogleFonts.fredoka(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.deepPlum,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () {
            if (onTrackOrderTap != null) {
              onTrackOrderTap!();
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const TrackingOrderScreen()),
              );
            }
          },
          child: Text(
            'Track Your Order',
            style: GoogleFonts.nunito(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.royalPurple,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '7-Day Easy Exchange',
          style: GoogleFonts.nunito(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Size Guide (0M – 3Y)',
          style: GoogleFonts.nunito(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _newsletterColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Join the Boutique Club',
          style: GoogleFonts.fredoka(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.deepPlum,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Get 15% off your first order plus early access to seasonal baby drops.',
          style: GoogleFonts.nunito(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepPlum,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  hintStyle: GoogleFonts.nunito(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                  filled: true,
                  fillColor: AppColors.softPinkBg,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.borderPink),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.borderPink),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.royalPurple,
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    backgroundColor: AppColors.deepPlum,
                    content: Text(
                      'Welcome to BabyShopHub! Code BABY15 unlocked.',
                      style: GoogleFonts.nunito(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.royalPurple,
                foregroundColor: AppColors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              ),
              child: const Text('Join'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _trustChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.softPinkBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderPink),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.deepPlum,
        ),
      ),
    );
  }
}

// ─── Section heading (eyebrow + title + subtitle) ─────────────────────
class SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  const SectionHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.royalPurple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.royalPurple.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome,
                  size: 14, color: AppColors.royalPurple),
              const SizedBox(width: 6),
              Text(
                eyebrow.toUpperCase(),
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.royalPurple,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.fredoka(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.royalPurple,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.favorite, size: 14, color: AppColors.darkPink),
            const SizedBox(width: 6),
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.royalPurple,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}