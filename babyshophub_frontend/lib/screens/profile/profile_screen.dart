
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../tracking/tracking_order_screen.dart';
import '../wishlist/wishlist_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final horizontalPad = isWide ? 32.0 : 16.0;

    return BoutiquePageShell(
      currentRoute: 'PROFILE',
      bottomNavIndex: 3,
      headerHeight: width >= 960 ? 92 : 82,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 28),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 18),

                  _ProfileHero(
                    displayName: store.displayName,
                    displayEmail: store.displayEmail,
                    isLoggedIn: store.isLoggedIn,
                  ),

                  const SizedBox(height: 18),

                  if (!store.isLoggedIn)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.royalPurple,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            icon: const Icon(
                              Icons.login_rounded,
                              size: 18,
                            ),
                            label: const Text('Login'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.deepPlum,
                              backgroundColor:
                              AppColors.white.withValues(alpha: 0.9),
                              side: const BorderSide(
                                color: AppColors.borderPink,
                                width: 1.4,
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            icon: const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 18,
                            ),
                            label: const Text('Register'),
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: store.signOut,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepPlum,
                        backgroundColor:
                        AppColors.white.withValues(alpha: 0.9),
                        side: const BorderSide(
                          color: AppColors.borderPink,
                          width: 1.4,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 18,
                      ),
                      label: const Text('Sign Out'),
                    ),

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          value: '${store.wishlistCount}',
                          label: 'Wishlist',
                          icon: Icons.favorite_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          value: '${store.cartCount}',
                          label: 'In Bag',
                          icon: Icons.shopping_bag_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: _StatCard(
                          value: '0',
                          label: 'Orders',
                          icon: Icons.receipt_long_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Quick Actions',
                    style: GoogleFonts.fredoka(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepPlum,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _ActionTile(
                    icon: Icons.local_shipping_rounded,
                    title: 'Track Orders',
                    subtitle: 'See where your parcel is',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TrackingOrderScreen(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  _ActionTile(
                    icon: Icons.favorite_rounded,
                    title: 'My Wishlist',
                    subtitle: 'Products you love',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WishlistScreen(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  _ActionTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    subtitle: 'We reply within a day',
                    onTap: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            margin: const EdgeInsets.all(16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            backgroundColor: AppColors.deepPlum,
                            content: Text(
                              'Reach us at care@babyshophub.pk',
                              style: GoogleFonts.nunito(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                    },
                  ),

                  const SizedBox(height: 26),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  final String displayName;
  final String displayEmail;
  final bool isLoggedIn;

  const _ProfileHero({
    required this.displayName,
    required this.displayEmail,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFDDF0),
            Color(0xFFEBD7FF),
            Color(0xFFE6ECFF),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.9),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalPurple.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.bubblegumPink,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.royalPurple.withValues(alpha: 0.16),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              _initial(displayName),
              style: GoogleFonts.baloo2(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.royalPurple,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            displayName,
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: AppColors.deepPlum,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            displayEmail,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.royalPurple,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderPink),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLoggedIn
                      ? Icons.verified_rounded
                      : Icons.person_outline_rounded,
                  size: 14,
                  color: AppColors.royalPurple,
                ),
                const SizedBox(width: 6),
                Text(
                  isLoggedIn ? 'Logged In' : 'Guest',
                  style: GoogleFonts.nunito(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepPlum,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _initial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.characters.first.toUpperCase();
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderPink),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalPurple.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.blushSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.royalPurple,
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.fredoka(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.deepPlum,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColors.royalPurple,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.identity()
          ..translateByDouble(
            0.0,
            _hovered ? -3.0 : 0.0,
            0.0,
            1.0,
          ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(
                  alpha: _hovered ? 0.98 : 0.9,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _hovered
                      ? AppColors.royalPurple
                      : AppColors.borderPink,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.royalPurple.withValues(
                      alpha: _hovered ? 0.14 : 0.06,
                    ),
                    blurRadius: _hovered ? 18 : 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.babyPink,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      color: AppColors.royalPurple,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.fredoka(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepPlum,
                          ),
                        ),
                        Text(
                          widget.subtitle,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.royalPurple,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
