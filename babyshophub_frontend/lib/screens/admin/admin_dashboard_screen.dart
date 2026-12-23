
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'manage_products_screen.dart';
import 'manage_users_screen.dart';
import 'manage_orders_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const Color pink = Color(0xFFE85D9E);
  static const Color lightPink = Color(0xFFFFE6F0);
  static const Color dark = Color(0xFF30243A);

  int productCount = 0;
  int userCount = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final results = await Future.wait([
        ApiService.getProducts(),
        ApiService.getUsers(),
      ]);

      if (!mounted) return;

      setState(() {
        productCount = results[0].length;
        userCount = results[1].length;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Dashboard loading error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: pink),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFF5A5C8),
                    Color(0xFFA5C9F5),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, Admin!',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Manage your BabyShopHub store.',
                    style: TextStyle(color: dark),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Overview
            const Text(
              'Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                _statCard(
                  'Products',
                  Icons.inventory_2_outlined,
                  isLoading ? '...' : productCount.toString(),
                ),
                const SizedBox(width: 12),
                _statCard(
                  'Users',
                  Icons.people_outline,
                  isLoading ? '...' : userCount.toString(),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Management
            const Text(
              'Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 15),

            _managementTile(
              'Manage Products',
              'Add, edit and delete products',
              Icons.inventory_2_outlined,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManageProductsScreen(),
                  ),
                );

                _loadDashboardData();
              },
            ),

            _managementTile(
              'Manage Orders',
              'View customer orders',
              Icons.receipt_long_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManageOrdersScreen(),
                  ),
                );
              },
            ),

            _managementTile(
              'Manage Users',
              'View registered customers',
              Icons.people_outline,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManageUsersScreen(),
                  ),
                );

                _loadDashboardData();
              },
            ),
          ],
        ),
      ),
    );
  }

  // Overview Card
  static Widget _statCard(
      String title,
      IconData icon,
      String count,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: lightPink,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: pink, size: 30),
            const SizedBox(height: 10),
            Text(
              count,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Management Tile
  static Widget _managementTile(
      String title,
      String subtitle,
      IconData icon, {
        VoidCallback? onTap,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: lightPink,
          child: Icon(icon, color: pink),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
