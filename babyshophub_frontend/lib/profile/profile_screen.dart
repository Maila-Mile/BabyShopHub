import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/tracking/tracking_order_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Scaffold(
      drawer: !isDesktop ? buildBoutiqueDrawer(context) : null,
      bottomNavigationBar: buildBoutiqueBottomNav(context, 4), // Keep whichever index number it had
      body: SafeArea(
        child: Column(
          children: [
            const BoutiqueHeaderBar(currentRoute: 'PROFILE'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isDesktop ? 40 : 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Column(
                            children: [
                              Text(
                                store.displayName,
                                style: GoogleFonts.fredoka(
                                  fontSize: 24,
                                  color: AppColors.darkPink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                store.displayEmail,
                                style: GoogleFonts.nunito(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 18),
                              if (!store.isLoggedIn)
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const LoginScreen(),
                                          ),
                                        ),
                                        child: const Text('Login'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                            const RegisterScreen(),
                                          ),
                                        ),
                                        child: const Text('Register'),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                OutlinedButton(
                                  onPressed: store.signOut,
                                  child: const Text('Sign Out'),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TrackingOrderScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.local_shipping_outlined),
                          label: const Text('Track Orders'),
                        ),
                      ],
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