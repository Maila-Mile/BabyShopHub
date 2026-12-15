// lib/screens/home/home_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/boutique_models.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../cart/cart_screen.dart';
import '../products/products_screen.dart';
import '../profile/profile_screen.dart';
import '../wishlist/wishlist_screen.dart';

class _CategorySpec {
  final String title;
  final String filterKey;
  final IconData icon;
  final Color tint;
  const _CategorySpec({
    required this.title,
    required this.filterKey,
    required this.icon,
    required this.tint,
  });
}

class _BannerSlide {
  final String title;
  final String subtitle;
  final String cta;
  final String imageUrl;
  final List<Color> colors;
  final String filterKey;
  const _BannerSlide({
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.imageUrl,
    required this.colors,
    required this.filterKey,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final PageController _bannerController =
  PageController(viewportFraction: 0.92);
  final GlobalKey _justForYouKey = GlobalKey();

  Timer? _bannerTimer;
  int _bannerIndex = 0;
  late DateTime _flashEnd;

  static const double _maxContentWidth = 1240;

  static const List<_CategorySpec> _categories = [
    _CategorySpec(
      title: 'Baby Girl',
      filterKey: 'Baby Girl',
      icon: Icons.checkroom_rounded,
      tint: AppColors.babyPink,
    ),
    _CategorySpec(
      title: 'Baby Boy',
      filterKey: 'Baby Boy',
      icon: Icons.child_care_rounded,
      tint: AppColors.softLavender,
    ),
    _CategorySpec(
      title: 'Newborn',
      filterKey: 'Newborn',
      icon: Icons.stroller_rounded,
      tint: Color(0xFFFFEEF7),
    ),
    _CategorySpec(
      title: 'Toys',
      filterKey: 'Toys',
      icon: Icons.toys_rounded,
      tint: Color(0xFFEDE2FF),
    ),
    _CategorySpec(
      title: 'Feeding',
      filterKey: 'Food',
      icon: Icons.local_drink_rounded,
      tint: AppColors.babyPink,
    ),
    _CategorySpec(
      title: 'Diapers',
      filterKey: 'Baby Boy',
      icon: Icons.spa_rounded,
      tint: AppColors.softLavender,
    ),
    _CategorySpec(
      title: 'Gifts',
      filterKey: 'Accessories',
      icon: Icons.card_giftcard_rounded,
      tint: Color(0xFFFFEEF7),
    ),
    _CategorySpec(
      title: 'All',
      filterKey: 'All',
      icon: Icons.grid_view_rounded,
      tint: Color(0xFFEDE2FF),
    ),
  ];

  static const List<_BannerSlide> _slides = [
    _BannerSlide(
      title: 'Everything Your\nBaby Needs',
      subtitle: 'Fairytale Baby Boutique',
      cta: 'Shop Now',
      imageUrl:
      'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=900&q=80',
      colors: [AppColors.babyPink, AppColors.bubblegumPink],
      filterKey: 'All',
    ),
    _BannerSlide(
      title: 'Flat 20% OFF',
      subtitle: 'On Baby Essentials',
      cta: 'Grab Deal',
      imageUrl:
      'https://images.unsplash.com/photo-1519689680058-324335c77eba?auto=format&fit=crop&w=900&q=80',
      colors: [AppColors.softLavender, Color(0xFFE9DCFF)],
      filterKey: 'Newborn',
    ),
    _BannerSlide(
      title: 'Free Delivery',
      subtitle: 'All Over Pakistan',
      cta: 'Explore',
      imageUrl:
      'https://images.unsplash.com/photo-1516627145497-ae6968895b74?auto=format&fit=crop&w=900&q=80',
      colors: [AppColors.lavender, AppColors.babyPink],
      filterKey: 'All',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _flashEnd = DateTime.now().add(const Duration(hours: 6));
    _startBannerAutoplay();
  }

  void _startBannerAutoplay() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % _slides.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  String _formatPkr(int amount) {
    final s = amount.toString();
    final out = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return 'PKR ${out.toString()}';
  }

  int _discountPercent(BoutiqueProduct p) {
    if (p.originalPricePkr <= p.currentPricePkr) return 0;
    return (((p.originalPricePkr - p.currentPricePkr) /
        p.originalPricePkr) *
        100)
        .round();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _openProduct(BoutiqueProduct product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProductsScreen()),
    );
  }

  void _addToCart(BoutiqueStore store, BoutiqueProduct product) {
    store.addToCart(product);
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
            '${product.name} added to cart!',
            style: GoogleFonts.nunito(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
  }

  List<BoutiqueProduct> _flashSalePicks() {
    const all = BoutiqueStore.products;
    final discounted = all.where((p) => _discountPercent(p) > 0).toList();
    discounted.sort(
          (a, b) => _discountPercent(b).compareTo(_discountPercent(a)),
    );
    return discounted.take(6).toList();
  }

  List<BoutiqueProduct> _justForYou(BoutiqueStore store) {
    if (store.searchQuery.isNotEmpty || store.selectedCategory != 'All') {
      return store.filteredProducts;
    }
    return BoutiqueStore.products;
  }

  int _gridCols(double width) {
    if (width >= 1440) return 5;
    if (width >= 1120) return 4;
    if (width >= 760) return 3;
    return 2;
  }

  double _bannerHeight(double width) {
    if (width >= 1200) return 340;
    if (width >= 880) return 300;
    if (width >= 600) return 240;
    return 200;
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final gridCols = _gridCols(width);
    final flash = _flashSalePicks();
    final justForYou = _justForYou(store);
    final horizontalPad = width >= 880 ? 32.0 : 12.0;

    return Scaffold(
      drawer: buildBoutiqueDrawer(context),
      backgroundColor: AppColors.cloudWhite,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 2,
              backgroundColor: AppColors.cloudWhite,
              surfaceTintColor: AppColors.cloudWhite,
              automaticallyImplyLeading: false,
              toolbarHeight: 68,
              titleSpacing: 0,
              title: _HomeAppBar(
                controller: _searchController,
                onChanged: store.setSearchQuery,
                onClear: () {
                  _searchController.clear();
                  store.setSearchQuery('');
                },
                onFilter: () => _openFilterModal(context, store),
                cartCount: store.cartCount,
                wishlistCount: store.wishlistCount,
                hasQuery: store.searchQuery.isNotEmpty,
              ),
            ),

            SliverToBoxAdapter(
              child: _CenteredMaxWidth(
                maxWidth: _maxContentWidth,
                horizontalPadding: horizontalPad,
                child: _CategoryRail(
                  categories: _categories,
                  selected: store.selectedCategory,
                  onTap: (cat) {
                    store.setCategory(cat.filterKey);
                    _scrollTo(_justForYouKey);
                  },
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: _CenteredMaxWidth(
                maxWidth: _maxContentWidth,
                horizontalPadding: horizontalPad,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: SizedBox(
                    height: _bannerHeight(width),
                    child: PageView.builder(
                      controller: _bannerController,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _bannerIndex = i),
                      itemBuilder: (_, idx) {
                        final slide = _slides[idx];
                        return _BannerCard(
                          slide: slide,
                          isWide: width >= 880,
                          onTap: () {
                            store.setCategory(slide.filterKey);
                            _scrollTo(_justForYouKey);
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                        (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _bannerIndex == i ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _bannerIndex == i
                            ? AppColors.royalPurple
                            : AppColors.borderPink,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (flash.isNotEmpty)
              SliverToBoxAdapter(
                child: _CenteredMaxWidth(
                  maxWidth: _maxContentWidth,
                  horizontalPadding: horizontalPad,
                  child: _FlashSaleSection(
                    products: flash,
                    endTime: _flashEnd,
                    store: store,
                    onAdd: (p) => _addToCart(store, p),
                    onOpen: _openProduct,
                    formatPkr: _formatPkr,
                    discountPercent: _discountPercent,
                  ),
                ),
              ),

            SliverToBoxAdapter(
              child: _CenteredMaxWidth(
                maxWidth: _maxContentWidth,
                horizontalPadding: horizontalPad,
                child: Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 4),
                  child: _PromoGrid(
                    onDeal: () {
                      store.setCategory('Newborn');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProductsScreen(),
                        ),
                      );
                    },
                    onDelivery: () {
                      store.resetFilters();
                      _scrollTo(_justForYouKey);
                    },
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: _CenteredMaxWidth(
                maxWidth: _maxContentWidth,
                horizontalPadding: horizontalPad,
                child: Padding(
                  key: _justForYouKey,
                  padding: const EdgeInsets.only(top: 22, bottom: 8),
                  child: _DarazSectionHeader(
                    title: store.searchQuery.isNotEmpty
                        ? 'Search Results'
                        : store.selectedCategory == 'All'
                        ? 'Just For You'
                        : '${store.selectedCategory} Items',
                    trailingText: store.selectedCategory != 'All' ||
                        store.searchQuery.isNotEmpty
                        ? 'Reset'
                        : 'See All',
                    onTrailing: () {
                      if (store.selectedCategory != 'All' ||
                          store.searchQuery.isNotEmpty) {
                        store.resetFilters();
                        _searchController.clear();
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductsScreen(),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: _CenteredMaxWidth(
                maxWidth: _maxContentWidth,
                horizontalPadding: horizontalPad,
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: justForYou.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: width >= 700 ? 0.72 : 0.66,
                  ),
                  itemBuilder: (_, idx) => BoutiqueProductCard(
                    product: justForYou[idx],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: _CenteredMaxWidth(
                maxWidth: _maxContentWidth,
                horizontalPadding: horizontalPad,
                child: const Padding(
                  padding: EdgeInsets.only(top: 22, bottom: 22),
                  child: BoutiqueFooter(),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: buildBoutiqueBottomNav(context, 0),
    );
  }

  void _openFilterModal(BuildContext context, BoutiqueStore store) {
    const cats = [
      'All',
      'Toys',
      'Food',
      'Baby Boy',
      'Baby Girl',
      'Newborn',
      'Accessories',
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cloudWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: AppColors.bubblegumPink,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.babyPink,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.royalPurple,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Filter by Category',
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepPlum,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: cats.map((c) {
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
                    color: active ? AppColors.white : AppColors.deepPlum,
                  ),
                  onSelected: (_) {
                    store.setCategory(c);
                    Navigator.pop(ctx);
                    _scrollTo(_justForYouKey);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenteredMaxWidth extends StatelessWidget {
  final double maxWidth;
  final double horizontalPadding;
  final Widget child;

  const _CenteredMaxWidth({
    required this.maxWidth,
    required this.horizontalPadding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onFilter;
  final int cartCount;
  final int wishlistCount;
  final bool hasQuery;

  const _HomeAppBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.onFilter,
    required this.cartCount,
    required this.wishlistCount,
    required this.hasQuery,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 380;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                  border: Border.all(color: AppColors.magicGold),
                ),
                child: const Icon(
                  Icons.menu_rounded,
                  color: AppColors.royalPurple,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(23),
                border: Border.all(color: AppColors.magicGold),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.royalPurple.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.search_rounded,
                    color: AppColors.royalPurple,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      style: GoogleFonts.nunito(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                      decoration: InputDecoration(
                        hintText: isNarrow
                            ? 'Search...'
                            : 'Search baby products...',
                        hintStyle: GoogleFonts.nunito(
                          color: AppColors.textMuted,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  if (hasQuery)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.royalPurple,
                      ),
                      onPressed: onClear,
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onFilter,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.babyPink,
                                AppColors.bubblegumPink,
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            color: AppColors.deepPlum,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Wishlist → opens WishlistScreen
          _AppBarIcon(
            icon: Icons.favorite_border_rounded,
            badgeCount: wishlistCount,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistScreen()),
              );
            },
          ),

          const SizedBox(width: 6),

          // Cart → opens CartScreen
          _AppBarIcon(
            icon: Icons.shopping_bag_rounded,
            badgeCount: cartCount,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),

          const SizedBox(width: 6),

          // Profile → opens ProfileScreen
          _AppBarIcon(
            icon: Icons.person_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AppBarIcon extends StatelessWidget {
  final IconData icon;
  final int badgeCount;
  final VoidCallback onTap;

  const _AppBarIcon({
    required this.icon,
    this.badgeCount = 0,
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
                border: Border.all(color: AppColors.magicGold),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.royalPurple.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: AppColors.royalPurple,
                size: 21,
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(minWidth: 18),
                  decoration: BoxDecoration(
                    color: AppColors.darkPink,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.cloudWhite,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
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

class _CategoryRail extends StatelessWidget {
  final List<_CategorySpec> categories;
  final String selected;
  final ValueChanged<_CategorySpec> onTap;

  const _CategoryRail({
    required this.categories,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 4),
        itemBuilder: (_, idx) {
          final cat = categories[idx];
          final active = selected == cat.filterKey;
          return InkWell(
            onTap: () => onTap(cat),
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 68,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: active ? cat.tint : cat.tint.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active
                            ? AppColors.royalPurple
                            : AppColors.white,
                        width: active ? 2 : 1.5,
                      ),
                      boxShadow: active
                          ? [
                        BoxShadow(
                          color: AppColors.royalPurple
                              .withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                          : null,
                    ),
                    child: Icon(
                      cat.icon,
                      size: 22,
                      color: AppColors.royalPurple,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    cat.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 10.5,
                      fontWeight:
                      active ? FontWeight.w900 : FontWeight.w700,
                      color: active
                          ? AppColors.royalPurple
                          : AppColors.deepPlum,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final _BannerSlide slide;
  final bool isWide;
  final VoidCallback onTap;

  const _BannerCard({
    required this.slide,
    required this.isWide,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                BoutiquePhoto(
                  url: slide.imageUrl,
                  height: double.infinity,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(24),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        slide.colors.first.withValues(alpha: 0.92),
                        slide.colors.first.withValues(alpha: 0.55),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(isWide ? 28 : 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'FAIRYTALE BOUTIQUE',
                          style: GoogleFonts.nunito(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: AppColors.deepPlum,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        slide.title,
                        style: GoogleFonts.fredoka(
                          fontSize: isWide ? 34 : 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepPlum,
                          height: 1.08,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        slide.subtitle,
                        style: GoogleFonts.nunito(
                          fontSize: isWide ? 15 : 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.royalPurple,
                          padding: EdgeInsets.symmetric(
                            horizontal: isWide ? 22 : 16,
                            vertical: isWide ? 12 : 9,
                          ),
                          elevation: 4,
                        ),
                        icon: const Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                        ),
                        label: Text(slide.cta),
                      ),
                    ],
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

class _FlashSaleSection extends StatelessWidget {
  final List<BoutiqueProduct> products;
  final DateTime endTime;
  final BoutiqueStore store;
  final ValueChanged<BoutiqueProduct> onAdd;
  final ValueChanged<BoutiqueProduct> onOpen;
  final String Function(int) formatPkr;
  final int Function(BoutiqueProduct) discountPercent;

  const _FlashSaleSection({
    required this.products,
    required this.endTime,
    required this.store,
    required this.onAdd,
    required this.onOpen,
    required this.formatPkr,
    required this.discountPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF0F5), Color(0xFFFFE4EC)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.bubblegumPink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.darkPink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Flash Sale',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.fredoka(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepPlum,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _CountdownChip(endTime: endTime),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProductsScreen(),
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'See All',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        color: AppColors.royalPurple,
                        fontSize: 12.5,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.royalPurple,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 208,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                final p = products[idx];
                final wishlisted = store.isWishlisted(p.id);
                final pct = discountPercent(p);
                return SizedBox(
                  width: 132,
                  child: _FlashProductCard(
                    product: p,
                    discountPercent: pct,
                    wishlisted: wishlisted,
                    onWishlist: () => store.toggleWishlist(p.id),
                    onAdd: () => onAdd(p),
                    onOpen: () => onOpen(p),
                    formatPkr: formatPkr,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CountdownChip extends StatefulWidget {
  final DateTime endTime;
  const _CountdownChip({required this.endTime});

  @override
  State<_CountdownChip> createState() => _CountdownChipState();
}

class _CountdownChipState extends State<_CountdownChip> {
  Timer? _t;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    final diff = widget.endTime.difference(now);
    if (mounted) {
      setState(() => _remaining = diff.isNegative ? Duration.zero : diff);
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final h = _remaining.inHours;
    final m = _remaining.inMinutes.remainder(60);
    final s = _remaining.inSeconds.remainder(60);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.deepPlum,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.timer_rounded,
            color: AppColors.magicGold,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            '${_two(h)}:${_two(m)}:${_two(s)}',
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.white,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlashProductCard extends StatelessWidget {
  final BoutiqueProduct product;
  final int discountPercent;
  final bool wishlisted;
  final VoidCallback onWishlist;
  final VoidCallback onAdd;
  final VoidCallback onOpen;
  final String Function(int) formatPkr;

  const _FlashProductCard({
    required this.product,
    required this.discountPercent,
    required this.wishlisted,
    required this.onWishlist,
    required this.onAdd,
    required this.onOpen,
    required this.formatPkr,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: BoutiquePhoto(
                        url: product.imageUrl,
                        height: double.infinity,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    if (discountPercent > 0)
                      Positioned(
                        top: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkPink,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '-$discountPercent%',
                            style: GoogleFonts.nunito(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: onWishlist,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            wishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 13,
                            color: AppColors.royalPurple,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepPlum,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatPkr(product.currentPricePkr),
                style: GoogleFonts.nunito(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.darkPink,
                ),
              ),
              if (product.originalPricePkr > product.currentPricePkr)
                Text(
                  formatPkr(product.originalPricePkr),
                  style: GoogleFonts.nunito(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                height: 26,
                child: ElevatedButton(
                  onPressed: onAdd,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.royalPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Add to Cart',
                    style: GoogleFonts.nunito(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoGrid extends StatelessWidget {
  final VoidCallback onDeal;
  final VoidCallback onDelivery;
  const _PromoGrid({required this.onDeal, required this.onDelivery});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 380;

    return Row(
      children: [
        Expanded(
          child: _PromoTile(
            colors: const [AppColors.babyPink, AppColors.bubblegumPink],
            title: 'Flat 20% OFF',
            subtitle: isNarrow ? 'Essentials' : 'Baby Essentials',
            icon: Icons.child_friendly_rounded,
            imageUrl:
            'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=600&q=80',
            onTap: onDeal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PromoTile(
            colors: const [AppColors.softLavender, Color(0xFFE9DCFF)],
            title: 'Free Delivery',
            subtitle: isNarrow ? 'Pakistan' : 'All Pakistan',
            icon: Icons.local_shipping_rounded,
            imageUrl:
            'https://images.unsplash.com/photo-1519689680058-324335c77eba?auto=format&fit=crop&w=600&q=80',
            onTap: onDelivery,
          ),
        ),
      ],
    );
  }
}

class _PromoTile extends StatelessWidget {
  final List<Color> colors;
  final String title;
  final String subtitle;
  final IconData icon;
  final String imageUrl;
  final VoidCallback onTap;

  const _PromoTile({
    required this.colors,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 118,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepPlum.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 86,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                  child: BoutiquePhoto(
                    url: imageUrl,
                    height: double.infinity,
                    width: double.infinity,
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 100,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        colors.first,
                        colors.first.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 14,
                        color: AppColors.royalPurple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepPlum,
                        height: 1.05,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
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

class _DarazSectionHeader extends StatelessWidget {
  final String title;
  final String? trailingText;
  final VoidCallback? onTrailing;

  const _DarazSectionHeader({
    required this.title,
    this.trailingText,
    this.onTrailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.royalPurple,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.fredoka(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.deepPlum,
            ),
          ),
        ),
        if (trailingText != null && onTrailing != null)
          TextButton(
            onPressed: onTrailing,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trailingText!,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w800,
                    color: AppColors.royalPurple,
                    fontSize: 13,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.royalPurple,
                ),
              ],
            ),
          ),
      ],
    );
  }
}