import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/shared/app_header.dart';
import '../../widgets/shared/app_footer.dart';
import '../../models/order_model.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    final userId =
        Provider.of<AuthViewModel>(context, listen: false).currentUser?.uid;
    if (userId != null) {
      Provider.of<OrderViewModel>(context, listen: false)
          .loadUserOrders(userId);
    }
  }

  // Map status string to step index
  int _statusToStep(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0;
      case 'picking items':
      case 'confirmed':
        return 1;
      case 'on the way':
      case 'shipped':
        return 2;
      case 'delivered':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderVM = Provider.of<OrderViewModel>(context);

    // Find the specific order by ID
    final OrderModel? order = orderVM.orders.isEmpty
        ? null
        : orderVM.orders.cast<OrderModel?>().firstWhere(
          (o) => o?.id == widget.orderId,
      orElse: () => orderVM.orders.isNotEmpty ? orderVM.orders.first : null,
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,
      appBar: const AppHeader(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Page Title ──────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: const Text(
                    'Order Tracking',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (orderVM.isLoading)
                  const SizedBox(
                    height: 300,
                    child: Center(
                      child: CircularProgressIndicator(
                          color: AppColors.accent),
                    ),
                  )
                else if (order == null)
                  SizedBox(
                    height: 300,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded,
                              color: Colors.white24, size: 64),
                          const SizedBox(height: 16),
                          const Text('Order not found',
                              style: TextStyle(
                                  color: Colors.white54, fontSize: 16)),
                        ],
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    child: Column(
                      children: [
                        // ── Success Banner ────────────────────────────
                        _buildSuccessBanner(order),
                        const SizedBox(height: 24),

                        // ── Order Info Card ───────────────────────────
                        _buildOrderInfoCard(order),
                        const SizedBox(height: 24),

                        // ── Progress Tracker ──────────────────────────
                        _buildProgressTracker(order),
                        const SizedBox(height: 24),

                        // ── Items List ────────────────────────────────
                        _buildItemsList(order),
                        const SizedBox(height: 32),

                        // ── Action Buttons ────────────────────────────
                        _buildActionButtons(),
                      ],
                    ),
                  ),

                const AppFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner(OrderModel order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          // Animated check circle
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.green.withOpacity(0.4), width: 2),
            ),
            child: const Icon(Icons.check_circle_outline_rounded,
                color: Colors.greenAccent, size: 44),
          ),
          const SizedBox(height: 16),
          const Text(
            'Order Placed Successfully!',
            style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            "Thank you for your order. We'll start preparing it right away.",
            style: TextStyle(color: Colors.white54, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfoCard(OrderModel order) {
    final deliveryDate = order.orderDate.add(const Duration(days: 3));
    final deliveryStr =
        '${deliveryDate.year}-${deliveryDate.month.toString().padLeft(2, '0')}-${deliveryDate.day.toString().padLeft(2, '0')}';
    final orderId = order.id.length > 8
        ? 'BY-${order.id.substring(order.id.length - 5)}'
        : 'BY-${order.id}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _infoTile(
                  label: 'Order Number',
                  value: orderId,
                  icon: Icons.tag_rounded,
                ),
              ),
              Expanded(
                child: _infoTile(
                  label: 'Estimated Delivery',
                  value: deliveryStr,
                  icon: Icons.calendar_today_outlined,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          Row(
            children: [
              Expanded(
                child: _infoTile(
                  label: 'Delivery Time',
                  value: 'Morning Slot',
                  icon: Icons.schedule_outlined,
                ),
              ),
              Expanded(
                child: _infoTile(
                  label: 'Total Amount',
                  value: 'Rs. ${order.total.toStringAsFixed(0)}',
                  icon: Icons.payments_outlined,
                  valueColor: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white38, size: 14),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white38, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: valueColor ?? Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildProgressTracker(OrderModel order) {
    final steps = [
      {'label': 'Order Placed', 'icon': Icons.shopping_bag_outlined},
      {'label': 'Picking Items', 'icon': Icons.inventory_2_outlined},
      {'label': 'On the Way', 'icon': Icons.local_shipping_outlined},
      {'label': 'Delivered', 'icon': Icons.home_outlined},
    ];

    final currentStep = _statusToStep(order.status);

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
          Row(
            children: [
              Icon(Icons.timeline_outlined,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 10),
              const Text('Order Progress',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),

          // Steps row
          Row(
            children: List.generate(steps.length * 2 - 1, (i) {
              if (i.isOdd) {
                // Connector line
                final stepIndex = i ~/ 2;
                final isCompleted = stepIndex < currentStep;
                return Expanded(
                  child: Container(
                    height: 2,
                    color: isCompleted
                        ? AppColors.accent
                        : Colors.white.withOpacity(0.15),
                  ),
                );
              }
              final stepIndex = i ~/ 2;
              final isCompleted = stepIndex <= currentStep;
              final isCurrent = stepIndex == currentStep;
              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppColors.primary.withOpacity(0.4)
                          : Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted
                            ? AppColors.accent
                            : Colors.white.withOpacity(0.15),
                        width: isCurrent ? 2.5 : 1.5,
                      ),
                    ),
                    child: Icon(
                      steps[stepIndex]['icon'] as IconData,
                      color: isCompleted
                          ? AppColors.accent
                          : Colors.white24,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    steps[stepIndex]['label'] as String,
                    style: TextStyle(
                      color: isCompleted ? Colors.white : Colors.white38,
                      fontSize: 10,
                      fontWeight: isCurrent
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(OrderModel order) {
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
          Row(
            children: [
              Icon(Icons.receipt_long_outlined,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 10),
              const Text('Order Items',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...order.items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.shopping_basket_outlined,
                      color: AppColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      Text('Qty: ${item.quantity}',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
                Text(
                  'Rs. ${(item.price * item.quantity).toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          )),
          const Divider(color: Colors.white12, height: 8),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Text(
                'Rs. ${order.total.toStringAsFixed(0)}',
                style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, '/order-history'),
              icon: const Icon(Icons.receipt_long_outlined,
                  color: Colors.white, size: 18),
              label: const Text('My Orders',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (route) => false),
              icon: Icon(Icons.storefront_outlined,
                  color: AppColors.accent, size: 18),
              label: Text('Continue Shopping',
                  style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.accent, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}