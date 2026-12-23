
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  final String? initialCategory;

  const ProductsScreen({super.key, this.initialCategory});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  String _sortBy = 'featured';

  static const List<String> _categories = [
    'All',
    'Rompers',
    'Sets',
    'Nightwear',
    'Accessories',
    'Gifts',
  ];

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCategory?.trim();
    _selectedCategory =
    (initial != null && initial.isNotEmpty) ? initial : 'All';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ShopScope.read(context).loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _priceOf(dynamic product) {
    try {
      final value = product.currentPricePkr;
      if (value is int) return value;
    } catch (_) {}

    try {
      final value = product.pricePkr;
      if (value is int) return value;
    } catch (_) {}

    try {
      final value = product.price;
      if (value is int) return value;
    } catch (_) {}

    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    final query = _searchController.text.trim().toLowerCase();

    final filtered = store.products.where((product) {
      final matchesCategory = _selectedCategory == 'All' ||
          product.category.toLowerCase() ==
              _selectedCategory.toLowerCase();

      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);

      return matchesCategory && matchesQuery;
    }).toList();

    if (_sortBy == 'price_low') {
      filtered.sort((a, b) => _priceOf(a).compareTo(_priceOf(b)));
    } else if (_sortBy == 'price_high') {
      filtered.sort((a, b) => _priceOf(b).compareTo(_priceOf(a)));
    }

    final crossAxisCount = width >= 1120
        ? 4
        : width >= 760
        ? 3
        : 2;

    return BoutiquePageShell(
      currentRoute: 'PRODUCTS',
      bottomNavIndex: 1,
      headerHeight: width >= 960 ? 92 : 82,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isWide ? 40 : 16,
          20,
          isWide ? 40 : 16,
          36,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderBanner(filtered.length),
                const SizedBox(height: 16),
                _buildFilterToolbar(width),
                const SizedBox(height: 14),
                _buildCategoryChips(),
                const SizedBox(height: 20),

                if (store.isLoadingProducts && store.products.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (store.productsError != null)
                  Center(
                    child: TextButton(
                      onPressed: store.loadProducts,
                      child: Text('${store.productsError} Dobara try karein'),
                    ),
                  )
                else if (filtered.isEmpty)
                  _buildEmptyState()
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (_, index) {
                      final product = filtered[index];
                      final isWishlisted =
                      store.isWishlisted(product.id);

                      return BoutiqueProductCard(
                        product: product,
                        isWishlisted: isWishlisted,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        ),
                        onToggleWishlist: () =>
                            store.toggleWishlist(product.id),
                        onAddToCart: () {
                          final defaultSize = product.sizes.isNotEmpty
                              ? product.sizes.first
                              : '0-3M';

                          store.addToCart(
                            product,
                            size: defaultSize,
                          );

                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                margin: const EdgeInsets.all(16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                backgroundColor: AppColors.deepPurple,
                                content: Text(
                                  'Added ${product.name} to bag',
                                  style: GoogleFonts.nunito(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.babyPink,
            AppColors.lavender,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderPink),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Boutique Collection',
                style: GoogleFonts.fredoka(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepPurple,
                ),
              ),
              Text(
                'Breathable cotton essentials curated for little ones.',
                style: GoogleFonts.nunito(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '$count items',
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.royalPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterToolbar(double width) {
    final searchField = TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search rompers, sets, gifts...',
        isDense: true,
        filled: true,
        fillColor: AppColors.white.withValues(alpha: 0.95),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.royalPurple,
        ),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
          onPressed: () {
            _searchController.clear();
            setState(() {});
          },
          icon: const Icon(
            Icons.close_rounded,
            size: 18,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.borderPink,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.borderPink,
          ),
        ),
      ),
    );

    final sortDropdown = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderPink),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _sortBy,
          icon: const Icon(
            Icons.sort_rounded,
            color: AppColors.royalPurple,
          ),
          style: GoogleFonts.nunito(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: AppColors.deepPurple,
          ),
          items: const [
            DropdownMenuItem(
              value: 'featured',
              child: Text('Featured'),
            ),
            DropdownMenuItem(
              value: 'price_low',
              child: Text('Price: Low to High'),
            ),
            DropdownMenuItem(
              value: 'price_high',
              child: Text('Price: High to Low'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => _sortBy = value);
            }
          },
        ),
      ),
    );

    if (width >= 720) {
      return Row(
        children: [
          Expanded(child: searchField),
          const SizedBox(width: 12),
          sortDropdown,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        searchField,
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: sortDropdown,
        ),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final isSelected =
              _selectedCategory.toLowerCase() ==
                  category.toLowerCase();

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              selectedColor: AppColors.deepPurple,
              backgroundColor:
              AppColors.white.withValues(alpha: 0.92),
              labelStyle: GoogleFonts.nunito(
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? AppColors.white
                    : AppColors.deepPurple,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(
                  color: AppColors.borderPink,
                ),
              ),
              onSelected: (_) {
                setState(() => _selectedCategory = category);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderPink),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 40,
            color: AppColors.royalPurple,
          ),
          const SizedBox(height: 10),
          Text(
            'No boutique pieces match that filter',
            style: GoogleFonts.fredoka(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.deepPurple,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _selectedCategory = 'All';
                _sortBy = 'featured';
              });
            },
            child: const Text('Reset Filters'),
          ),
        ],
      ),
    );
  }
}
