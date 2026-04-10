import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/expiry_viewmodel.dart';
import '../widgets/expiry/expiry_stat_card.dart';
import '../widgets/expiry/expiry_product_card.dart';

class ExpiryScreen extends StatefulWidget {
  const ExpiryScreen({super.key});

  @override
  State<ExpiryScreen> createState() => _ExpiryScreenState();
}

class _ExpiryScreenState extends State<ExpiryScreen> {
  late ExpiryViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ExpiryViewModel();
    _vm.init();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Consumer<ExpiryViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            appBar: AppBar(
              backgroundColor: const Color(0xFF4A2C5E),
              elevation: 2,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Expiry Management',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    'Track and manage product expiration dates',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: ElevatedButton.icon(
                    // ── pass context here ──
                    onPressed: () => vm.exportReport(context),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export Report'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A2C5E),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
            body: vm.isLoading
                ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF4A2C5E)))
                : vm.errorMessage != null
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(vm.errorMessage!,
                      style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: vm.init,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: vm.init,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stat Cards
                    Row(
                      children: [
                        Expanded(
                          child: ExpiryStatCard(
                              title: 'Expired',
                              count: vm.expiredCount,
                              color: Colors.red,
                              subtitle: 'Remove immediately'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ExpiryStatCard(
                              title: 'Expiring Today',
                              count: vm.todayCount,
                              color: Colors.orange,
                              subtitle: 'Last day to sell'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ExpiryStatCard(
                              title: 'This Week',
                              count: vm.thisWeekCount,
                              color: Colors.amber,
                              subtitle: 'Days 1–7'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ExpiryStatCard(
                              title: 'Alert Zone',
                              count: vm.alertCount,
                              color: Colors.blue,
                              subtitle: 'Days 8–30'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Valid Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: Colors.green, size: 32),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text('Valid',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green)),
                              Text(
                                  '${vm.validCount} products in good condition',
                                  style: const TextStyle(
                                      color: Colors.green)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Search Bar
                    TextField(
                      onChanged: vm.setSearchQuery,
                      decoration: InputDecoration(
                        hintText:
                        'Search products by name, category, or barcode...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tabs
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: vm.tabs
                            .map((tab) => Padding(
                          padding: const EdgeInsets.only(
                              right: 8),
                          child: FilterChip(
                            label: Text(tab),
                            selected:
                            vm.selectedTab == tab,
                            onSelected: (_) =>
                                vm.changeTab(tab),
                            backgroundColor:
                            Colors.grey.shade100,
                            selectedColor:
                            const Color(0xFF4A2C5E),
                            labelStyle: TextStyle(
                              color: vm.selectedTab == tab
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Product count
                    Text(
                      '${vm.filteredProducts.length} product(s) found',
                      style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13),
                    ),
                    const SizedBox(height: 12),

                    // Product List
                    if (vm.filteredProducts.isEmpty)
                      const Center(
                        child: Padding(
                          padding:
                          EdgeInsets.symmetric(vertical: 40),
                          child: Text('No products found',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey)),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        itemCount: vm.filteredProducts.length,
                        itemBuilder: (context, index) =>
                            ExpiryProductCard(
                                product:
                                vm.filteredProducts[index]),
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
}