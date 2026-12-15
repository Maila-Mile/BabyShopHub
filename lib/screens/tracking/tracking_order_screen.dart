// lib/screens/tracking/tracking_order_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/boutique_models.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../products/products_screen.dart';
import '../wishlist/wishlist_screen.dart';
import '../profile/profile_screen.dart';

class TrackingOrderScreen extends StatefulWidget {
  final String? initialOrderId;
  const TrackingOrderScreen({super.key, this.initialOrderId});

  @override
  State<TrackingOrderScreen> createState() => _TrackingOrderScreenState();
}

class _TrackingOrderScreenState extends State<TrackingOrderScreen> {
  late final TextEditingController _ctrl;
  BoutiqueOrder? _result;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialOrderId ?? 'BSH-1042');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _result = ShopScope.read(context).findOrder(_ctrl.text);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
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
              // ── SAME HOME HEADER ──────────────────────────────────────
              _HomeLikeHeader(store: store),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        _TrackingHero(isWide: isWide),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.borderPink),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.royalPurple.withValues(alpha: 0.10),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Track Your Order',
                                style: GoogleFonts.fredoka(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepPlum,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _ctrl,
                                      decoration: InputDecoration(
                                        hintText: 'Order ID (e.g. BSH-1042)',
                                        prefixIcon: const Icon(
                                          Icons.local_shipping_outlined,
                                          color: AppColors.royalPurple,
                                        ),
                                        filled: true,
                                        fillColor: AppColors.softPinkBg,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                            color: AppColors.borderPink,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                            color: AppColors.borderPink,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                            color: AppColors.royalPurple,
                                            width: 1.6,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.royalPurple,
                                      foregroundColor: AppColors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _result = store.findOrder(_ctrl.text);
                                      });
                                    },
                                    icon: const Icon(Icons.search_rounded, size: 18),
                                    label: const Text('Track'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (_result != null)
                          _OrderStatusCard(order: _result!)
                        else
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: AppColors.babyPink,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.royalPurple,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'No order found matching "${_ctrl.text}". '
                                        'Try BSH-1042 or place a bag order.',
                                    style: GoogleFonts.nunito(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
      bottomNavigationBar: buildBoutiqueBottomNav(context, 2),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SAME HEADER AS HOME PAGE
// ─────────────────────────────────────────────────────────────────────────────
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
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WishlistScreen()),
            ),
          ),
          const SizedBox(width: 6),
          _TopIcon(
            icon: Icons.shopping_bag_rounded,
            badge: store.cartCount,
            onTap: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  backgroundColor: AppColors.deepPlum,
                  content: Text(
                    'Cart has ${store.cartCount} item${store.cartCount == 1 ? '' : 's'}',
                    style: GoogleFonts.nunito(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ));
            },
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

// ─────────────────────────────────────────────────────────────────────────────
// HERO + ORDER CARD (same colors as home)
// ─────────────────────────────────────────────────────────────────────────────
class _TrackingHero extends StatelessWidget {
  final bool isWide;
  const _TrackingHero({required this.isWide});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.babyPink, AppColors.softLavender],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalPurple.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.bubblegumPink, width: 1.5),
            ),
            child: const Icon(
              Icons.local_shipping_rounded,
              color: AppColors.royalPurple,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Where is my parcel?',
                  style: GoogleFonts.fredoka(
                    fontSize: isWide ? 24 : 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepPlum,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter your order ID and we will show the latest '
                      'delivery status for your little one’s parcel.',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderStatusCard extends StatelessWidget {
  final BoutiqueOrder order;
  const _OrderStatusCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final steps = const ['Placed', 'Packed', 'Shipped', 'Delivered'];
    final lowered = order.status.toLowerCase();
    int activeIndex = 0;
    if (lowered.contains('pack')) {
      activeIndex = 1;
    } else if (lowered.contains('ship')) {
      activeIndex = 2;
    } else if (lowered.contains('deliver') || lowered.contains('complete')) {
      activeIndex = 3;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalPurple.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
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
                  color: AppColors.babyPink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.royalPurple,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Order ${order.orderId} — ${order.status}',
                  style: GoogleFonts.fredoka(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepPlum,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'City: ${order.city} • Items: ${order.itemCount} • '
                'Total: ${formatPkr(order.totalPkr)}',
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: List.generate(steps.length * 2 - 1, (i) {
              if (i.isOdd) {
                final stepIndex = i ~/ 2;
                final done = stepIndex < activeIndex;
                return Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: done
                          ? AppColors.royalPurple
                          : AppColors.borderPink,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                );
              }
              final stepIndex = i ~/ 2;
              final done = stepIndex <= activeIndex;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done
                          ? AppColors.royalPurple
                          : AppColors.babyPink,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done
                            ? AppColors.royalPurple
                            : AppColors.borderPink,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      done ? Icons.check_rounded : Icons.circle,
                      size: 14,
                      color: done
                          ? AppColors.white
                          : AppColors.royalPurple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 60,
                    child: Text(
                      steps[stepIndex],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 10.5,
                        fontWeight:
                        done ? FontWeight.w900 : FontWeight.w700,
                        color: done
                            ? AppColors.deepPlum
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SIMPLE BRIGHT FOOTER (replaces dark purple BoutiqueFooter)
// ─────────────────────────────────────────────────────────────────────────────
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