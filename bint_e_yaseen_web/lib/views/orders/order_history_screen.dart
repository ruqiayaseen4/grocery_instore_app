import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/shared/app_header.dart';
import '../../widgets/shared/app_footer.dart';
import '../../models/order_model.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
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

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatOrderId(String id) {
    final suffix = id.length > 5 ? id.substring(id.length - 5) : id;
    return 'BY-$suffix';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.greenAccent;
      case 'on the way':
      case 'shipped':
        return Colors.blueAccent;
      case 'picking items':
      case 'confirmed':
        return AppColors.accent;
      case 'cancelled':
        return Colors.redAccent;
      default:
        return Colors.orange;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Icons.check_circle_outline_rounded;
      case 'on the way':
      case 'shipped':
        return Icons.local_shipping_outlined;
      case 'picking items':
      case 'confirmed':
        return Icons.inventory_2_outlined;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.hourglass_empty_rounded;
    }
  }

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
                    'Order History',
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
                else if (orderVM.orders.isEmpty)
                  SizedBox(
                    height: 400,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_bag_outlined,
                              color: Colors.white24, size: 80),
                          const SizedBox(height: 20),
                          const Text(
                            'No orders yet',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Your order history will appear here',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 14),
                          ),
                          const SizedBox(height: 28),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                                context, '/home', (route) => false),
                            icon: const Icon(Icons.storefront_outlined,
                                size: 18),
                            label: const Text('Start Shopping'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    child: Column(
                      children: orderVM.orders.map((order) {
                        return _buildOrderCard(order);
                      }).toList(),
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

  Widget _buildOrderCard(OrderModel order) {
    final currentStep = _statusToStep(order.status);
    final stepIcons = [
      Icons.shopping_bag_outlined,
      Icons.inventory_2_outlined,
      Icons.local_shipping_outlined,
      Icons.home_outlined,
    ];
    final stepLabels = ['Placed', 'Picking', 'On Way', 'Delivered'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order ${_formatOrderId(order.id)}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              color: Colors.white38, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(order.orderDate),
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color:
                    _statusColor(order.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: _statusColor(order.status)
                            .withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_statusIcon(order.status),
                          color: _statusColor(order.status), size: 13),
                      const SizedBox(width: 5),
                      Text(
                        order.status,
                        style: TextStyle(
                            color: _statusColor(order.status),
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white10, height: 1),

          // ── Items summary + total ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.items.length} item${order.items.length != 1 ? 's' : ''}',
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 13),
                ),
                Text(
                  'Total: Rs. ${order.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white10, height: 1),

          // ── Progress bar ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Order Progress',
                    style:
                    TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(
                      stepIcons.length * 2 - 1, (i) {
                    if (i.isOdd) {
                      final stepIndex = i ~/ 2;
                      final isCompleted = stepIndex < currentStep;
                      return Expanded(
                        child: Container(
                          height: 2,
                          color: isCompleted
                              ? AppColors.accent
                              : Colors.white.withOpacity(0.12),
                        ),
                      );
                    }
                    final stepIndex = i ~/ 2;
                    final isCompleted = stepIndex <= currentStep;
                    return Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppColors.primary.withOpacity(0.35)
                                : Colors.white.withOpacity(0.05),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted
                                  ? AppColors.accent
                                  : Colors.white.withOpacity(0.12),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(stepIcons[stepIndex],
                              color: isCompleted
                                  ? AppColors.accent
                                  : Colors.white24,
                              size: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(stepLabels[stepIndex],
                            style: TextStyle(
                                color: isCompleted
                                    ? Colors.white60
                                    : Colors.white24,
                                fontSize: 9)),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white10, height: 1),

          // ── View Details button ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/order-tracking',
                    arguments: order.id,
                  ),
                  icon: Icon(Icons.open_in_new_rounded,
                      color: AppColors.accent, size: 15),
                  label: Text(
                    'View Details',
                    style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}