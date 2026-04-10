import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:firedart/firedart.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../views/auth/sign_in_screen.dart';
import 'customers_screen.dart';
import 'employees_screen.dart';
import 'inventory_screens.dart';
import 'orders_screen.dart';
import 'sales_reports_screen.dart';
import 'manage_products_screen.dart';
import 'supplier_management_screen.dart';
import 'promotions_screen.dart';
import 'pos_screen.dart';
import 'expiry_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _purple = Color(0xFF4A2C5E);

  // ── User info ──────────────────────────────────────────────────────────────
  String? _userName;
  String? _userEmail;

  // ── Stats ──────────────────────────────────────────────────────────────────
  double _totalRevenue = 0.0;
  int _totalOrders = 0;
  int _lowStockItems = 0;
  int _totalCustomers = 0;
  bool _isLoadingStats = true;

  // ── Weekly chart data (Sun→Sat) ────────────────────────────────────────────
  List<double> _weeklyRevenue = List.filled(7, 0.0);
  bool _isLoadingChart = true;

  // ── Recent activity ────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _recentActivity = [];
  bool _isLoadingActivity = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _fetchAll();
  }

  // ── Load user profile ──────────────────────────────────────────────────────
  Future<void> _loadUserProfile() async {
    try {
      final authVM = Provider.of<AuthViewModel>(context, listen: false);
      if (authVM.currentUser != null) {
        setState(() {
          _userEmail = authVM.currentUser!.email;
          _userName = authVM.currentUser!.name;
        });
        return;
      }
      final user = await FirebaseAuth.instance.getUser();
      if (!mounted) return;
      final email = user.email ?? '';
      setState(() {
        _userEmail = email;
        _userName = user.displayName?.isNotEmpty == true
            ? user.displayName
            : email.split('@').first;
      });
      try {
        final doc = await Firestore.instance
            .collection('users')
            .document(user.id)
            .get();
        final name = doc['name'] as String?;
        if (name != null && name.isNotEmpty && mounted) {
          setState(() => _userName = name);
        }
      } catch (_) {}
    } catch (e) {
      debugPrint('Profile load error: $e');
      if (mounted) {
        setState(() => _userName ??= _userEmail?.split('@').first ?? 'Admin');
      }
    }
  }

  // ── Fetch everything ───────────────────────────────────────────────────────
  Future<void> _fetchAll() async {
    await Future.wait([
      _fetchStats(),
      _fetchWeeklyChart(),
      _fetchRecentActivity(),
    ]);
  }

  // ── Fetch dashboard stats ──────────────────────────────────────────────────
  Future<void> _fetchStats() async {
    setState(() => _isLoadingStats = true);
    try {
      final fs = Firestore.instance;
      final now = DateTime.now();
      final cutoff30 = now.subtract(const Duration(days: 30));
      final cutoff90 = now.subtract(const Duration(days: 90));

      // Orders (last 30 days)
      final ordersSnap = await fs.collection('orders').get();
      final recentOrders = ordersSnap.where((doc) {
        final date = _parseDate(doc['orderDate']);
        return date != null && date.isAfter(cutoff30);
      }).toList();

      final revenue = recentOrders.fold<double>(0.0, (sum, doc) {
        return sum + ((doc['totalAmount'] as num?)?.toDouble() ?? 0.0);
      });

      // Low stock products
      final productsSnap = await fs.collection('products').get();
      final lowStock = productsSnap.where((doc) {
        final stock = (doc['stockQty'] as num?)?.toInt() ?? 0;
        final min = (doc['minStock'] as num?)?.toInt() ?? 10;
        return stock <= min;
      }).length;

      // Total customers (active last 90 days)
      final customersSnap = await fs.collection('customers').get();
      final activeCustomers = customersSnap.where((doc) {
        final date = _parseDate(doc['lastOrderDate']);
        return date != null && date.isAfter(cutoff90);
      }).length;

      if (mounted) {
        setState(() {
          _totalOrders = recentOrders.length;
          _totalRevenue = revenue;
          _lowStockItems = lowStock;
          _totalCustomers = activeCustomers > 0
              ? activeCustomers
              : customersSnap.length; // fallback: total if no lastOrderDate
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      debugPrint('Stats fetch error: $e');
      if (mounted) setState(() => _isLoadingStats = false);
    }
  }

  // ── Fetch weekly chart (last 7 days revenue per day) ──────────────────────
  Future<void> _fetchWeeklyChart() async {
    setState(() => _isLoadingChart = true);
    try {
      final fs = Firestore.instance;
      final now = DateTime.now();
      final cutoff7 = now.subtract(const Duration(days: 7));

      final ordersSnap = await fs.collection('orders').get();
      final weekRevenue = List<double>.filled(7, 0.0);

      for (final doc in ordersSnap) {
        final date = _parseDate(doc['orderDate']);
        if (date == null || date.isBefore(cutoff7)) continue;
        final daysAgo = now.difference(date).inDays;
        if (daysAgo >= 0 && daysAgo < 7) {
          // index 6 = today, 0 = 6 days ago
          final idx = 6 - daysAgo;
          weekRevenue[idx] +=
              (doc['totalAmount'] as num?)?.toDouble() ?? 0.0;
        }
      }

      if (mounted) {
        setState(() {
          _weeklyRevenue = weekRevenue;
          _isLoadingChart = false;
        });
      }
    } catch (e) {
      debugPrint('Chart fetch error: $e');
      if (mounted) setState(() => _isLoadingChart = false);
    }
  }

  // ── Fetch recent activity (last 10 orders) ─────────────────────────────────
  Future<void> _fetchRecentActivity() async {
    setState(() => _isLoadingActivity = true);
    try {
      final fs = Firestore.instance;
      final ordersSnap = await fs.collection('orders').get();

      // Sort by orderDate descending
      final sorted = ordersSnap.toList()
        ..sort((a, b) {
          final da = _parseDate(a['orderDate']);
          final db = _parseDate(b['orderDate']);
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return db.compareTo(da);
        });

      final activities = sorted.take(10).map((doc) {
        final date = _parseDate(doc['orderDate']);
        final amount =
            (doc['totalAmount'] as num?)?.toDouble() ?? 0.0;
        final cashier = doc['cashier'] as String? ?? 'Staff';
        final customer =
            doc['customerName'] as String? ?? 'Walk-in';
        final method =
            doc['paymentMethod'] as String? ?? 'Cash';
        return {
          'type': 'order',
          'title': 'POS transaction completed',
          'subtitle':
          '$customer • Rs. ${NumberFormat('#,##0').format(amount.toInt())} • $method • by $cashier',
          'date': date,
          'icon': Icons.point_of_sale,
        };
      }).toList();

      if (mounted) {
        setState(() {
          _recentActivity = activities;
          _isLoadingActivity = false;
        });
      }
    } catch (e) {
      debugPrint('Activity fetch error: $e');
      if (mounted) setState(() => _isLoadingActivity = false);
    }
  }

  // ── Parse date helper ──────────────────────────────────────────────────────
  DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  // ── Time ago helper ────────────────────────────────────────────────────────
  String _timeAgo(DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d').format(date);
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
            const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final authVM = Provider.of<AuthViewModel>(context, listen: false);
      await authVM.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const SignInScreen()),
              (route) => false,
        );
      }
    }
  }

  String get _avatarInitial {
    if (_userName != null && _userName!.isNotEmpty) {
      return _userName![0].toUpperCase();
    }
    if (_userEmail != null && _userEmail!.isNotEmpty) {
      return _userEmail![0].toUpperCase();
    }
    return 'A';
  }

  String _getTodayDate() =>
      DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

  // ── Day labels for chart ───────────────────────────────────────────────────
  String _dayLabel(int index) {
    final date =
    DateTime.now().subtract(Duration(days: 6 - index));
    return DateFormat('E').format(date); // Mon, Tue …
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _purple,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
              icon: const Icon(Icons.notifications), onPressed: () {}),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(_avatarInitial,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _logout(context),
          ),
        ],
      ),

      // ── Drawer ─────────────────────────────────────────────────────────────
      drawer: _buildDrawer(context),

      // ── Body ───────────────────────────────────────────────────────────────
      body: RefreshIndicator(
        color: _purple,
        onRefresh: _fetchAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date
              Text(_getTodayDate(),
                  style: TextStyle(
                      fontSize: 15, color: Colors.grey[600])),
              const SizedBox(height: 8),

              // Welcome
              Text(
                'Welcome back, ${_userName ?? 'Admin'} ',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // ── Stat Cards ────────────────────────────────────────────
              _isLoadingStats
                  ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                      color: _purple),
                ),
              )
                  : Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Total Revenue',
                          value:
                          'Rs. ${NumberFormat('#,##0').format(_totalRevenue.toInt())}',
                          subtitle: 'Last 30 days',
                          color: Colors.green,
                          icon: Icons.attach_money,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Total Orders',
                          value: _totalOrders.toString(),
                          subtitle: 'Last 30 days',
                          color: Colors.blue,
                          icon: Icons.receipt_long,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Low Stock',
                          value: _lowStockItems.toString(),
                          subtitle: 'Items need restock',
                          color: Colors.red,
                          icon: Icons.warning_amber_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Customers',
                          value: _totalCustomers.toString(),
                          subtitle: 'Total registered',
                          color: _purple,
                          icon: Icons.people,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Weekly Sales Chart ─────────────────────────────────────
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Weekly Sales',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          Text(
                            'Rs. ${NumberFormat('#,##0').format(_weeklyRevenue.fold(0.0, (a, b) => a + b).toInt())}',
                            style: const TextStyle(
                                color: _purple,
                                fontWeight: FontWeight.bold,
                                fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _isLoadingChart
                          ? const SizedBox(
                        height: 180,
                        child: Center(
                            child: CircularProgressIndicator(
                                color: _purple)),
                      )
                          : SizedBox(
                        height: 180,
                        child: _weeklyRevenue
                            .every((v) => v == 0)
                            ? const Center(
                            child: Text(
                                'No sales data this week',
                                style: TextStyle(
                                    color: Colors.grey)))
                            : LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine:
                              false,
                              getDrawingHorizontalLine:
                                  (_) => FlLine(
                                color: Colors
                                    .grey.shade200,
                                strokeWidth: 1,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              leftTitles:
                              const AxisTitles(
                                  sideTitles:
                                  SideTitles(
                                      showTitles:
                                      false)),
                              rightTitles:
                              const AxisTitles(
                                  sideTitles:
                                  SideTitles(
                                      showTitles:
                                      false)),
                              topTitles:
                              const AxisTitles(
                                  sideTitles:
                                  SideTitles(
                                      showTitles:
                                      false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget:
                                      (val, meta) {
                                    final idx =
                                    val.toInt();
                                    if (idx < 0 ||
                                        idx > 6) {
                                      return const SizedBox
                                          .shrink();
                                    }
                                    return Padding(
                                      padding:
                                      const EdgeInsets
                                          .only(
                                          top: 6),
                                      child: Text(
                                        _dayLabel(idx),
                                        style: TextStyle(
                                            fontSize:
                                            11,
                                            color: Colors
                                                .grey
                                                .shade600),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            borderData:
                            FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _weeklyRevenue
                                    .asMap()
                                    .entries
                                    .map((e) => FlSpot(
                                    e.key.toDouble(),
                                    e.value))
                                    .toList(),
                                isCurved: true,
                                color: _purple,
                                barWidth: 3,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter:
                                      (_, __, ___, ____) =>
                                      FlDotCirclePainter(
                                        radius: 4,
                                        color: _purple,
                                        strokeWidth:
                                        2,
                                        strokeColor:
                                        Colors
                                            .white,
                                      ),
                                ),
                                belowBarData:
                                BarAreaData(
                                  show: true,
                                  color: _purple
                                      .withOpacity(0.15),
                                ),
                              ),
                            ],
                            lineTouchData:
                            LineTouchData(
                              touchTooltipData:
                              LineTouchTooltipData(
                                getTooltipItems: (spots) =>
                                    spots
                                        .map((s) =>
                                        LineTooltipItem(
                                          'Rs. ${NumberFormat('#,##0').format(s.y.toInt())}',
                                          const TextStyle(
                                              color:
                                              Colors.white,
                                              fontSize:
                                              12),
                                        ))
                                        .toList(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Quick Actions ──────────────────────────────────────────
              const Text('Quick Actions',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.1,
                children: [
                  _QuickAction(
                      icon: Icons.point_of_sale,
                      label: 'POS',
                      color: Colors.indigo,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const POSScreen()))),
                  _QuickAction(
                      icon: Icons.inventory,
                      label: 'Inventory',
                      color: Colors.teal,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const InventoryScreen()))),
                  _QuickAction(
                      icon: Icons.shopping_cart,
                      label: 'Orders',
                      color: Colors.orange,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const OrdersScreen()))),
                  _QuickAction(
                      icon: Icons.bar_chart,
                      label: 'Reports',
                      color: Colors.green,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const SalesReportsScreen()))),
                ],
              ),

              const SizedBox(height: 24),

              // ── Recent Activity ────────────────────────────────────────
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Recent Activity',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          TextButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                    const OrdersScreen())),
                            child: const Text('View All',
                                style: TextStyle(color: _purple)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _isLoadingActivity
                          ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(
                              color: _purple),
                        ),
                      )
                          : _recentActivity.isEmpty
                          ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No recent activity',
                            style: TextStyle(
                                color: Colors.grey),
                          ),
                        ),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        itemCount:
                        _recentActivity.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item =
                          _recentActivity[index];
                          final date = item['date']
                          as DateTime?;
                          return ListTile(
                            contentPadding:
                            const EdgeInsets.symmetric(
                                vertical: 4),
                            leading: CircleAvatar(
                              backgroundColor:
                              _purple.withOpacity(0.1),
                              child: Icon(
                                item['icon'] as IconData,
                                color: _purple,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              item['title'] as String,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                  FontWeight.w600),
                            ),
                            subtitle: Text(
                              item['subtitle'] as String,
                              style: TextStyle(
                                  fontSize: 12,
                                  color:
                                  Colors.grey[600]),
                            ),
                            trailing: Text(
                              _timeAgo(date),
                              style: TextStyle(
                                  fontSize: 11,
                                  color:
                                  Colors.grey[500]),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Drawer ─────────────────────────────────────────────────────────────────
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: _purple),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/logo1.png', height: 56),
                const SizedBox(height: 10),
                const Text('Bint e Yaseen',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const Text('Grocery Store',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          _drawerItem(context, Icons.dashboard, 'Dashboard',
              selected: true, onTap: () => Navigator.pop(context)),
          _drawerItem(context, Icons.inventory, 'Inventory',
              onTap: () => _nav(context, const InventoryScreen())),
          _drawerItem(
              context, Icons.manage_accounts, 'Manage Products',
              onTap: () =>
                  _nav(context, const ManageProductsScreen())),
          _drawerItem(
              context, Icons.shopping_cart, 'Orders',
              onTap: () => _nav(context, const OrdersScreen())),
          _drawerItem(
              context, Icons.local_shipping, 'Supplier Management',
              onTap: () =>
                  _nav(context, const SupplierManagementScreen())),
          _drawerItem(
              context, Icons.local_offer, 'Promotions & Offers',
              onTap: () =>
                  _nav(context, const PromotionsScreen())),
          _drawerItem(
              context, Icons.warning, 'Expiry System',
              badge: true,
              onTap: () => _nav(context, const ExpiryScreen())),
          _drawerItem(
              context, Icons.people_outline, 'Customers',
              onTap: () =>
                  _nav(context, const CustomersScreen())),
          _drawerItem(context, Icons.group, 'Employees',
              onTap: () =>
                  _nav(context, const EmployeesScreen())),
          _drawerItem(context, Icons.bar_chart, 'Reports',
              onTap: () =>
                  _nav(context, const SalesReportsScreen())),
          _drawerItem(
              context, Icons.point_of_sale, 'POS',
              onTap: () => _nav(context, const POSScreen())),
          const Divider(),
          _drawerItem(context, Icons.logout, 'Logout',
              color: Colors.red,
              onTap: () {
                Navigator.pop(context);
                _logout(context);
              }),
        ],
      ),
    );
  }

  void _nav(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _drawerItem(
      BuildContext context,
      IconData icon,
      String title, {
        bool selected = false,
        bool badge = false,
        Color? color,
        required VoidCallback onTap,
      }) {
    final c = color ?? _purple;
    return ListTile(
      leading: Icon(icon, color: c),
      title: Text(title,
          style: TextStyle(
              color: c,
              fontWeight: selected
                  ? FontWeight.bold
                  : FontWeight.normal)),
      selected: selected,
      selectedTileColor: _purple.withOpacity(0.08),
      trailing: badge
          ? const Icon(Icons.circle, color: Colors.red, size: 10)
          : null,
      onTap: onTap,
    );
  }
}

// ── Stat Card Widget ──────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey[600])),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(icon, color: color, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(fontSize: 11, color: color)),
          ],
        ),
      ),
    );
  }
}

// ── Quick Action Widget ───────────────────────────────────────────────────────
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}