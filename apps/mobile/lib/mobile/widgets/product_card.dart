import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/product.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final int cartQty;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.cartQty = 0,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  bool _adding = false;
  late AnimationController _bounce;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _bounce, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  Future<void> _handleAdd() async {
    if (_adding || widget.product.isOutOfStock) return;
    setState(() => _adding = true);
    await _bounce.forward();
    await _bounce.reverse();
    widget.onAddToCart?.call();
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) setState(() => _adding = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15)),
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: _ProductImage(url: p.resolvedImageUrl, name: p.name),
                    ),
                  ),

                  // Out-of-stock overlay
                  if (p.isOutOfStock)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(15)),
                        ),
                        child: const Center(
                          child: Text(
                            'Out of\nStock',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Low-stock badge
                  if (p.isLowStock)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.warning,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Only ${p.stockQuantity} left',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── Info ──
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (p.unit.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      p.unit,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${p.price.toStringAsFixed(p.price % 1 == 0 ? 0 : 1)}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textPrimary,
                        ),
                      ),

                      // Add button
                      ScaleTransition(
                        scale: _scale,
                        child: widget.cartQty > 0
                            ? _QtyBadge(qty: widget.cartQty)
                            : _AddButton(
                                disabled: p.isOutOfStock || _adding,
                                adding: _adding,
                                onTap: _handleAdd,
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
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String url;
  final String name;
  const _ProductImage({required this.url, required this.name});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _Placeholder(name: name);
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: const Color(0xFFE2E8F0),
        highlightColor: const Color(0xFFF8FAFC),
        child: Container(color: Colors.white),
      ),
      errorWidget: (_, __, ___) => _Placeholder(name: name),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String name;
  const _Placeholder({required this.name});

  static const _emojis = {
    'fruit': '🍎', 'apple': '🍎', 'banana': '🍌', 'mango': '🥭',
    'orange': '🍊', 'vegetable': '🥦', 'tomato': '🍅', 'potato': '🥔',
    'onion': '🧅', 'carrot': '🥕', 'spinach': '🥬', 'dairy': '🥛',
    'milk': '🥛', 'eggs': '🥚', 'butter': '🧈', 'cheese': '🧀',
    'paneer': '🧀', 'yogurt': '🥣', 'bakery': '🍞', 'bread': '🍞',
    'croissant': '🥐', 'muffin': '🧁', 'cookie': '🍪', 'meat': '🥩',
    'chicken': '🍗', 'fish': '🐟', 'oil': '🫒', 'ghee': '🧈',
    'rice': '🍚', 'dal': '🥣', 'oat': '🥣', 'atta': '🌾',
    'snack': '🍪', 'chips': '🍟', 'biscuit': '🍪', 'chocolate': '🍫',
    'beverage': '☕', 'juice': '🥤', 'coffee': '☕', 'tea': '🍵',
    'cola': '🥤',
  };

  String get _emoji {
    final low = name.toLowerCase();
    for (final entry in _emojis.entries) {
      if (low.contains(entry.key)) return entry.value;
    }
    return '🛒';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Center(
        child: Text(_emoji, style: const TextStyle(fontSize: 36)),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool disabled;
  final bool adding;
  final VoidCallback onTap;
  const _AddButton(
      {required this.disabled, required this.adding, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: disabled ? AppTheme.border : AppTheme.primary,
          borderRadius: BorderRadius.circular(9),
        ),
        child: adding
            ? const Padding(
                padding: EdgeInsets.all(6),
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.add, color: Colors.white, size: 18),
      ),
    );
  }
}

class _QtyBadge extends StatelessWidget {
  final int qty;
  const _QtyBadge({required this.qty});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppTheme.primary.withOpacity(0.4)),
      ),
      child: Text(
        '$qty in cart',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppTheme.primary,
        ),
      ),
    );
  }
}
