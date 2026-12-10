import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/providers/auth_provider.dart';
import 'package:smart_grocery_ai/core/providers/cart_provider.dart';
import 'package:smart_grocery_ai/core/providers/product_provider.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';
import 'package:smart_grocery_ai/core/providers/notification_provider.dart';
import 'package:smart_grocery_ai/mobile/widgets/app_bottom_nav.dart';
import 'package:smart_grocery_ai/mobile/widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NavTab _tab = NavTab.home;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  void _onNav(NavTab tab) {
    switch (tab) {
      case NavTab.cart:
        context.push(AppRoutes.cart);
        return;
      case NavTab.orders:
        context.push(AppRoutes.orders);
        return;
      case NavTab.profile:
        context.push(AppRoutes.profile);
        return;
      default:
        setState(() => _tab = tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tab == NavTab.home ? const _HomeFeed() : const _CategoriesTab(),
      bottomNavigationBar: AppBottomNav(
        current: _tab,
        onTap: _onNav,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.chat),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.chat_bubble, color: Colors.white),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Home Feed
// ─────────────────────────────────────────────────────────────────────────────

class _HomeFeed extends StatefulWidget {
  const _HomeFeed();

  @override
  State<_HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<_HomeFeed> {
  final _searchCtrl = TextEditingController();
  int _heroBannerIndex = 0;
  final _pageCtrl = PageController();

  // Consistent minimal emerald-surface banner theme across all slides
  static const _banners = [
    _Banner(
      gradient: [Color(0xFFFFFFFF), Color(0xFFF0FDF4)],
      badge: '⚡ Flash Deal',
      title: 'Up to 40% Off',
      subtitle: 'Vegetables & Fruits today',
      emoji: '🥦',
    ),
    _Banner(
      gradient: [Color(0xFFFFFFFF), Color(0xFFF0FDF4)],
      badge: '🤖 AI Powered',
      title: 'Smart Diet Bundle',
      subtitle: 'Personalised for your goals',
      emoji: '✨',
    ),
    _Banner(
      gradient: [Color(0xFFFFFFFF), Color(0xFFF0FDF4)],
      badge: '🎁 New Arrivals',
      title: 'Fresh Stock Daily',
      subtitle: 'Delivered in 10 minutes',
      emoji: '🍎',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startBannerAutoplay();
  }

  void _startBannerAutoplay() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) return;
      final next = (_heroBannerIndex + 1) % _banners.length;
      _pageCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final prefs = context.watch<PreferencesProvider>();
    final auth = context.watch<AuthProvider>();

    return CustomScrollView(
      slivers: [
        // ── App Bar (Consistent Minimal Emerald Header) ──
        SliverAppBar(
          pinned: true,
          expandedHeight: 130,
          backgroundColor: AppTheme.primary,
          automaticallyImplyLeading: false,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                color: AppTheme.primary,
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () => context.push(AppRoutes.address),
                                  child: Row(children: [
                                    const Icon(Icons.location_on,
                                        size: 14, color: Colors.white70),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        prefs.activeAddress,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Colors.white70,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(Icons.keyboard_arrow_down,
                                        size: 14, color: Colors.white70),
                                  ]),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Hey ${auth.user?.fullName.split(' ').first ?? 'there'} 👋',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Notifications and Cart
                          Row(
                            children: [
                              Consumer<NotificationProvider>(
                                builder: (_, notifs, __) => Stack(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                          Icons.notifications_none_outlined,
                                          color: Colors.white,
                                          size: 26),
                                      onPressed: () =>
                                          context.push(AppRoutes.notifications),
                                    ),
                                    if (notifs.unreadCount > 0)
                                      Positioned(
                                        right: 8,
                                        top: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          constraints: const BoxConstraints(
                                              minWidth: 16, minHeight: 16),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${notifs.unreadCount}',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w900),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Consumer<CartProvider>(
                                builder: (_, cart, __) => Stack(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                          Icons.shopping_bag_outlined,
                                          color: Colors.white,
                                          size: 26),
                                      onPressed: () =>
                                          context.push(AppRoutes.cart),
                                    ),
                                    if (cart.cartCount > 0)
                                      Positioned(
                                        right: 6,
                                        top: 6,
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          constraints: const BoxConstraints(
                                              minWidth: 16, minHeight: 16),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${cart.cartCount}',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w900),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              color: AppTheme.primary,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: _SearchBar(
                controller: _searchCtrl,
                onChanged: (q) => context.read<ProductProvider>().setSearch(q),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Hero banner ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SizedBox(
                  height: 140,
                  child: PageView.builder(
                    controller: _pageCtrl,
                    onPageChanged: (i) => setState(() => _heroBannerIndex = i),
                    itemCount: _banners.length,
                    itemBuilder: (_, i) => _HeroBannerCard(
                      banner: _banners[i],
                      onTap: i == 1
                          ? () => context.push(AppRoutes.aiPlanner)
                          : null,
                    ),
                  ),
                ),
              ),

              // Dots
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _banners.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _heroBannerIndex == i ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _heroBannerIndex == i
                            ? AppTheme.primary
                            : AppTheme.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Static Offer Banner ──
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD1FAE5)),
                  ),
                  child: Row(
                    children: [
                      const Text('🛒', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Fresh Savings',
                              style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Save up to 50% on first grocery order.',
                              style: TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => context.read<ProductProvider>().selectCategory(null),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          minimumSize: const Size(0, 32),
                        ),
                        child: const Text('Claim',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Category chips ──
              const SizedBox(height: 8),
              _CategoryChips(),

              // ── Product grid ──
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      products.selectedCategory != null
                          ? products.selectedCategory!
                          : products.searchQuery.isNotEmpty
                              ? 'Results for "${products.searchQuery}"'
                              : 'All Products',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (products.selectedCategory != null ||
                        products.searchQuery.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          context.read<ProductProvider>().clearFilters();
                          _searchCtrl.clear();
                        },
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              if (products.isLoading)
                _LoadingGrid()
              else if (products.filteredProducts.isEmpty)
                const _EmptyState()
              else
                _ProductGrid(products: products.filteredProducts),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Categories tab body
// ─────────────────────────────────────────────────────────────────────────────

class _CategoriesTab extends StatelessWidget {
  const _CategoriesTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Categories'),
        automaticallyImplyLeading: false,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
        ),
        itemCount: Category.all.length,
        itemBuilder: (context, i) {
          final cat = Category.all[i];
          final color = _parseHex(cat.colorHex);
          return GestureDetector(
            onTap: () {
              context.read<ProductProvider>().selectCategory(cat.id);
              // Switch to home tab to show filtered products
              // by notifying the parent shell
            },
            child: Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: color.withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Center(
                      child:
                          Text(cat.emoji, style: const TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      cat.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: color.withOpacity(0.9),
                      ),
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

  Color _parseHex(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primary;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14),
        decoration: const InputDecoration(
          hintText: 'Search groceries...',
          prefixIcon:
              Icon(Icons.search, size: 20, color: AppTheme.textSecondary),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 11),
          isDense: true,
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final selected = context.watch<ProductProvider>().selectedCategory;

    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: Category.all.length,
        itemBuilder: (context, i) {
          final cat = Category.all[i];
          final isSelected = selected == cat.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context
                  .read<ProductProvider>()
                  .selectCategory(isSelected ? null : cat.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary : AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : AppTheme.border,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                              color: AppTheme.primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2))
                        ]
                      : [],
                ),
                child: Text(
                  '${cat.emoji} ${cat.name}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  final List<Product> products;
  const _ProductGrid({required this.products});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.72,
        ),
        itemCount: products.length,
        itemBuilder: (context, i) {
          final p = products[i];
          return ProductCard(
            product: p,
            cartQty:
                context.watch<CartProvider>().quantityOf(p.id, p.providerId),
            onTap: () => context.push(
              '/product/${p.id}',
              extra: p,
            ),
            onAddToCart: () {
              context.read<CartProvider>().addToCart(p);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${p.name} added to cart'),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _LoadingGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.72,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const _ShimmerBox(),
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          const Text(
            'No products found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search or category',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => context.read<ProductProvider>().clearFilters(),
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }
}

// ─── Banner data model ────────────────────────────────────────────────────────

class _Banner {
  final List<Color> gradient;
  final String badge;
  final String title;
  final String subtitle;
  final String emoji;

  const _Banner({
    required this.gradient,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.emoji,
  });
}

class _HeroBannerCard extends StatelessWidget {
  final _Banner banner;
  final VoidCallback? onTap;

  const _HeroBannerCard({required this.banner, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: banner.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD1FAE5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Text(banner.badge,
                        style: const TextStyle(
                            color: AppTheme.primaryHover,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 8),
                  Text(banner.title,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(banner.subtitle,
                      style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: Text(banner.emoji, style: const TextStyle(fontSize: 38)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
