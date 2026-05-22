import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../widgets/shared/app_header.dart';
import '../../widgets/shared/app_footer.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId =
          Provider.of<AuthViewModel>(context, listen: false).currentUser?.uid;
      if (userId != null) {
        Provider.of<CartViewModel>(context, listen: false).loadCart(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartVM = Provider.of<CartViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context);
    final userId = authVM.currentUser?.uid ?? '';
    final isMobile = ResponsiveHelper.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,

      // ── Same header as Home ─────────────────────────────────────────────
      appBar: const AppHeader(),

      body: cartVM.isLoading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
        child: Column(
          children: [
            // ── Page Title ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shopping Cart',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!cartVM.isEmpty)
                    TextButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: const Color(0xFF1E1B3A),
                            title: const Text('Clear Cart',
                                style: TextStyle(color: Colors.white)),
                            content: const Text(
                                'Remove all items from cart?',
                                style:
                                TextStyle(color: Colors.white70)),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('Cancel',
                                    style: TextStyle(
                                        color: Colors.white54)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red),
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) cartVM.clearCart();
                      },
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 18),
                      label: const Text('Clear Cart',
                          style: TextStyle(
                              color: Colors.redAccent, fontSize: 13)),
                    ),
                ],
              ),
            ),

            // ── Empty Cart ──────────────────────────────────────────
            if (cartVM.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 80),
                child: Column(
                  children: [
                    Icon(Icons.shopping_cart_outlined,
                        size: 80,
                        color: Colors.white.withOpacity(0.15)),
                    const SizedBox(height: 16),
                    const Text(
                      'Your cart is empty',
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 18,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add some products to get started',
                      style: TextStyle(
                          color: Colors.white30, fontSize: 14),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(
                              context, '/home'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.storefront_outlined),
                      label: const Text('Continue Shopping',
                          style: TextStyle(fontSize: 15)),
                    ),
                  ],
                ),
              )
            else ...[
              // ── Cart Content ──────────────────────────────────────
              isMobile
                  ? _buildMobileLayout(cartVM, userId)
                  : _buildDesktopLayout(cartVM, userId),
            ],

            const SizedBox(height: 40),

            // ── Same footer as Home ─────────────────────────────────
            const AppFooter(),
          ],
        ),
      ),
    );
  }

  // ── Mobile: stacked layout ──────────────────────────────────────────────
  Widget _buildMobileLayout(CartViewModel cartVM, String userId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildCartItems(cartVM, userId),
          const SizedBox(height: 16),
          _buildOrderSummary(cartVM),
        ],
      ),
    );
  }

  // ── Desktop: side by side layout ────────────────────────────────────────
  Widget _buildDesktopLayout(CartViewModel cartVM, String userId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cart items — takes more space
          Expanded(
            flex: 3,
            child: _buildCartItems(cartVM, userId),
          ),
          const SizedBox(width: 24),
          // Order summary — fixed width on right
          Expanded(
            flex: 2,
            child: _buildOrderSummary(cartVM),
          ),
        ],
      ),
    );
  }

  // ── Cart Items List ─────────────────────────────────────────────────────
  Widget _buildCartItems(CartViewModel cartVM, String userId) {
    return Column(
      children: cartVM.cart!.items.map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: item.imageUrl != null &&
                    item.imageUrl!.startsWith('http')
                    ? Image.network(
                  item.imageUrl!,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _imagePlaceholder(),
                )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 14),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.category != null) ...[
                      const SizedBox(height: 2),
                      Text(item.category!,
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 12)),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Rs. ${(item.price * item.quantity).toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                    Text(
                      'Rs. ${item.price.toStringAsFixed(0)} each',
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),

              // Quantity Controls + Delete
              Column(
                children: [
                  // Delete button
                  IconButton(
                    onPressed: () =>
                        cartVM.removeItem(item.productId, userId),
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(height: 8),
                  // Quantity row
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _qtyButton(
                          icon: Icons.remove,
                          onTap: () {
                            if (item.quantity > 1) {
                              cartVM.updateQuantity(
                                  item.productId, item.quantity - 1, userId);
                            } else {
                              cartVM.removeItem(item.productId, userId);
                            }
                          },
                        ),
                        Padding(
                          padding:
                          const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15),
                          ),
                        ),
                        _qtyButton(
                          icon: Icons.add,
                          onTap: () => cartVM.updateQuantity(
                              item.productId, item.quantity + 1, userId),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ── Order Summary Card ──────────────────────────────────────────────────
  Widget _buildOrderSummary(CartViewModel cartVM) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _summaryRow('Subtotal',
              'Rs. ${cartVM.subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          _summaryRow('Delivery Fee', 'Free',
              valueColor: Colors.greenAccent),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Colors.white12),
          ),
          _summaryRow(
            'Total',
            'Rs. ${cartVM.total.toStringAsFixed(0)}',
            isBold: true,
            valueColor: AppColors.accent,
          ),
          const SizedBox(height: 20),

          // Proceed to Checkout
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, '/checkout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text(
                'Proceed to Checkout',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Continue Shopping
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/home'),
              style: OutlinedButton.styleFrom(
                side:
                BorderSide(color: Colors.white.withOpacity(0.25)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'Continue Shopping',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────
  Widget _qtyButton(
      {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, color: Colors.white70, size: 18),
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isBold ? Colors.white : Colors.white60,
                fontSize: isBold ? 16 : 14,
                fontWeight:
                isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: valueColor ??
                    (isBold ? Colors.white : Colors.white70),
                fontSize: isBold ? 18 : 14,
                fontWeight:
                isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 70,
      height: 70,
      color: Colors.white10,
      child: const Icon(Icons.image_outlined,
          color: Colors.white30, size: 30),
    );
  }
}