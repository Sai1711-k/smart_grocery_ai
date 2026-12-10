import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/providers/cart_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product? product;
  final String productId;

  const ProductDetailScreen({
    super.key,
    this.product,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    final p = product;

    if (p == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final cart = context.watch<CartProvider>();
    final qty = cart.quantityOf(p.id, p.providerId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Image header ──
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product-${p.id}',
                child: CachedNetworkImage(
                  imageUrl: p.resolvedImageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Shimmer.fromColors(
                    baseColor: const Color(0xFFE2E8F0),
                    highlightColor: const Color(0xFFF8FAFC),
                    child: Container(color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: const Color(0xFFF8FAFC),
                    child: Center(
                      child: Text(
                        _emojiFor(p.name, p.category),
                        style: const TextStyle(fontSize: 80),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Details ──
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.background,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        p.category,
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Name
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    if (p.unit.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(p.unit,
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14)),
                    ],

                    const SizedBox(height: 16),

                    // Price row
                    Row(
                      children: [
                        Text(
                          '₹${p.price.toStringAsFixed(p.price % 1 == 0 ? 0 : 1)}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        if (p.isOutOfStock)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('Out of Stock',
                                style: TextStyle(
                                    color: AppTheme.danger,
                                    fontWeight: FontWeight.w700)),
                          )
                        else if (p.isLowStock)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Only ${p.stockQuantity} left',
                              style: const TextStyle(
                                  color: AppTheme.warning,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),

                    if (p.healthScore > 0) ...[
                      const SizedBox(height: 16),
                      _HealthBar(score: p.healthScore.toDouble()),
                    ],

                    if (p.unit.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text('About this product',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('${p.name} — ${p.unit.isNotEmpty ? p.unit : p.category}',
                          style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                              height: 1.6)),
                    ],

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Provider
                    Row(children: [
                      const Icon(Icons.store_outlined,
                          size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text('Sold by: Smart Grocery AI',
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13)),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Fixed bottom add/qty bar ──
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: p.isOutOfStock
              ? SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: null,
                    child: const Text('Out of Stock'),
                  ),
                )
              : qty == 0
                  ? SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text('Add to Cart'),
                        onPressed: () {
                          context.read<CartProvider>().addToCart(p);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${p.name} added to cart'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    )
                  : Row(children: [
                      _QtyButton(
                        icon: Icons.remove,
                        onTap: () => context
                            .read<CartProvider>()
                            .updateQuantity(p.id, qty - 1),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            '$qty in cart',
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      _QtyButton(
                        icon: Icons.add,
                        onTap: () => context
                            .read<CartProvider>()
                            .updateQuantity(p.id, qty + 1),
                      ),
                    ]),
        ),
      ),
    );
  }

  String _emojiFor(String name, String category) {
    final n = name.toLowerCase();
    final c = category.toLowerCase();
    if (n.contains('apple')) return '🍎';
    if (n.contains('banana')) return '🍌';
    if (n.contains('mango')) return '🥭';
    if (n.contains('milk')) return '🥛';
    if (n.contains('egg')) return '🥚';
    if (n.contains('chicken')) return '🍗';
    if (n.contains('bread')) return '🍞';
    if (n.contains('rice')) return '🍚';
    if (c.contains('vegetable')) return '🥦';
    if (c.contains('fruit')) return '🍎';
    if (c.contains('dairy')) return '🥛';
    if (c.contains('snack')) return '🍪';
    if (c.contains('beverage')) return '☕';
    return '🛒';
  }
}

class _HealthBar extends StatelessWidget {
  final double score;
  const _HealthBar({required this.score});

  @override
  Widget build(BuildContext context) {
    final pct = (score / 100).clamp(0.0, 1.0);
    final color = pct >= 0.7
        ? AppTheme.primary
        : pct >= 0.4
            ? AppTheme.warning
            : AppTheme.danger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Health Score',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
            Text(
              '${score.toInt()}/100',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: AppTheme.border,
            color: color,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.primary),
      ),
    );
  }
}
