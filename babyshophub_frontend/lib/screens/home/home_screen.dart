
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/boutique_models.dart';
import '../../services/boutique_store.dart';
import '../../widgets/boutique_chrome.dart';
import '../products/product_detail_screen.dart';
import '../products/products_screen.dart';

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
  final PageController _bannerController =
  PageController(viewportFraction: 1.0);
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
      imageUrl: 'assets/images/babyshophub_hero_banner.png',
      colors: [Color(0xFFFFE3F1), Color(0xFFF3E4FF)],
      filterKey: 'All',
    ),
    _BannerSlide(
      title: 'Flat 20% OFF\nNewborn Sets',
      subtitle: 'Soft Pastel Essentials',
      cta: 'Grab Deal',
      imageUrl: 'assets/images/babyshophub_sale_banner.png',
      colors: [Color(0xFFEDE2FF), Color(0xFFFFE8F4)],
      filterKey: 'Newborn',
    ),
    _BannerSlide(
      title: 'Free Delivery\nAcross Pakistan',
      subtitle: 'Packed With Love',
      cta: 'Explore',
      imageUrl: 'assets/images/babyshophub_delivery_banner.png',
      colors: [Color(0xFFE7F0FF), Color(0xFFFFE5F2)],
      filterKey: 'All',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _flashEnd = DateTime.now().add(const Duration(hours: 6));
    _startBannerAutoplay();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ShopScope.read(context).loadProducts();
    });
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
    _bannerController.dispose();
    super.dispose();
  }

  String _formatPkr(int amount) {
    final s = amount.toString();
    final out = StringBuffer();

    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        out.write(',');
      }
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
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product),
      ),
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

  List<BoutiqueProduct> _flashSalePicks(BoutiqueStore store) {
    final all = store.products;

    final discounted = all
        .where((p) => _discountPercent(p) > 0)
        .toList();

    discounted.sort(
          (a, b) => _discountPercent(b).compareTo(_discountPercent(a)),
    );

    return discounted.take(6).toList();
  }

  List<BoutiqueProduct> _justForYou(BoutiqueStore store) {
    if (store.searchQuery.isNotEmpty || store.selectedCategory != 'All') {
      return store.filteredProducts;
    }

    return store.products;
  }

  int _gridCols(double width) {
    if (width >= 1200) return 4;
    if (width >= 760) return 3;
    return 2;
  }

  double _bannerHeight(double width) {
    if (width >= 1100) return 310;
    if (width >= 760) return 260;
    return 205;
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.watch(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= kBoutiqueDesktopBreakpoint;
    final gridCols = _gridCols(width);
    final flash = _flashSalePicks(store);
    final justForYou = _justForYou(store);
    final horizontalPad = isDesktop ? 28.0 : 14.0;

    return Scaffold(
      drawer: isDesktop ? null : buildBoutiqueDrawer(context),
      bottomNavigationBar:
      isDesktop ? null : buildBoutiqueBottomNav(context, 0),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFE8F3),
              Color(0xFFF3E4FF),
              Color(0xFFE7F0FF),
              Color(0xFFFFF6E3),
              Color(0xFFFFEBF5),
            ],
            stops: [0.0, 0.25, 0.52, 0.78, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              const SliverAppBar(
                pinned: true,
                elevation: 0,
                scrolledUnderElevation: 3,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                automaticallyImplyLeading: false,
                toolbarHeight: 76,
                titleSpacing: 0,
                title: BoutiqueHeaderBar(currentRoute: 'HOME'),
              ),
              SliverToBoxAdapter(
                child: _CenteredMaxWidth(
                  maxWidth: _maxContentWidth,
                  horizontalPadding: horizontalPad,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _CategoryRail(
                      categories: _categories,
                      selected: store.selectedCategory,
                      isWide: width >= 820,
                      onTap: (cat) {
                        store.setCategory(cat.filterKey);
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
                    padding: const EdgeInsets.only(top: 12),
                    child: SizedBox(
                      height: _bannerHeight(width),
                      child: PageView.builder(
                        controller: _bannerController,
                        itemCount: _slides.length,
                        onPageChanged: (i) {
                          setState(() => _bannerIndex = i);
                        },
                        itemBuilder: (_, idx) {
                          final slide = _slides[idx];

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _BannerCard(
                              slide: slide,
                              isWide: width >= 880,
                              onTap: () {
                                store.setCategory(slide.filterKey);
                                _scrollTo(_justForYouKey);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                          (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _bannerIndex == i ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _bannerIndex == i
                              ? AppColors.royalPurple
                              : AppColors.borderPink,
                          borderRadius: BorderRadius.circular(4),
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
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _FlashSaleSection(
                        products: flash,
                        endTime: _flashEnd,
                        onAdd: (p) => _addToCart(store, p),
                        onOpen: _openProduct,
                        onSeeAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductsScreen(),
                          ),
                        ),
                        formatPkr: _formatPkr,
                        discountPercent: _discountPercent,
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: _CenteredMaxWidth(
                  maxWidth: _maxContentWidth,
                  horizontalPadding: horizontalPad,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 2),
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
                    padding: const EdgeInsets.only(top: 18, bottom: 8),
                    child: _SectionHeader(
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
                  child: store.isLoadingProducts && store.products.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : store.productsError != null
                      ? Center(
                    child: TextButton(
                      onPressed: store.loadProducts,
                      child: Text('${store.productsError} Dobara try karein'),
                    ),
                  )
                      : justForYou.isEmpty
                      ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                      child: Text(
                        'No products found for this filter.',
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                      : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: justForYou.length,
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridCols,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: width >= 760 ? 0.78 : 0.68,
                    ),
                    itemBuilder: (_, idx) => BoutiqueProductCard(
                      product: justForYou[idx],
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final String trailingText;
  final VoidCallback onTrailing;

  const _SectionHeader({
    required this.title,
    required this.trailingText,
    required this.onTrailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.fredoka(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.deepPlum,
          ),
        ),
        TextButton(
          onPressed: onTrailing,
          child: Text(
            trailingText,
            style: GoogleFonts.nunito(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.royalPurple,
            ),
          ),
        ),
      ],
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

class _CategoryRail extends StatelessWidget {
  final List<_CategorySpec> categories;
  final String selected;
  final bool isWide;
  final ValueChanged<_CategorySpec> onTap;

  const _CategoryRail({
    required this.categories,
    required this.selected,
    required this.isWide,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget buildItem(_CategorySpec cat) {
      final active = selected == cat.filterKey;

      return InkWell(
        onTap: () => onTap(cat),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: isWide ? 112 : 78,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            color: active
                ? AppColors.babyPink.withValues(alpha: 0.7)
                : AppColors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? AppColors.royalPurple : AppColors.borderPink,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: active ? cat.tint : cat.tint.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? AppColors.royalPurple : AppColors.white,
                    width: active ? 2 : 1.5,
                  ),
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
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w900 : FontWeight.w700,
                  color: active ? AppColors.royalPurple : AppColors.deepPlum,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (isWide) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: categories.map(buildItem).toList(),
      );
    }

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, idx) => buildItem(categories[idx]),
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
    return ClipRRect(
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
                      slide.colors.first.withValues(alpha: 0.95),
                      slide.colors.last.withValues(alpha: 0.76),
                      Colors.white.withValues(alpha: 0.08),
                    ],
                    stops: const [0.0, 0.56, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 42 : 22,
                  vertical: 18,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderPink),
                      ),
                      child: Text(
                        slide.subtitle.toUpperCase(),
                        style: GoogleFonts.nunito(
                          fontSize: 10.5,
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
                        fontSize: isWide ? 36 : 24,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepPlum,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.royalPurple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        slide.cta,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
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

class _FlashSaleSection extends StatefulWidget {
  final List<BoutiqueProduct> products;
  final DateTime endTime;
  final ValueChanged<BoutiqueProduct> onAdd;
  final ValueChanged<BoutiqueProduct> onOpen;
  final VoidCallback onSeeAll;
  final String Function(int) formatPkr;
  final int Function(BoutiqueProduct) discountPercent;

  const _FlashSaleSection({
    required this.products,
    required this.endTime,
    required this.onAdd,
    required this.onOpen,
    required this.onSeeAll,
    required this.formatPkr,
    required this.discountPercent,
  });

  @override
  State<_FlashSaleSection> createState() => _FlashSaleSectionState();
}

class _FlashSaleSectionState extends State<_FlashSaleSection> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;

    final diff = widget.endTime.difference(DateTime.now());

    setState(() {
      _remaining = diff.isNegative ? Duration.zero : diff;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final hrs = _two(_remaining.inHours);
    final mins = _two(_remaining.inMinutes.remainder(60));
    final secs = _two(_remaining.inSeconds.remainder(60));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF0F7),
            Color(0xFFF6ECFF),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderPink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: AppColors.royalPurple,
                size: 22,
              ),
              const SizedBox(width: 4),
              Text(
                'Flash Sale',
                style: GoogleFonts.fredoka(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepPlum,
                ),
              ),
              const SizedBox(width: 10),
              _TimeBox(hrs),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(':'),
              ),
              _TimeBox(mins),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(':'),
              ),
              _TimeBox(secs),
              const Spacer(),
              TextButton(
                onPressed: widget.onSeeAll,
                child: Text(
                  'View All',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w800,
                    color: AppColors.royalPurple,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final availW = constraints.maxWidth;
              final visibleCount = availW >= 1100
                  ? 5
                  : availW >= 820
                  ? 4
                  : 2;

              const gap = 12.0;
              final cardW =
                  (availW - gap * (visibleCount - 1)) / visibleCount;

              return SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.products.length,
                  separatorBuilder: (_, __) => const SizedBox(width: gap),
                  itemBuilder: (_, idx) {
                    final p = widget.products[idx];
                    final disc = widget.discountPercent(p);

                    return SizedBox(
                      width: cardW.clamp(155.0, 240.0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => widget.onOpen(p),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.borderPink),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    BoutiquePhoto(
                                      url: p.imageUrl,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    if (disc > 0)
                                      Positioned(
                                        top: 6,
                                        left: 6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.royalPurple,
                                            borderRadius:
                                            BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '-$disc%',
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
                              const SizedBox(height: 6),
                              Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.fredoka(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepPlum,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.formatPkr(p.currentPricePkr),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.royalPurple,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => widget.onAdd(p),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.royalPurple,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '+',
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.white,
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
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String value;

  const _TimeBox(this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.deepPlum,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        value,
        style: GoogleFonts.nunito(
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
          color: AppColors.white,
        ),
      ),
    );
  }
}

class _PromoGrid extends StatelessWidget {
  final VoidCallback onDeal;
  final VoidCallback onDelivery;

  const _PromoGrid({
    required this.onDeal,
    required this.onDelivery,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;

        final cards = [
          _PromoCard(
            title: '20% Off Newborn Set',
            subtitle: 'Soft organic cotton bundles',
            badge: 'SAVE 20%',
            colors: const [Color(0xFFFFD8EB), Color(0xFFF3E2FF)],
            icon: Icons.redeem_rounded,
            onTap: onDeal,
          ),
          _PromoCard(
            title: 'Free Nationwide Delivery',
            subtitle: 'Fast doorstep shipping across Pakistan',
            badge: 'FREE SHIPPING',
            colors: const [Color(0xFFE5F0FF), Color(0xFFFFE9F4)],
            icon: Icons.local_shipping_rounded,
            onTap: onDelivery,
          ),
        ];

        if (wide) {
          return Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 14),
              Expanded(child: cards[1]),
            ],
          );
        }

        return Column(
          children: [
            cards[0],
            const SizedBox(height: 10),
            cards[1],
          ],
        );
      },
    );
  }
}

class _PromoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final List<Color> colors;
  final IconData icon;
  final VoidCallback onTap;

  const _PromoCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.colors,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderPink),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.royalPurple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      badge,
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        color: AppColors.royalPurple,
                      ),
                    ),
                    Text(
                      title,
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepPlum,
                      ),
                    ),
                    Text(
                      subtitle,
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
                size: 15,
                color: AppColors.deepPlum,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
