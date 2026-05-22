import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../models/cart_model.dart';
import '../../core/constants/app_colors.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  bool _isValidNetworkUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('http://') || url.startsWith('https://');
  }

  // ── Smart Deal / discount logic ──────────────────────────────────────
  bool get _isSmartDeal {
    if (product.expiryDate == null) return false;
    final daysLeft = product.expiryDate!.difference(DateTime.now()).inDays;
    return daysLeft <= 30 && daysLeft >= 0;
  }

  double get _discountPercent {
    if (!_isSmartDeal || product.expiryDate == null) return 0;
    final daysLeft = product.expiryDate!.difference(DateTime.now()).inDays;
    if (daysLeft <= 7)  return 20;
    if (daysLeft <= 14) return 15;
    if (daysLeft <= 30) return 10;
    return 0;
  }

  double get _discountedPrice {
    final discount = _discountPercent;
    if (discount == 0) return product.price;
    return product.price * (1 - discount / 100);
  }

  bool get _isLowStock => product.stockQty > 0 && product.stockQty <= 10;
  bool get _isOutOfStock => product.stockQty <= 0;

  @override
  Widget build(BuildContext context) {
    final cartVM = Provider.of<CartViewModel>(context, listen: false);
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final hasDiscount = _discountPercent > 0;
    final isValid = _isValidNetworkUrl(product.imageUrl);

    return Card(
      color: const Color(0xFF1E1B3A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
            context, '/product-detail', arguments: product.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image + Badges ───────────────────────────────────────
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Product image
                  isValid
                      ? Image.network(
                    product.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imagePlaceholder(),
                  )
                      : _imagePlaceholder(),

                  // Smart Deal badge (top-left)
                  if (_isSmartDeal)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.local_offer_outlined,
                                color: Colors.white, size: 11),
                            SizedBox(width: 3),
                            Text(
                              'Smart Deal',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // % OFF badge (top-right)
                  if (hasDiscount)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${_discountPercent.toInt()}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),

                  // Out of stock overlay
                  if (_isOutOfStock)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: Text(
                          'Out of Stock',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── Product Info ─────────────────────────────────────────
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ── Text info ──────────────────────────────────
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product name
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),

                        // Category as subtitle
                        if (product.category != null)
                          Text(
                            product.category!,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),

                        const SizedBox(height: 4),

                        // Price row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Rs. ${_discountedPrice.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            if (hasDiscount) ...[
                              const SizedBox(width: 6),
                              Text(
                                'Rs. ${product.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 11,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Colors.white38,
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Low stock warning
                        if (_isLowStock)
                          Text(
                            'Only ${product.stockQty} left in stock!',
                            style: TextStyle(
                              color: Colors.orange[300],
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),

                    // ── Add to Cart button ─────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 34,
                      child: ElevatedButton.icon(
                        onPressed: _isOutOfStock
                            ? null
                            : () {
                          final userId = authVM.currentUser?.uid;

                          final cartItem = CartItem(
                            productId: product.id,
                            name: product.name,
                            price: _discountedPrice,
                            quantity: 1,
                            imageUrl: product.imageUrl,
                            category: product.category,
                          );

                          cartVM.addToCart(cartItem, userId);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${product.name} added to cart'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 14,
                        ),
                        label: const Text(
                          'Add to Cart',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isOutOfStock
                              ? Colors.white12
                              : AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Image placeholder ────────────────────────────────────────────────
  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFF2D2950),
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 48,
          color: Colors.white24,
        ),
      ),
    );
  }
}