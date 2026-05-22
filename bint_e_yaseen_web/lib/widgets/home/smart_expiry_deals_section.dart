import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';       // ← add this
import '../../core/constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../models/cart_model.dart';               // ← add this

class SmartExpiryDealsSection extends StatelessWidget {
  final List<ProductModel> products;
  const SmartExpiryDealsSection({super.key, required this.products});

  double _suggestDiscount(int daysLeft, int stockQty, String? category) {
    double base = daysLeft <= 1
        ? 40.0
        : daysLeft <= 3
        ? 30.0
        : daysLeft <= 5
        ? 20.0
        : daysLeft <= 7
        ? 15.0
        : 10.0;
    if (stockQty > 100) base += 10.0;
    else if (stockQty > 50) base += 5.0;
    else if (stockQty > 20) base += 2.0;
    if (category != null) {
      final c = category.toLowerCase();
      if (c.contains('dairy') || c.contains('milk') || c.contains('yogurt')) {
        base += 5.0;
      } else if (c.contains('meat') || c.contains('fish') || c.contains('chicken')) {
        base += 8.0;
      } else if (c.contains('vegetable') || c.contains('fruit')) {
        base += 5.0;
      } else if (c.contains('bakery') || c.contains('bread')) {
        base += 3.0;
      }
    }
    return base.clamp(10.0, 70.0);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final expiringProducts = products.where((p) {
      if (p.expiryDate == null) return false;
      final days = p.expiryDate!.difference(now).inDays;
      return days >= 0 && days <= 10;
    }).toList();

    if (expiringProducts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section Header ────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_awesome,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Smart Expiry Deals',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Quality products at amazing discounts',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.55),
                        fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ── Horizontal Scroll Cards ───────────────────────────────
        SizedBox(
          height: 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: expiringProducts.length,
            itemBuilder: (context, index) {
              final p = expiringProducts[index];
              final daysLeft = p.expiryDate!.difference(now).inDays;
              final discount =
              _suggestDiscount(daysLeft, p.stockQty, p.category);
              final discountedPrice = p.price * (1 - discount / 100);

              Color urgencyColor;
              if (daysLeft <= 1) {
                urgencyColor = Colors.red;
              } else if (daysLeft <= 3) {
                urgencyColor = Colors.deepOrange;
              } else if (daysLeft <= 5) {
                urgencyColor = const Color(0xFFFF9800);
              } else {
                urgencyColor = Colors.amber;
              }

              return _ExpiryDealCard(
                product: p,
                daysLeft: daysLeft,
                discount: discount,
                discountedPrice: discountedPrice,
                urgencyColor: urgencyColor,
              );
            },
          ),
        ),

        const SizedBox(height: 28),
      ],
    );
  }
}

// ── Individual Deal Card ──────────────────────────────────────────────
class _ExpiryDealCard extends StatelessWidget {
  final ProductModel product;
  final int daysLeft;
  final double discount;
  final double discountedPrice;
  final Color urgencyColor;

  const _ExpiryDealCard({
    required this.product,
    required this.daysLeft,
    required this.discount,
    required this.discountedPrice,
    required this.urgencyColor,
  });

  bool _isValidUrl(String? url) =>
      url != null &&
          (url.startsWith('http://') || url.startsWith('https://'));

  @override
  Widget build(BuildContext context) {
    final cartVM = Provider.of<CartViewModel>(context, listen: false);
    final authVM = Provider.of<AuthViewModel>(context, listen: false); // ← add

    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B3A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: urgencyColor.withOpacity(0.45), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: urgencyColor.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image + Badges ────────────────────────────────────
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16)),
                child: _isValidUrl(product.imageUrl)
                    ? Image.network(
                  product.imageUrl!,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _placeholder(),
                )
                    : _placeholder(),
              ),
              // Smart Deal badge
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.local_offer,
                          color: Colors.white, size: 11),
                      SizedBox(width: 4),
                      Text('Smart Deal',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              // Discount badge
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade600,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${discount.toStringAsFixed(0)}% OFF',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),

          // ── Info ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Days left pill
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: urgencyColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_outlined,
                          size: 11, color: urgencyColor),
                      const SizedBox(width: 3),
                      Text(
                        daysLeft == 0
                            ? 'Expires today!'
                            : '$daysLeft days left',
                        style: TextStyle(
                            fontSize: 10,
                            color: urgencyColor,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Prices
                Row(
                  children: [
                    Text(
                      'Rs. ${discountedPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Rs. ${product.price.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 11,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: Colors.white38,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // ── Add to Cart button ─────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final userId = authVM.currentUser?.uid ?? '';
                      if (userId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please log in to add items to cart'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      // Build CartItem from ProductModel
                      // using discountedPrice so cart reflects the deal
                      final cartItem = CartItem(
                        productId: product.id,
                        name: product.name,
                        price: discountedPrice,     // ← discounted price
                        quantity: 1,
                        imageUrl: product.imageUrl,
                        category: product.category,
                      );
                      cartVM.addToCart(cartItem, userId);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              '${product.name} added to cart at ${discount.toStringAsFixed(0)}% off!'),
                          backgroundColor: Colors.green,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: const Text('Add to Cart',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    height: 140,
    width: double.infinity,
    color: const Color(0xFF2D2950),
    child: const Icon(Icons.inventory_2_outlined,
        color: Colors.white24, size: 40),
  );
}