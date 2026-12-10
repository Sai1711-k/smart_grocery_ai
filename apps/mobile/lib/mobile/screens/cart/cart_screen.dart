import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/cart_item.dart';
import 'package:smart_grocery_ai/core/providers/cart_provider.dart';
import 'package:smart_grocery_ai/core/providers/auth_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const double _deliveryFee = 40.0;
  static const double _freeDeliveryThreshold = 499.0;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final subtotal = cart.cartTotal;
    final delivery = subtotal >= _freeDeliveryThreshold ? 0.0 : _deliveryFee;
    final total = subtotal + delivery;

    return Scaffold(
      appBar: AppBar(
        title: Text('Cart${cart.cartCount > 0 ? ' (${cart.cartCount})' : ''}'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, cart),
              child: const Text('Clear', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: items.isEmpty
          ? const _EmptyCart()
          : Column(
              children: [
                // Free delivery banner
                if (subtotal < _freeDeliveryThreshold)
                  _FreeDeliveryBanner(
                    remaining: _freeDeliveryThreshold - subtotal,
                  ),

                // Item list
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CartItemTile(item: items[i]),
                  ),
                ),

                // Order summary
                _OrderSummary(
                  subtotal: subtotal,
                  delivery: delivery,
                  total: total,
                  onCheckout: () => context.push(AppRoutes.address),
                ),
              ],
            ),
    );
  }

  void _confirmClear(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('This will remove all items from your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              cart.clearCart();
              Navigator.pop(context);
            },
            child: const Text('Clear',
                style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}

// ─── Cart item tile ───────────────────────────────────────────────────────────

class _CartItemTile extends StatelessWidget {
  final CartItem item;
  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 70,
              height: 70,
              child: CachedNetworkImage(
                imageUrl: item.resolvedImageUrl,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: const Color(0xFFF8FAFC),
                  child: const Center(
                    child: Text('🛒', style: TextStyle(fontSize: 28)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Name + price
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.price.toStringAsFixed(0)} each',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '₹${item.totalPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Qty controls
          Column(
            children: [
              // Delete button if qty is 1
              _QtyButton(
                icon: item.quantity == 1
                    ? Icons.delete_outline
                    : Icons.remove,
                color: item.quantity == 1
                    ? AppTheme.danger
                    : AppTheme.primary,
                onTap: () => cart.updateQuantity(
                    item.id, item.providerId, item.quantity - 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  '${item.quantity}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _QtyButton(
                icon: Icons.add,
                color: AppTheme.primary,
                onTap: () => cart.updateQuantity(
                    item.id, item.providerId, item.quantity + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QtyButton(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// ─── Order summary ────────────────────────────────────────────────────────────

class _OrderSummary extends StatelessWidget {
  final double subtotal;
  final double delivery;
  final double total;
  final VoidCallback onCheckout;

  const _OrderSummary({
    required this.subtotal,
    required this.delivery,
    required this.total,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x10000000),
              blurRadius: 20,
              offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            _SummaryRow('Subtotal', '₹${subtotal.toStringAsFixed(0)}'),
            const SizedBox(height: 8),
            _SummaryRow(
              'Delivery',
              delivery == 0 ? 'FREE' : '₹${delivery.toStringAsFixed(0)}',
              valueColor:
                  delivery == 0 ? AppTheme.primary : AppTheme.textPrimary,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            _SummaryRow(
              'Total',
              '₹${total.toStringAsFixed(0)}',
              isBold: true,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onCheckout,
                child: const Text('Proceed to Checkout →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow(this.label, this.value,
      {this.isBold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isBold ? 17 : 14,
      fontWeight: isBold ? FontWeight.w900 : FontWeight.w500,
      color: valueColor ?? AppTheme.textPrimary,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
              fontSize: isBold ? 17 : 14,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w500,
              color: AppTheme.textSecondary,
            )),
        Text(value, style: style),
      ],
    );
  }
}

// ─── Empty cart ───────────────────────────────────────────────────────────────

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🛒', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 20),
            const Text('Your cart is empty',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Add some fresh groceries to get started',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_basket_outlined),
              label: const Text('Shop Now'),
              onPressed: () => context.go(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Free delivery banner ─────────────────────────────────────────────────────

class _FreeDeliveryBanner extends StatelessWidget {
  final double remaining;
  const _FreeDeliveryBanner({required this.remaining});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.primaryLight,
      child: Text(
        '🚚 Add ₹${remaining.toStringAsFixed(0)} more for FREE delivery!',
        style: const TextStyle(
          color: AppTheme.primaryHover,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
