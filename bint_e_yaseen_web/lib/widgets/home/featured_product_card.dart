import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../models/cart_model.dart';
import '../../core/constants/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';

class FeaturedProductCard extends StatefulWidget {
  final ProductModel product;

  const FeaturedProductCard({super.key, required this.product});

  @override
  State<FeaturedProductCard> createState() => _FeaturedProductCardState();
}

class _FeaturedProductCardState extends State<FeaturedProductCard> {
  bool _addingToCart = false;

  // ── Add to cart logic ────────────────────────────────────────────────────
  Future<void> _handleAddToCart() async {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);

    // Guest user → show sign-in dialog
    if (authVM.currentUser == null) {
      _showSignInDialog();
      return;
    }

    // Logged-in user → add to cart normally
    setState(() => _addingToCart = true);

    final cartVM = Provider.of<CartViewModel>(context, listen: false);
    final item = CartItem(
      productId: widget.product.id,
      name: widget.product.name,
      price: widget.product.price.toDouble(),
      quantity: 1,
      imageUrl: widget.product.imageUrl ?? '',
    );

    await cartVM.addToCart(item, authVM.currentUser!.uid);

    if (mounted) {
      setState(() => _addingToCart = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.product.name} added to cart!'),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ── Dialog shown to guest users ──────────────────────────────────────────
  void _showSignInDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1B3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.lock_outline, color: AppColors.accent, size: 22),
            SizedBox(width: 10),
            Text('Sign In Required',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To add "${widget.product.name}" to your cart, you need to sign in first.',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              'You can browse all products without signing in.',
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
        actions: [
          // Cancel — stay on home as guest
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          // Sign In — go to sign-in, come back to cart after
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.login, size: 16),
            label: const Text('Sign In'),
            onPressed: () {
              Navigator.pop(ctx);
              // After signing in, redirect to cart
              Navigator.pushNamed(context, '/sign-in', arguments: '/cart');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final bool inStock = (product.stockQty ?? 0) > 0;

    return Card(
      color: Colors.white.withOpacity(0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Product Image ────────────────────────────────────────────────
          Stack(
            children: [
              Container(
                height: 120,
                width: double.infinity,
                color: Colors.grey[800],
                child: product.imageUrl != null &&
                    product.imageUrl!.startsWith('http')
                    ? Image.network(
                  product.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child:
                    Icon(Icons.image, size: 50, color: Colors.white54),
                  ),
                )
                    : const Center(
                  child:
                  Icon(Icons.image, size: 50, color: Colors.white54),
                ),
              ),

              // Out of stock overlay
              if (!inStock)
                Container(
                  height: 120,
                  width: double.infinity,
                  color: Colors.black54,
                  child: const Center(
                    child: Text(
                      'Out of Stock',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ),
                ),
            ],
          ),

          // ── Product Info ─────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                  const SizedBox(height: 4),

                  // Price
                  Text(
                    'Rs. ${product.price}',
                    style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                  const SizedBox(height: 2),

                  // Stock
                  Text(
                    inStock ? '${product.stockQty} in stock' : 'Out of stock',
                    style: TextStyle(
                        color: inStock ? Colors.white54 : Colors.redAccent,
                        fontSize: 11),
                  ),

                  const Spacer(),

                  // ── Add to Cart button ─────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 34,
                    child: ElevatedButton(
                      onPressed:
                      (!inStock || _addingToCart) ? null : _handleAddToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: Colors.white12,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: _addingToCart
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                          : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.add_shopping_cart,
                              size: 14, color: Colors.white),
                          SizedBox(width: 5),
                          Text('Add to Cart',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
