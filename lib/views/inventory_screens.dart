import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/product_model.dart';
import '../../viewmodels/inventory_viewmodel.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/dashboard/stat_card_widget.dart';
import 'dashboard_screen.dart';
import 'orders_screen.dart';
import 'customers_screen.dart';
import 'employees_screen.dart';



class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1024;

    return ChangeNotifierProvider(
      create: (_) => InventoryViewModel(),
      child: Consumer<InventoryViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            backgroundColor: const Color(0xFFF5F5F5),
            appBar: AppBar(
              backgroundColor: const Color(0xFF4A2C5E),
              elevation: 2,
              leading: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              title: const Text(
                'Inventory Management',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.download_outlined, color: Colors.white),
                  tooltip: 'Export to CSV',
                  onPressed: () => vm.exportToCSV(context),
                ),
                const SizedBox(width: 16),
              ],
            ),
            drawer: _buildDrawer(context, vm),
            body: vm.isLoading
                ? const Center(child: LoadingWidget())
                : vm.errorMessage != null
                ? _buildErrorScreen(vm)
                : RefreshIndicator(
              onRefresh: vm.refresh,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isDesktop ? 32 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Inventory Overview',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildStatsSection(vm, isDesktop),
                    const SizedBox(height: 32),
                    if (vm.criticalCount > 0) ...[
                      _buildCriticalAlert(vm),
                      const SizedBox(height: 32),
                    ],
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildTabButton(context, vm, 'All Items'),
                          const SizedBox(width: 16),
                          _buildTabButton(context, vm, 'Low Stock'),
                          const SizedBox(width: 16),
                          _buildTabButton(context, vm, 'Expiring'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (vm.getFilteredProducts().isEmpty)
                      _buildEmptyState()
                    else
                      ...vm.getFilteredProducts().map(
                            (product) => _buildProductCard(product, vm),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsSection(InventoryViewModel vm, bool isDesktop) {
    final cards = [
      StatCardWidget(
        icon: Icons.inventory_2,
        title: 'In Stock',
        value: vm.inStockCount.toString(),
        subtitle: 'Available items',
        color: Colors.green,
      ),
      StatCardWidget(
        icon: Icons.trending_down,
        title: 'Low Stock',
        value: vm.lowStockCount.toString(),
        subtitle: 'Need attention',
        color: Colors.orange,
      ),
      StatCardWidget(
        icon: Icons.warning,
        title: 'Critical',
        value: vm.criticalCount.toString(),
        subtitle: 'Urgent restock',
        color: Colors.red,
      ),
    ];

    if (isDesktop) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: cards
              .map((card) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: card,
            ),
          ))
              .toList(),
        ),
      );
    } else {
      return Column(
        children: cards
            .map((card) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: card,
        ))
            .toList(),
      );
    }
  }

  Widget _buildCriticalAlert(InventoryViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Urgent Restock Required',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red),
                ),
                const SizedBox(height: 4),
                Text(
                  '${vm.criticalCount} items are critically low.',
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product, InventoryViewModel vm) {
    final double maxStock = (product.minStock * 2).toDouble();
    final double progress = maxStock > 0
        ? (product.stockQty.toDouble() / maxStock).clamp(0.0, 1.0)
        : 0.0;

    Color barColor = Colors.green;
    if (progress < 0.3) {
      barColor = Colors.red;
    } else if (progress < 0.6) {
      barColor = Colors.orange;
    }

    final daysLeft = vm.getDaysUntilExpiry(product);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.inventory_2_outlined,
                      size: 40, color: Colors.grey),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Category: ${product.category ?? 'Uncategorized'}',
                        style: TextStyle(
                            fontSize: 15, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildStockBadge(product.stockQty, product.minStock),
                          if (product.expiryDate != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: daysLeft <= 7
                                    ? Colors.red.shade100
                                    : Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                daysLeft <= 7
                                    ? 'Expires in $daysLeft days'
                                    : 'Expires ${DateFormat('MMM dd, yyyy').format(product.expiryDate!)}',
                                style: TextStyle(
                                  color: daysLeft <= 7
                                      ? Colors.red.shade800
                                      : Colors.blue.shade800,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Current: ${product.stockQty} • Minimum: ${product.minStock}',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockBadge(int current, int minRequired) {
    final status =
    current <= 0 ? 'critical' : (current <= minRequired ? 'low' : 'good');

    Color bg = Colors.green.shade100;
    Color text = Colors.green.shade800;
    String label = 'GOOD';

    if (status == 'low') {
      bg = Colors.orange.shade100;
      text = Colors.orange.shade800;
      label = 'LOW';
    } else if (status == 'critical') {
      bg = Colors.red.shade100;
      text = Colors.red.shade800;
      label = 'CRITICAL';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration:
      BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: TextStyle(
            color: text, fontSize: 13, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'No products found',
              style: TextStyle(
                fontSize: 22,
                color: Color(0xFF757575),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add products or change filter',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(InventoryViewModel vm) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 80, color: Colors.red.shade400),
            const SizedBox(height: 24),
            const Text(
              'Error loading inventory',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD32F2F),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              vm.errorMessage ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Retry', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A2C5E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: vm.refresh,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, InventoryViewModel vm) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF4A2C5E),
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/logo1.png',
                    height: 60, fit: BoxFit.contain),
                const SizedBox(height: 12),
                const Text(
                  'Bint e Yaseen',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Grocery Store',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),
          // ✅ Pass context down to drawer content for navigation
          Expanded(child: _buildDrawerContent(context, vm)),
        ],
      ),
    );
  }

  // ✅ UPDATED: Added BuildContext and wired up navigation for each item
  Widget _buildDrawerContent(BuildContext context, InventoryViewModel vm) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        _buildDrawerItem(Icons.dashboard, 'Dashboard', false, () {
          Navigator.pop(context); // close drawer first
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
          );
        }),
        _buildDrawerItem(Icons.inventory, 'Inventory', true, () {
          Navigator.pop(context); // already on this screen, just close
        }),
        _buildDrawerItem(Icons.shopping_cart, 'Orders', false, () {
          Navigator.pop(context);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OrdersScreen()),
          );
        }),
        _buildDrawerItem(Icons.warning_amber, 'Expiry System', false, () {},
            hasRedDot: true),
        _buildDrawerItem(Icons.people, 'Customers', false, () {
          Navigator.pop(context);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CustomersScreen()),
          );
        }),
        _buildDrawerItem(Icons.bar_chart, 'Reports', false, () {}),
        _buildDrawerItem(Icons.point_of_sale, 'POS', false, () {}),
        const Divider(height: 32),
        _buildDrawerItem(Icons.settings, 'Settings', false, () {}),
      ],
    );
  }

  Widget _buildDrawerItem(
      IconData icon,
      String title,
      bool selected,
      VoidCallback onTap, {
        bool hasRedDot = false,
      }) {
    return ListTile(
      leading: Icon(icon,
          color: selected ? const Color(0xFF4A2C5E) : Colors.grey.shade700),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? const Color(0xFF4A2C5E) : Colors.black87,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      selected: selected,
      selectedTileColor: const Color(0xFF4A2C5E).withOpacity(0.08),
      onTap: onTap,
      trailing: hasRedDot
          ? Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
            color: Colors.red, shape: BoxShape.circle),
      )
          : null,
    );
  }

  Widget _buildTabButton(
      BuildContext context, InventoryViewModel vm, String label) {
    final isSelected = vm.selectedTab == label;
    return GestureDetector(
      onTap: () => vm.changeTab(label),
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4A2C5E) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : Colors.grey.shade300),
          boxShadow: isSelected
              ? [
            BoxShadow(
                color:
                const Color(0xFF4A2C5E).withOpacity(0.3),
                blurRadius: 8)
          ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}