import 'package:firedart/firedart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'dashboard_screen.dart';
import 'inventory_screens.dart';
import '../views/auth/sign_in_screen.dart';

class OrdersScreen extends StatefulWidget {
  final String? customerId;
  const OrdersScreen({super.key, this.customerId});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedFilter = 'All';
  final List<String> _filterOptions = [
    'All', 'Pending', 'Picking', 'Packing', 'Completed'
  ];

  final Firestore _firestore = Firestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _userName = 'User';
  String _userEmail = '';

  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadOrders();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      if (!_auth.isSignedIn) return;
      final uid = _auth.userId;
      setState(() => _userEmail = uid);

      final doc =
      await _firestore.collection('users').document(uid).get();
      if (mounted) {
        setState(() {
          _userName = doc.map['name'] as String? ?? 'User';
          _userEmail = doc.map['email'] as String? ?? uid;
        });
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      List<Document> docs;
      if (widget.customerId != null) {
        docs = await _firestore
            .collection('orders')
            .where('customerId', isEqualTo: widget.customerId)
            .get();
      } else {
        docs = await _firestore.collection('orders').get();
      }

      final orders = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['_docId'] = doc.id;
        return data;
      }).toList();

      // Sort by createdAt descending
      orders.sort((a, b) {
        final aDate = a['createdAt']?.toString() ?? '';
        final bDate = b['createdAt']?.toString() ?? '';
        return bDate.compareTo(aDate);
      });

      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading orders: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    try {
      _auth.signOut();
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const SignInScreen()));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Logout failed: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _updateOrderStatus(String docId, String newStatus) async {
    try {
      await _firestore.collection('orders').document(docId).update({
        'status': newStatus,
        'updatedAt': DateTime.now().toIso8601String(),
        'updatedBy': _userEmail,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to $newStatus'),
            backgroundColor: Colors.green,
          ),
        );
        _loadOrders();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _deleteOrder(String docId, dynamic orderId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Order'),
        content:
        Text('Are you sure you want to delete order #$orderId?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _firestore.collection('orders').document(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Order deleted'),
            backgroundColor: Colors.green),
      );
      _loadOrders();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // Parse createdAt which is stored as ISO8601 string
  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  void _viewOrderDetails(String docId, Map<String, dynamic> orderData) {
    final status =
        (orderData['status'] as String?)?.toLowerCase() ?? 'pending';
    List<dynamic> items = [];
    if (orderData['items'] is List) {
      items = orderData['items'] as List;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Order #${orderData['orderId'] ?? '—'}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A2C5E),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildDetailRow(
                  'Customer', orderData['customerName'] ?? '—'),
              _buildDetailRow('Phone',
                  orderData['customerPhone']?.toString() ?? '—'),
              _buildDetailRow(
                  'Address', orderData['deliveryAddress'] ?? '—'),
              _buildDetailRow(
                  'Order Type', orderData['orderType'] ?? '—'),
              _buildDetailRow(
                'Total Amount',
                'Rs. ${_parseTotal(orderData['total']).toStringAsFixed(0)}',
              ),
              _buildDetailRow('Status', orderData['status'] ?? '—'),
              _buildDetailRow(
                'Order Date',
                _parseDate(orderData['createdAt']) != null
                    ? DateFormat('MMMM d, yyyy • hh:mm a')
                    .format(_parseDate(orderData['createdAt'])!)
                    : '—',
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),
              const Text('Order Items:',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A2C5E))),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No items found',
                      style: TextStyle(color: Colors.grey)),
                )
              else
                ...items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value as Map<String, dynamic>;
                  final itemName = item['name'] ?? '—';
                  final itemPrice = _parseNumber(item['price']);
                  final itemQty = _parseNumber(item['qty']);
                  final itemTotal = itemPrice * itemQty;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4A2C5E)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text('${index + 1}',
                                style: const TextStyle(
                                    color: Color(0xFF4A2C5E),
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(itemName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15)),
                              const SizedBox(height: 4),
                              Text(
                                'Rs. ${itemPrice.toStringAsFixed(0)} × $itemQty',
                                style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Rs. ${itemTotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF4A2C5E)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              const SizedBox(height: 24),
              const Text('Update Status:',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A2C5E))),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (status != 'pending')
                    _buildStatusButton('Pending', Colors.orange, () {
                      _updateOrderStatus(docId, 'pending');
                      Navigator.pop(context);
                    }),
                  if (status != 'picking')
                    _buildStatusButton('Picking', Colors.blue, () {
                      _updateOrderStatus(docId, 'picking');
                      Navigator.pop(context);
                    }),
                  if (status != 'packing')
                    _buildStatusButton('Packing', Colors.purple, () {
                      _updateOrderStatus(docId, 'packing');
                      Navigator.pop(context);
                    }),
                  if (status != 'completed')
                    _buildStatusButton('Completed', Colors.green, () {
                      _updateOrderStatus(docId, 'completed');
                      Navigator.pop(context);
                    }),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.red),
                  label: const Text('Delete Order',
                      style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _deleteOrder(docId, orderData['orderId']);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _parseTotal(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }

  double _parseNumber(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Widget _buildStatusButton(
      String label, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      child: Text(label),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    bool hasNotification = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: selected
            ? Colors.white.withOpacity(0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white, size: 24),
        title: Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500)),
        trailing: hasNotification
            ? Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
              color: Colors.red, shape: BoxShape.circle),
        )
            : null,
        selected: selected,
        onTap: onTap,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) =>
            setState(() => _selectedFilter = label),
        backgroundColor: Colors.grey.shade100,
        selectedColor: const Color(0xFF4A2C5E),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        padding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: color)),
          const SizedBox(height: 4),
          Text(title,
              style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildOrderCard(String docId, Map<String, dynamic> data) {
    final total = _parseTotal(data['total']);
    final items = data['items'];
    int itemCount = 0;
    if (items is List) itemCount = items.length;

    final status =
        (data['status'] as String?)?.toLowerCase() ?? 'pending';
    Color statusColor = const Color(0xFFFFA726);
    String statusLabel = 'pending';

    switch (status) {
      case 'completed':
        statusColor = const Color(0xFF66BB6A);
        statusLabel = 'completed';
        break;
      case 'picking':
      case 'in progress':
        statusColor = const Color(0xFF42A5F5);
        statusLabel = 'picking';
        break;
      case 'packing':
        statusColor = const Color(0xFF9C27B0);
        statusLabel = 'packing';
        break;
      default:
        statusColor = const Color(0xFFFFA726);
        statusLabel = 'pending';
    }

    final createdAt = _parseDate(data['createdAt']);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () => _viewOrderDetails(docId, data),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                      const Color(0xFF4A2C5E).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.shopping_bag_outlined,
                        color: Color(0xFF4A2C5E), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${data['orderId'] ?? '—'}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4A2C5E)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          createdAt != null
                              ? DateFormat('yyyy-MM-dd hh:mm a')
                              .format(createdAt)
                              : '—',
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(statusLabel,
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Text('Customer',
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(height: 4),
              Text(data['customerName'] ?? '—',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$itemCount items',
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500)),
                  Text('Rs. ${total.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A2C5E))),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _viewOrderDetails(docId, data),
                  icon: const Icon(Icons.visibility_outlined,
                      size: 18),
                  label: const Text('View Details →'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4A2C5E),
                    side: const BorderSide(color: Color(0xFF4A2C5E)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding:
                    const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF4A2C5E),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset('assets/logo1.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.store,
                              size: 40,
                              color: Color(0xFF4A2C5E))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Bint e Yaseen',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Grocery Store',
                      style: TextStyle(
                          color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildNavItem(
                    title: 'Dashboard',
                    icon: Icons.dashboard,
                    selected: false,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const DashboardScreen()));
                    },
                  ),
                  _buildNavItem(
                    title: 'Inventory',
                    icon: Icons.inventory_2_outlined,
                    selected: false,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const InventoryScreen()));
                    },
                  ),
                  _buildNavItem(
                    title: 'Orders',
                    icon: Icons.shopping_cart_outlined,
                    selected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildNavItem(
                    title: 'Customers',
                    icon: Icons.people_outline,
                    selected: false,
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildNavItem(
                    title: 'Reports',
                    icon: Icons.bar_chart_outlined,
                    selected: false,
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildNavItem(
                    title: 'POS',
                    icon: Icons.point_of_sale_outlined,
                    selected: false,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildNavItem(
              title: 'Settings',
              icon: Icons.settings_outlined,
              selected: false,
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Apply filter
    var filtered = _orders.where((data) {
      final status =
      (data['status'] as String? ?? '').toLowerCase();
      switch (_selectedFilter) {
        case 'Pending':
          return status == 'pending';
        case 'Picking':
          return status == 'picking' || status == 'in progress';
        case 'Packing':
          return status == 'packing';
        case 'Completed':
          return status == 'completed';
        default:
          return true;
      }
    }).toList();

    // Apply search
    final search = _searchController.text.trim().toLowerCase();
    if (search.isNotEmpty) {
      filtered = filtered.where((data) {
        final id =
        (data['orderId'] ?? '').toString().toLowerCase();
        final name =
        (data['customerName'] ?? '').toString().toLowerCase();
        return id.contains(search) || name.contains(search);
      }).toList();
    }

    // Stats
    final pending = _orders
        .where((d) =>
    (d['status'] as String? ?? '').toLowerCase() ==
        'pending')
        .length;
    final inProgress = _orders
        .where((d) {
      final s = (d['status'] as String? ?? '').toLowerCase();
      return s == 'picking' || s == 'in progress';
    })
        .length;
    final completed = _orders
        .where((d) =>
    (d['status'] as String? ?? '').toLowerCase() ==
        'completed')
        .length;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A2C5E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () =>
              _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Orders',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadOrders,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: Colors.white),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(
                _userName.isNotEmpty
                    ? _userName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(
            icon:
            const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(
              color: Color(0xFF4A2C5E)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText:
                  'Search order ID or customer...',
                  prefixIcon: Icon(Icons.search,
                      color: Color(0xFF4A2C5E)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: _buildStatCard('Pending',
                        pending.toString(),
                        const Color(0xFFFFA726))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatCard('In Progress',
                        inProgress.toString(),
                        const Color(0xFF42A5F5))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatCard('Completed',
                        completed.toString(),
                        const Color(0xFF66BB6A))),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _filterOptions
                    .map(_buildFilterChip)
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            if (filtered.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(60),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 80,
                          color: Colors.grey.shade300),
                      const SizedBox(height: 24),
                      const Text('No orders found',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight:
                              FontWeight.w600)),
                      const SizedBox(height: 12),
                      Text(
                        _selectedFilter == 'All'
                            ? 'Orders will appear here once placed.'
                            : 'No orders with "$_selectedFilter" status.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filtered.map((data) {
                final docId = data['_docId'] as String;
                return _buildOrderCard(docId, data);
              }).toList(),
          ],
        ),
      ),
    );
  }
}