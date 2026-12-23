// lib/widgets/boutique_chrome.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_colors.dart';
import '../services/boutique_store.dart';

const double kBoutiqueDesktopBreakpoint = 960;

// --------------------------------------------------
// PRICE FORMATTER
// --------------------------------------------------

String formatPkr(num amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();

  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }

  final sign = rounded < 0 ? '-' : '';
  return 'PKR $sign$buffer';
}

// --------------------------------------------------
// NAVIGATION
// --------------------------------------------------

void navigateBoutiqueRoute(
    BuildContext context,
    String route, {
      bool replace = false,
    }) {
  final nav = Navigator.of(context);
  final currentName = ModalRoute.of(context)?.settings.name;

  if (currentName == route) return;

  try {
    if (route == '/') {
      nav.pushNamedAndRemoveUntil('/', (r) => false);
    } else if (replace) {
      nav.pushReplacementNamed(route);
    } else {
      nav.pushNamed(route);
    }
  } catch (e) {
    debugPrint('Boutique navigation failed for "$route": $e');

    final messenger = ScaffoldMessenger.maybeOf(context);

    messenger?.showSnackBar(
      SnackBar(
        content: Text('Route "$route" is not registered in MaterialApp.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// --------------------------------------------------
// LOGO
// --------------------------------------------------

class BoutiqueLogoBadge extends StatelessWidget {
  final double height;
  final bool showWordmark;

  const BoutiqueLogoBadge({
    super.key,
    this.height = 46,
    this.showWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo.png',
          height: height,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(
            Icons.child_friendly_rounded,
            size: height * 0.72,
            color: const Color(0xFF4A2574),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color(0xFF4A2574),
                    Color(0xFFFF4D8D),
                    Color(0xFF7B4CC4),
                  ],
                ).createShader(bounds),
                child: Text(
                  'BabyShopHub',
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.fredoka(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// --------------------------------------------------
// HEADER BAR
// --------------------------------------------------

class BoutiqueHeaderBar extends StatelessWidget {
  final String currentRoute;

  const BoutiqueHeaderBar({
    super.key,
    required this.currentRoute,
  });

  static const List<(String, String, String, IconData)> _desktopNavItems = [
    ('HOME', 'Home', '/', Icons.home_rounded),
    ('PRODUCTS', 'Shop', '/products', Icons.grid_view_rounded),
    ('TRACK', 'Track', '/track', Icons.local_shipping_outlined),
  ];

  bool _matchesCurrent(String routeKey, String route) {
    final normalized = currentRoute.trim().toUpperCase();

    return normalized == routeKey ||
        normalized == route.toUpperCase() ||
        (routeKey == 'PRODUCTS' && normalized == 'SHOP');
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= kBoutiqueDesktopBreakpoint;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 28 : 12,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFEBD9F7),
            Color(0xFFFDF8FC),
            Color(0xFFEAF4FF),
            Color(0xFFF8E1F2),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE8C8E6),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            _CircleHeaderButton(
              icon: Icons.menu_rounded,
              tooltip: 'Menu',
              onTap: () => Scaffold.maybeOf(context)?.openDrawer(),
            ),
            const SizedBox(width: 8),
          ],

          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              if (!_matchesCurrent('HOME', '/')) {
                navigateBoutiqueRoute(context, '/', replace: true);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 2,
              ),
              child: BoutiqueLogoBadge(
                height: isDesktop ? 46 : 40,
                showWordmark: true,
              ),
            ),
          ),

          const Spacer(),

          if (isDesktop) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: _desktopNavItems.map((item) {
                final (routeKey, label, route, icon) = item;
                final isActive = _matchesCurrent(routeKey, route);

                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _DesktopNavPill(
                    label: label,
                    icon: icon,
                    isActive: isActive,
                    onTap: () {
                      if (!isActive) {
                        navigateBoutiqueRoute(
                          context,
                          route,
                          replace: true,
                        );
                      }
                    },
                  ),
                );
              }).toList(),
            ),

            const SizedBox(width: 6),

            _CircleHeaderButton(
              icon: Icons.person_outline_rounded,
              tooltip: 'Profile',
              isActive: _matchesCurrent('PROFILE', '/profile'),
              onTap: () {
                if (!_matchesCurrent('PROFILE', '/profile')) {
                  navigateBoutiqueRoute(
                    context,
                    '/profile',
                    replace: true,
                  );
                }
              },
            ),

            const SizedBox(width: 8),
          ],

          _BadgeCircleButton(
            icon: Icons.favorite_border_rounded,
            tooltip: 'Wishlist',
            count: store.wishlistCount,
            onTap: () => navigateBoutiqueRoute(context, '/wishlist'),
          ),

          const SizedBox(width: 8),

          _BadgeCircleButton(
            icon: Icons.shopping_bag_outlined,
            tooltip: 'Cart',
            count: store.cartCount,
            onTap: () => navigateBoutiqueRoute(context, '/cart'),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// DESKTOP NAVIGATION PILL
// --------------------------------------------------

class _DesktopNavPill extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _DesktopNavPill({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_DesktopNavPill> createState() => _DesktopNavPillState();
}

class _DesktopNavPillState extends State<_DesktopNavPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.isActive || _hovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: widget.isActive
              ? const Color(0xFFF9B8D5)
              : _hovered
              ? Colors.white.withValues(alpha: 0.85)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: widget.isActive
                ? const Color(0xFFEE8BB8)
                : _hovered
                ? const Color(0xFFE7C7E6)
                : Colors.transparent,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.icon,
                  size: 18,
                  color: widget.isActive
                      ? const Color(0xFFFF3B7F)
                      : const Color(0xFF3E1E68),
                ),
                const SizedBox(width: 6),
                Text(
                  widget.label,
                  style: GoogleFonts.nunito(
                    fontSize: 13.5,
                    fontWeight:
                    highlighted ? FontWeight.w900 : FontWeight.w700,
                    color: widget.isActive
                        ? const Color(0xFF6B1D4A)
                        : const Color(0xFF3E1E68),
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

// --------------------------------------------------
// CIRCLE HEADER BUTTON
// --------------------------------------------------

class _CircleHeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final VoidCallback onTap;

  const _CircleHeaderButton({
    required this.icon,
    required this.tooltip,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive ? const Color(0xFFF9B8D5) : Colors.white,
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive
                    ? const Color(0xFFEE8BB8)
                    : const Color(0xFFEDD6EC),
              ),
            ),
            child: Icon(
              icon,
              color: isActive
                  ? const Color(0xFFFF3B7F)
                  : const Color(0xFF3E1E68),
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// BADGE CIRCLE BUTTON
// --------------------------------------------------

class _BadgeCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final int count;
  final VoidCallback onTap;

  const _BadgeCircleButton({
    required this.icon,
    required this.tooltip,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _CircleHeaderButton(
          icon: icon,
          tooltip: tooltip,
          onTap: onTap,
        ),

        if (count > 0)
          Positioned(
            top: -3,
            right: -2,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 1,
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4D79),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// --------------------------------------------------
// DRAWER
// --------------------------------------------------

Drawer buildBoutiqueDrawer(BuildContext context) {
  final items = [
    (Icons.home_rounded, 'Home', '/'),
    (Icons.grid_view_rounded, 'Shop', '/products'),
    (Icons.favorite_border_rounded, 'Wishlist', '/wishlist'),
    (Icons.shopping_bag_outlined, 'Cart', '/cart'),
    (Icons.local_shipping_outlined, 'Track Order', '/track'),
    (Icons.person_outline_rounded, 'Profile', '/profile'),
  ];

  return Drawer(
    backgroundColor: const Color(0xFFFDF7FC),
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 12,
        ),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 10,
            ),
            child: BoutiqueLogoBadge(
              height: 44,
              showWordmark: true,
            ),
          ),

          const Divider(color: Color(0xFFEAD2EA)),

          ...items.map((item) {
            final (icon, label, route) = item;

            return ListTile(
              leading: Icon(
                icon,
                color: const Color(0xFFFF3B7F),
              ),
              title: Text(
                label,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF3E1E68),
                ),
              ),
              trailing: const Icon(
                Icons.favorite_border_rounded,
                size: 16,
                color: Color(0xFFE59EC1),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onTap: () {
                Navigator.pop(context);
                navigateBoutiqueRoute(context, route);
              },
            );
          }),
        ],
      ),
    ),
  );
}

// --------------------------------------------------
// BOTTOM NAVIGATION
// --------------------------------------------------

Widget buildBoutiqueBottomNav(
    BuildContext context,
    int currentIndex,
    ) {
  const items = [
    (Icons.home_rounded, 'Home', '/'),
    (Icons.grid_view_rounded, 'Shop', '/products'),
    (Icons.local_shipping_outlined, 'Track', '/track'),
    (Icons.person_outline_rounded, 'Profile', '/profile'),
  ];

  return Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFFF6E3F4),
          Color(0xFFFDF7FC),
          Color(0xFFEAF3FF),
        ],
      ),
      border: Border(
        top: BorderSide(color: Color(0xFFEAD2EA)),
      ),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 6,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final (icon, label, route) = items[index];
            final active = index == currentIndex;

            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                if (!active) {
                  navigateBoutiqueRoute(
                    context,
                    route,
                    replace: true,
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFFF9B8D5)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color: active
                            ? const Color(0xFFFF3B7F)
                            : const Color(0xFF3E1E68),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight:
                        active ? FontWeight.w800 : FontWeight.w600,
                        color: const Color(0xFF3E1E68),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    ),
  );
}

// --------------------------------------------------
// PAGE SHELL - WITHOUT FOOTER
// --------------------------------------------------

class BoutiquePageShell extends StatelessWidget {
  final String currentRoute;
  final int bottomNavIndex;
  final double? headerHeight;
  final Widget child;

  const BoutiquePageShell({
    super.key,
    required this.currentRoute,
    required this.child,
    this.bottomNavIndex = 0,
    this.headerHeight,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= kBoutiqueDesktopBreakpoint;

    return Scaffold(
      drawer: isDesktop ? null : buildBoutiqueDrawer(context),

      bottomNavigationBar: isDesktop
          ? null
          : buildBoutiqueBottomNav(context, bottomNavIndex),

      backgroundColor: AppColors.softWhite,

      body: SafeArea(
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
          child: Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: headerHeight ?? 0,
                ),
                child: BoutiqueHeaderBar(
                  currentRoute: currentRoute,
                ),
              ),

              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PRODUCT / BANNER PHOTO
// --------------------------------------------------

class BoutiquePhoto extends StatelessWidget {
  final String? url;
  final String? source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const BoutiquePhoto({
    super.key,
    this.url,
    this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedSource =
    (url != null && url!.isNotEmpty) ? url! : (source ?? '');

    Widget fallback() => Container(
      width: width,
      height: height,
      color: const Color(0xFFFDF3F8),
      alignment: Alignment.center,
      child: const Icon(
        Icons.checkroom_rounded,
        size: 36,
        color: Color(0xFF8C5AA8),
      ),
    );

    Widget image;

    if (resolvedSource.isEmpty) {
      image = fallback();
    } else if (resolvedSource.startsWith('http')) {
      image = Image.network(
        resolvedSource,
        width: width,
        height: height,
        fit: fit,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (_, __, ___) => fallback(),
      );
    } else {
      image = Image.asset(
        resolvedSource,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }

    return image;
  }
}

// --------------------------------------------------
// PRODUCT CARD
// --------------------------------------------------

class BoutiqueProductCard extends StatelessWidget {
  final dynamic product;
  final bool? isWishlisted;
  final VoidCallback? onTap;
  final VoidCallback? onToggleWishlist;
  final VoidCallback? onAddToCart;

  const BoutiqueProductCard({
    super.key,
    required this.product,
    this.isWishlisted,
    this.onTap,
    this.onToggleWishlist,
    this.onAddToCart,
  });

  num _extractPrice() {
    try {
      final value = product.currentPricePkr;
      if (value is num) return value;
    } catch (_) {}

    try {
      final value = product.pricePkr;
      if (value is num) return value;
    } catch (_) {}

    try {
      final value = product.price;
      if (value is num) return value;
    } catch (_) {}

    return 0;
  }

  String _extractImage() {
    try {
      final value = product.imageUrl;
      if (value is String && value.isNotEmpty) return value;
    } catch (_) {}

    try {
      final value = product.image;
      if (value is String && value.isNotEmpty) return value;
    } catch (_) {}

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);

    final imagePath = _extractImage();
    final price = _extractPrice();
    final name = '${product.name}';
    final category = '${product.category}';

    final wishlisted =
        isWishlisted ?? store.isWishlisted(product.id);

    void handleTap() {
      if (onTap != null) {
        onTap!();
        return;
      }

      navigateBoutiqueRoute(context, '/products');
    }

    void handleToggleWishlist() {
      if (onToggleWishlist != null) {
        onToggleWishlist!();
        return;
      }

      store.toggleWishlist(product.id);
    }

    void handleAddToCart() {
      if (onAddToCart != null) {
        onAddToCart!();
        return;
      }

      String defaultSize = '0-3M';

      try {
        final sizes = product.sizes;

        if (sizes is List && sizes.isNotEmpty) {
          defaultSize = '${sizes.first}';
        }
      } catch (_) {}

      store.addToCart(product, size: defaultSize);
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: handleTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFEDD6EC),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: BoutiquePhoto(
                        url: imagePath,
                        fit: BoxFit.cover,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                    ),

                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.94),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: handleToggleWishlist,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              wishlisted
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: const Color(0xFFFF3B7F),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF8C5AA8),
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3E1E68),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatPkr(price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF3E1E68),
                            ),
                          ),
                        ),

                        const SizedBox(width: 6),

                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: handleAddToCart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF3B7F),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Add',
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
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
            ],
          ),
        ),
      ),
    );
  }
}