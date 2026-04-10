// ═══════════════════════════════════════════════════════════════════════════
// sales_reports_screen.dart  –  FIXED (firedart)
// ═══════════════════════════════════════════════════════════════════════════
// CHANGES:
//  • Removed: cloud_firestore (FirebaseFirestore, Timestamp, QuerySnapshot)
//  • Added:   firedart (Firestore, Document)
//  • Dates stored/read as ISO-8601 Strings
//  • Queries manually filter by date (firedart has limited where support)
// ═══════════════════════════════════════════════════════════════════════════

import 'dart:io';
import 'package:csv/csv.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firedart/firedart.dart'; // ✅ FIX

class SalesReportsScreen extends StatefulWidget {
  const SalesReportsScreen({super.key});
  @override
  State<SalesReportsScreen> createState() => _SalesReportsScreenState();
}

class _SalesReportsScreenState extends State<SalesReportsScreen> {
  final Firestore _firestore = Firestore.instance; // ✅ FIX

  static const Color primaryColor = Color(0xFF4A2C5E);
  static const Color accentColor  = Color(0xFF9C27B0);

  String _selectedDateRange = 'This Week';
  final List<String> _dateRanges = [
    'This Week', 'Last Week', 'This Month', 'Last Month'
  ];
  String _selectedTab = 'Sales';

  double totalRevenue = 0.0;
  int    totalOrders  = 0;
  double revenueChange = 0.0;
  double ordersChange  = 0.0;

  List<FlSpot>              weeklySalesSpots = [];
  List<Map<String, dynamic>> dailySummary   = [];
  List<Map<String, dynamic>> topProducts    = [];
  List<Map<String, dynamic>> topCategories  = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // ✅ FIX: parse date from ISO string stored by firedart
  DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  (DateTime start, DateTime end) _getRange(String range) {
    final now = DateTime.now();
    switch (range) {
      case 'This Week':
        return (now.subtract(Duration(days: now.weekday - 1)), now);
      case 'Last Week':
        final s = now.subtract(Duration(days: now.weekday + 6));
        return (s, s.add(const Duration(days: 6)));
      case 'This Month':
        return (DateTime(now.year, now.month, 1), now);
      case 'Last Month':
        return (
        DateTime(now.year, now.month - 1, 1),
        DateTime(now.year, now.month, 0),
        );
      default:
        return (DateTime(now.year, now.month - 1, 1),
        DateTime(now.year, now.month, 0));
    }
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);

    final (startDate, endDate) = _getRange(_selectedDateRange);
    final durationDays = endDate.difference(startDate).inDays;
    final prevStart = startDate.subtract(Duration(days: durationDays + 1));
    final prevEnd   = startDate.subtract(const Duration(days: 1));

    try {
      // ✅ FIX: fetch all orders, filter manually (firedart has limited where)
      final allDocs = await _firestore.collection('orders').get();

      final currentOrders = allDocs.where((d) {
        final dt = _parseDate(d['orderDate']);
        return dt != null &&
            dt.isAfter(startDate.subtract(const Duration(days: 1))) &&
            dt.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();

      final prevOrders = allDocs.where((d) {
        final dt = _parseDate(d['orderDate']);
        return dt != null &&
            dt.isAfter(prevStart.subtract(const Duration(days: 1))) &&
            dt.isBefore(prevEnd.add(const Duration(days: 1)));
      }).toList();

      totalOrders  = currentOrders.length;
      totalRevenue = currentOrders.fold(0.0, (sum, d) =>
      sum + ((d['totalAmount'] as num?)?.toDouble() ?? 0.0));

      final prevCount   = prevOrders.length;
      final prevRevenue = prevOrders.fold(0.0, (sum, d) =>
      sum + ((d['totalAmount'] as num?)?.toDouble() ?? 0.0));

      revenueChange = prevRevenue > 0
          ? (totalRevenue - prevRevenue) / prevRevenue * 100
          : 0;
      ordersChange = prevCount > 0
          ? (totalOrders - prevCount) / prevCount * 100
          : 0;

      // Weekly spots & daily summary
      weeklySalesSpots = [];
      dailySummary     = [];

      for (int i = 0; i < 7; i++) {
        final day = startDate.add(Duration(days: i));
        final dayOrders = currentOrders.where((d) {
          final dt = _parseDate(d['orderDate']);
          return dt != null &&
              dt.year == day.year &&
              dt.month == day.month &&
              dt.day == day.day;
        }).toList();

        final dayRevenue = dayOrders.fold(0.0, (sum, d) =>
        sum + ((d['totalAmount'] as num?)?.toDouble() ?? 0.0));

        weeklySalesSpots.add(FlSpot(i.toDouble(), dayRevenue));
        dailySummary
            .add({'day': DateFormat('EEE').format(day), 'revenue': dayRevenue});
      }

      // Top products
      final Map<String, int> productSales = {};
      for (var d in currentOrders) {
        final products = d['products'] as List<dynamic>? ?? [];
        for (var p in products) {
          final pData = p as Map<String, dynamic>;
          final name = pData['name'] ?? 'Unnamed';
          final qty  = (pData['quantity'] as num?)?.toInt() ?? 0;
          productSales[name] = (productSales[name] ?? 0) + qty;
        }
      }
      topProducts = productSales.entries
          .map((e) => {'name': e.key, 'sales': e.value})
          .toList()
        ..sort((a, b) => (b['sales'] as int).compareTo(a['sales'] as int));
      topProducts = topProducts.take(5).toList();

      // Top categories
      final Map<String, double> categoryRevenue = {};
      for (var d in currentOrders) {
        final products = d['products'] as List<dynamic>? ?? [];
        for (var p in products) {
          final pData    = p as Map<String, dynamic>;
          final category = pData['category'] ?? 'Uncategorized';
          final price    = (pData['price'] as num?)?.toDouble() ?? 0.0;
          final qty      = (pData['quantity'] as num?)?.toInt() ?? 0;
          categoryRevenue[category] =
              (categoryRevenue[category] ?? 0.0) + (price * qty);
        }
      }
      topCategories = categoryRevenue.entries
          .map((e) => {'category': e.key, 'revenue': e.value})
          .toList()
        ..sort((a, b) =>
            (b['revenue'] as double).compareTo(a['revenue'] as double));
      topCategories = topCategories.take(5).toList();

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Reports fetch error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportReport() async {
    try {
      final (startDate, endDate) = _getRange(_selectedDateRange);

      final allDocs = await _firestore.collection('orders').get();
      final filtered = allDocs.where((d) {
        final dt = _parseDate(d['orderDate']);
        return dt != null &&
            dt.isAfter(startDate.subtract(const Duration(days: 1))) &&
            dt.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();

      if (filtered.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('No orders found in selected period')),
          );
        }
        return;
      }

      final List<List<dynamic>> rows = [
        ['Order ID', 'Customer Name', 'Date', 'Total (Rs.)', 'Status', 'Items Count'],
      ];

      for (var d in filtered) {
        final orderDateRaw = d['orderDate'];
        String orderDateStr = '-';
        final dt = _parseDate(orderDateRaw);
        if (dt != null) {
          orderDateStr = DateFormat('yyyy-MM-dd HH:mm').format(dt);
        }
        final total      = (d['totalAmount'] as num?)?.toDouble() ?? 0.0;
        final itemsCount = (d['items'] as List?)?.length ?? 0;
        final status     = d['status'] ?? 'N/A';

        rows.add([
          d.id,
          d['customerName'] ?? 'N/A',
          orderDateStr,
          total.toStringAsFixed(2),
          status,
          itemsCount,
        ]);
      }

      final csvData  = const ListToCsvConverter().convert(rows);
      final dir      = await getApplicationDocumentsDirectory();
      final ts       = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${dir.path}/sales_report_$ts.csv';
      await File(filePath).writeAsString(csvData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report saved to:\n$filePath'),
            duration: const Duration(seconds: 8),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Export error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to save report: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sales Reports',
                style: TextStyle(color: Colors.white, fontSize: 20)),
            Text('Analytics & Insights',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: _exportReport,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Cards
            Row(
              children: [
                Expanded(
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius:
                                BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                  Icons.attach_money,
                                  color: Colors.green,
                                  size: 24),
                            ),
                            const SizedBox(width: 8),
                            Text('Total\nRevenue',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600])),
                          ]),
                          const SizedBox(height: 12),
                          Text(
                            'Rs. ${NumberFormat('#,##0', 'en_US').format(totalRevenue.toInt())}',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${revenueChange >= 0 ? '+' : ''}${revenueChange.toStringAsFixed(1)}% from last period',
                            style: TextStyle(
                              fontSize: 11,
                              color: revenueChange >= 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius:
                                BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                  Icons.trending_up,
                                  color: Colors.blue,
                                  size: 24),
                            ),
                            const SizedBox(width: 8),
                            Text('Total Orders',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600])),
                          ]),
                          const SizedBox(height: 12),
                          Text(totalOrders.toString(),
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            '${ordersChange >= 0 ? '+' : ''}${ordersChange.toStringAsFixed(1)}% from last period',
                            style: TextStyle(
                              fontSize: 11,
                              color: ordersChange >= 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Date range selector
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    color: primaryColor, size: 20),
                const SizedBox(width: 8),
                const Text('Date Range',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12),
                  decoration: BoxDecoration(
                    border:
                    Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedDateRange,
                    underline: const SizedBox(),
                    items: _dateRanges
                        .map((r) => DropdownMenuItem(
                        value: r, child: Text(r)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(
                                () => _selectedDateRange = val);
                        _fetchData();
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTabButton('Sales'),
                  const SizedBox(width: 12),
                  _buildTabButton('Categories'),
                  const SizedBox(width: 12),
                  _buildTabButton('Top Products'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            if (_selectedTab == 'Sales') ...[
              const Text('Weekly Sales Trend',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 220,
                    child: weeklySalesSpots.isEmpty
                        ? const Center(
                        child:
                        Text('No data available'))
                        : LineChart(LineChartData(
                      gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false),
                      titlesData: const FlTitlesData(
                          show: true),
                      borderData:
                      FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: weeklySalesSpots,
                          isCurved: true,
                          color: primaryColor,
                          barWidth: 3,
                          dotData: const FlDotData(
                              show: true),
                        ),
                      ],
                    )),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Daily Summary',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: dailySummary.map((day) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(day['day'],
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight:
                                    FontWeight.w500)),
                            Text(
                              'Rs. ${NumberFormat('#,##0', 'en_US').format((day['revenue'] as double).toInt())}',
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight:
                                  FontWeight.w600),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],

            if (_selectedTab == 'Categories') ...[
              const Text('Top Categories',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 250,
                    child: topCategories.isEmpty
                        ? const Center(
                        child: Text('No data available'))
                        : BarChart(BarChartData(
                      alignment:
                      BarChartAlignment.spaceAround,
                      maxY: topCategories.isNotEmpty
                          ? (topCategories
                          .map((e) => e[
                      'revenue'] as double)
                          .reduce((a, b) =>
                      a > b ? a : b) *
                          1.2)
                          : 100,
                      barTouchData:
                      BarTouchData(enabled: false),
                      titlesData: const FlTitlesData(
                          show: true),
                      gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false),
                      borderData:
                      FlBorderData(show: false),
                      barGroups: topCategories
                          .asMap()
                          .entries
                          .map((e) => BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: e.value[
                            'revenue']
                            as double,
                            color: primaryColor,
                            width: 20,
                            borderRadius:
                            const BorderRadius
                                .vertical(
                                top: Radius
                                    .circular(
                                    6)),
                          ),
                        ],
                      ))
                          .toList(),
                    )),
                  ),
                ),
              ),
            ],

            if (_selectedTab == 'Top Products') ...[
              const Text('Top Selling Products',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 250,
                    child: topProducts.isEmpty
                        ? const Center(
                        child: Text('No data available'))
                        : BarChart(BarChartData(
                      alignment:
                      BarChartAlignment.spaceAround,
                      maxY: topProducts.isNotEmpty
                          ? ((topProducts
                          .map((e) => e['sales']
                      as int)
                          .reduce((a, b) =>
                      a > b ? a : b)) *
                          1.2)
                          .toDouble()
                          : 100,
                      barTouchData:
                      BarTouchData(enabled: false),
                      titlesData: const FlTitlesData(
                          show: true),
                      gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false),
                      borderData:
                      FlBorderData(show: false),
                      barGroups: topProducts
                          .asMap()
                          .entries
                          .map((e) => BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: (e.value['sales']
                            as int)
                                .toDouble(),
                            color: primaryColor,
                            width: 20,
                            borderRadius:
                            const BorderRadius
                                .vertical(
                                top: Radius
                                    .circular(
                                    6)),
                          ),
                        ],
                      ))
                          .toList(),
                    )),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.download,
                    color: Colors.white),
                label: const Text('Export Full Report',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                ),
                onPressed: _exportReport,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label) {
    final isSelected = _selectedTab == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = label),
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : Colors.grey.shade300),
          boxShadow: isSelected
              ? [
            BoxShadow(
                color: primaryColor.withOpacity(0.3),
                blurRadius: 8)
          ]
              : null,
        ),
        child: Text(label,
            style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}