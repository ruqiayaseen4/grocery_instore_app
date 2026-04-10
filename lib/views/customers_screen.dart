import 'package:firedart/firedart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'dashboard_screen.dart';
import 'inventory_screens.dart';
import 'orders_screen.dart';
import 'pos_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen>
    with SingleTickerProviderStateMixin {
  final Firestore _firestore = Firestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;

  late TabController _tabController;

  static const Color primaryColor = Color(0xFF4A2C5E);
  static const Color greenAccent = Color(0xFF4CAF50);

  // Tier thresholds (totalSpent)
  static const double goldThreshold = 500;
  static const double platinumThreshold = 2000;

  // Tier definitions
  static const Map<String, Map<String, dynamic>> tierConfig = {
    'Silver': {
      'color': Color(0xFF9E9E9E),
      'bgColor': Color(0xFFF5F5F5),
      'pointsRate': 1.0,
      'discount': 2,
      'icon': Icons.star_border,
      'benefits': [
        '1 point per Rs.1 spent',
        '2% discount on all purchases',
        'Birthday bonus points',
        'Member-only promotions',
      ],
    },
    'Gold': {
      'color': Color(0xFFFFC107),
      'bgColor': Color(0xFFFFF8E1),
      'pointsRate': 1.5,
      'discount': 5,
      'icon': Icons.workspace_premium,
      'benefits': [
        '1.5 points per Rs.1 spent',
        '5% discount on all purchases',
        'Priority customer support',
        'Early access to sales',
        'Free delivery on orders over Rs.50',
      ],
    },
    'Platinum': {
      'color': Color(0xFF9C27B0),
      'bgColor': Color(0xFFF3E5F5),
      'pointsRate': 2.0,
      'discount': 10,
      'icon': Icons.diamond,
      'benefits': [
        '2 points per Rs.1 spent',
        '10% discount on all purchases',
        'VIP customer support',
        'Exclusive member events',
        'Free delivery on all orders',
        'Special birthday gifts',
        'Double points on Fridays',
      ],
    },
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadCustomers();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _getTier(Map<String, dynamic> data) {
    final spent = ((data['totalSpent'] ?? 0.0) as num).toDouble();
    if (spent >= platinumThreshold) return 'Platinum';
    if (spent >= goldThreshold) return 'Gold';
    return 'Silver';
  }

  int _getLoyaltyPoints(Map<String, dynamic> data) {
    return (data['loyaltyPoints'] ?? 0) as int;
  }

  Future<void> _loadCustomers() async {
    setState(() => _isLoading = true);
    try {
      final docs = await _firestore.collection('customers').get();
      setState(() {
        _customers = docs.map((doc) {
          final data = Map<String, dynamic>.from(doc.map);
          data['_docId'] = doc.id;
          return data;
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading customers: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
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
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        _auth.signOut();
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
        Navigator.of(context).pop();
      } catch (e) {
        debugPrint('Logout error: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Logged out'), backgroundColor: Colors.green),
        );
      }
    }
  }

  void _addCustomer() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final customerIdController = TextEditingController();
    String selectedType = 'Regular';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add Customer',
              style: TextStyle(
                  color: primaryColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Name *',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: customerIdController,
                  decoration: InputDecoration(
                    labelText: 'Customer ID (optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.badge),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone *',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Customer Type',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.star),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                    DropdownMenuItem(value: 'Premium', child: Text('Premium')),
                    DropdownMenuItem(
                        value: 'Mid Tier', child: Text('Mid Tier')),
                    DropdownMenuItem(value: 'Regular', child: Text('Regular')),
                  ],
                  onChanged: (val) =>
                      setDialogState(() => selectedType = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: greenAccent),
              onPressed: () async {
                if (nameController.text.trim().isEmpty ||
                    emailController.text.trim().isEmpty ||
                    phoneController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please fill all required fields')),
                  );
                  return;
                }
                try {
                  final now = DateTime.now().toIso8601String();
                  await _firestore.collection('customers').add({
                    'name': nameController.text.trim(),
                    'customerId': customerIdController.text.trim().isEmpty
                        ? null
                        : customerIdController.text.trim(),
                    'email': emailController.text.trim(),
                    'phone': phoneController.text.trim(),
                    'type': selectedType,
                    'loyaltyPoints': 0,
                    'ordersCount': 0,
                    'totalSpent': 0.0,
                    'createdAt': now,
                    'updatedAt': now,
                  });
                  Navigator.pop(ctx);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Customer added successfully'),
                        backgroundColor: Colors.green),
                  );
                  _loadCustomers();
                } catch (e) {
                  debugPrint('Error adding customer: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _editCustomer(String docId, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['name']);
    final emailController = TextEditingController(text: data['email']);
    final phoneController = TextEditingController(text: data['phone']);
    final customerIdController =
    TextEditingController(text: data['customerId'] ?? '');
    String selectedType = data['type'] ?? 'Regular';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Customer',
              style: TextStyle(
                  color: primaryColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Name *',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: customerIdController,
                  decoration: InputDecoration(
                    labelText: 'Customer ID (optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.badge),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone *',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Customer Type',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.star),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                    DropdownMenuItem(value: 'Premium', child: Text('Premium')),
                    DropdownMenuItem(
                        value: 'Mid Tier', child: Text('Mid Tier')),
                    DropdownMenuItem(value: 'Regular', child: Text('Regular')),
                  ],
                  onChanged: (val) =>
                      setDialogState(() => selectedType = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: greenAccent),
              onPressed: () async {
                try {
                  await _firestore
                      .collection('customers')
                      .document(docId)
                      .update({
                    'name': nameController.text.trim(),
                    'customerId': customerIdController.text.trim().isEmpty
                        ? null
                        : customerIdController.text.trim(),
                    'email': emailController.text.trim(),
                    'phone': phoneController.text.trim(),
                    'type': selectedType,
                    'updatedAt': DateTime.now().toIso8601String(),
                  });
                  Navigator.pop(ctx);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Customer updated successfully'),
                        backgroundColor: Colors.green),
                  );
                  _loadCustomers();
                } catch (e) {
                  debugPrint('Error updating customer: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteCustomer(String docId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Customer'),
        content: Text(
            'Are you sure you want to delete "$name"?\n\nThis action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestore.collection('customers').document(docId).delete();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Customer deleted successfully'),
              backgroundColor: Colors.green),
        );
        _loadCustomers();
      } catch (e) {
        debugPrint('Delete error: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _viewCustomer(Map<String, dynamic> data) {
    final tier = _getTier(data);
    final tierInfo = tierConfig[tier]!;
    final points = _getLoyaltyPoints(data);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.person, color: primaryColor),
            const SizedBox(width: 8),
            Expanded(
                child: Text(data['name'] ?? 'Customer',
                    style: const TextStyle(color: primaryColor))),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tier badge
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (tierInfo['color'] as Color).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tierInfo['icon'] as IconData,
                        color: tierInfo['color'] as Color, size: 16),
                    const SizedBox(width: 6),
                    Text(tier,
                        style: TextStyle(
                            color: tierInfo['color'] as Color,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (data['customerId'] != null)
                _buildDetailRow('ID', data['customerId']),
              _buildDetailRow('Email', data['email'] ?? 'N/A'),
              _buildDetailRow('Phone', data['phone'] ?? 'N/A'),
              _buildDetailRow('Type', data['type'] ?? 'Regular'),
              _buildDetailRow('Loyalty Points', '$points pts'),
              _buildDetailRow('Orders Count', '${data['ordersCount'] ?? 0}'),
              _buildDetailRow('Total Spent',
                  'Rs.${(data['totalSpent'] ?? 0.0).toStringAsFixed(2)}'),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // ── Stats card (top 4 summary cards) ─────────────────────────────────────
  Widget _buildStatsCard(
      String title, String value, String subtitle, Color color, IconData icon) {
    return Card(
      elevation: 0,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87)),
                Icon(icon, color: color, size: 22),
              ],
            ),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle,
                style:
                TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }

  // ── Tier badge widget ──────────────────────────────────────────────────────
  Widget _buildTierBadge(String tier) {
    final info = tierConfig[tier] ??
        {'color': Colors.grey, 'bgColor': Colors.grey.shade100, 'icon': Icons.star_border};
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (info['color'] as Color).withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info['icon'] as IconData,
              color: info['color'] as Color, size: 13),
          const SizedBox(width: 4),
          Text(tier,
              style: TextStyle(
                  color: info['color'] as Color,
                  fontWeight: FontWeight.bold,
                  fontSize: 11)),
        ],
      ),
    );
  }

  // ── Customers tab ──────────────────────────────────────────────────────────
  Widget _buildCustomersTab() {
    final filtered = _customers.where((data) {
      if (_searchQuery.isEmpty) return true;
      final name = (data['name'] ?? '').toString().toLowerCase();
      final email = (data['email'] ?? '').toString().toLowerCase();
      final phone = (data['phone'] ?? '').toString().toLowerCase();
      final customerId = (data['customerId'] ?? '').toString().toLowerCase();
      return name.contains(_searchQuery) ||
          email.contains(_searchQuery) ||
          phone.contains(_searchQuery) ||
          customerId.contains(_searchQuery);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by name, email, phone, or ID...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => _searchController.clear(),
              )
                  : null,
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text('Customer Directory',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800)),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 60),
                child: Column(
                  children: [
                    Icon(Icons.people_outline,
                        size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      _searchQuery.isEmpty
                          ? 'No customers yet'
                          : 'No matching customers',
                      style: TextStyle(
                          fontSize: 16, color: Colors.grey.shade600),
                    ),
                    if (_searchQuery.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear search'),
                        onPressed: () => _searchController.clear(),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
          // Table header
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Header row
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        _tableHeader('Customer ID', 90),
                        _tableHeader('Name', 120),
                        Expanded(child: _tableHeader('Contact', 0)),
                        _tableHeader('Tier', 90),
                        _tableHeader('Points', 90),
                        _tableHeader('Total Spent', 90),
                        _tableHeader('Last Purchase', 100),
                        const SizedBox(width: 40),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ...filtered.map((data) => _buildCustomerRow(data)).toList(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _tableHeader(String text, double width) {
    Widget child = Text(text,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600));
    if (width > 0) return SizedBox(width: width, child: child);
    return Expanded(child: child);
  }

  Widget _buildCustomerRow(Map<String, dynamic> data) {
    final docId = data['_docId'] as String;
    final name = data['name'] ?? 'Unknown';
    final email = data['email'] ?? '';
    final phone = data['phone'] ?? '';
    final customerId = data['customerId'] ?? '—';
    final tier = _getTier(data);
    final points = _getLoyaltyPoints(data);
    final spent = ((data['totalSpent'] ?? 0.0) as num).toDouble();
    // final updatedAt = data['updatedAt'] as String?;
    // String lastPurchase = '—';
    // if (updatedAt != null) {
    //   try {
    //     lastPurchase =
    //         DateFormat('M/d/yyyy').format(DateTime.parse(updatedAt));
    //   } catch (_) {}
    // }
    final updatedAtRaw = data['updatedAt'];
    String lastPurchase = '—';
    if (updatedAtRaw != null) {
      try {
        final DateTime dt = updatedAtRaw is DateTime
            ? updatedAtRaw
            : DateTime.parse(updatedAtRaw.toString());
        lastPurchase = DateFormat('M/d/yyyy').format(dt);
      } catch (_) {}
    }

    return Column(
      children: [
        Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(customerId,
                    style: const TextStyle(fontSize: 12)),
              ),
              SizedBox(
                width: 120,
                child: Text(name,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(email,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600),
                        overflow: TextOverflow.ellipsis),
                    Text(phone,
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500)),
                  ],
                ),
              ),
              SizedBox(width: 90, child: _buildTierBadge(tier)),
              SizedBox(
                width: 90,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$points pts',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    Text(
                        'Rs.${(points * 0.01).toStringAsFixed(2)} value',
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              SizedBox(
                width: 90,
                child: Text('Rs.${spent.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 12)),
              ),
              SizedBox(
                width: 100,
                child: Text(lastPurchase,
                    style: const TextStyle(fontSize: 12)),
              ),
              SizedBox(
                width: 40,
                child: PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18),
                  onSelected: (value) {
                    if (value == 'view') {
                      _viewCustomer(data);
                    } else if (value == 'edit') {
                      _editCustomer(docId, data);
                    } else if (value == 'delete') {
                      _deleteCustomer(docId, name);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: Row(children: [
                        Icon(Icons.visibility, size: 20),
                        SizedBox(width: 8),
                        Text('View')
                      ]),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(children: [
                        Icon(Icons.edit, size: 20, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Edit')
                      ]),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete')
                      ]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ── Tier Benefits tab ──────────────────────────────────────────────────────
  Widget _buildTierBenefitsTab() {
    final tiers = ['Silver', 'Gold', 'Platinum'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: tiers.map((tier) {
          final info = tierConfig[tier]!;
          final color = info['color'] as Color;
          final benefits = info['benefits'] as List<String>;
          final pointsRate = info['pointsRate'] as double;
          final discount = info['discount'] as int;

          return Expanded(
            child: Card(
              elevation: 0,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tier header
                    Row(
                      children: [
                        Icon(info['icon'] as IconData,
                            color: color, size: 22),
                        const SizedBox(width: 8),
                        Text(tier,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: color)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Points rate
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Points Rate',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500)),
                          const SizedBox(height: 4),
                          Text('${pointsRate}x',
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold)),
                          Text('${pointsRate} points per Rs.1',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Discount
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Discount',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500)),
                          const SizedBox(height: 4),
                          Text('$discount%',
                              style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: greenAccent)),
                          Text('On all purchases',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Benefits:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...benefits.map((b) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('✓ ',
                              style: TextStyle(
                                  color: greenAccent,
                                  fontWeight: FontWeight.bold)),
                          Expanded(
                              child: Text(b,
                                  style:
                                  const TextStyle(fontSize: 13))),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Analytics tab ──────────────────────────────────────────────────────────
  Widget _buildAnalyticsTab() {
    final tierCounts = <String, int>{
      'Silver': 0,
      'Gold': 0,
      'Platinum': 0,
    };
    for (final c in _customers) {
      final t = _getTier(c);
      tierCounts[t] = (tierCounts[t] ?? 0) + 1;
    }
    final total = _customers.length;

    // Top customers sorted by totalSpent
    final sorted = List<Map<String, dynamic>>.from(_customers)
      ..sort((a, b) => ((b['totalSpent'] ?? 0.0) as num)
          .compareTo((a['totalSpent'] ?? 0.0) as num));
    final top = sorted.take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tier Distribution
          Expanded(
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tier Distribution',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    ...tierCounts.entries.map((e) {
                      final info = tierConfig[e.key]!;
                      final color = info['color'] as Color;
                      final pct =
                      total == 0 ? 0.0 : e.value / total;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(info['icon'] as IconData,
                                    color: color, size: 18),
                                const SizedBox(width: 8),
                                Text(e.key,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500)),
                                const Spacer(),
                                Text(
                                    '${e.value} (${(pct * 100).toStringAsFixed(1)}%)',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade200,
                                valueColor:
                                AlwaysStoppedAnimation<Color>(color),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Top Customers
          Expanded(
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Top Customers',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    if (top.isEmpty)
                      Center(
                        child: Text('No customers yet',
                            style: TextStyle(color: Colors.grey.shade500)),
                      )
                    else
                      ...top.asMap().entries.map((entry) {
                        final i = entry.key;
                        final c = entry.value;
                        final tier = _getTier(c);
                        final spent = ((c['totalSpent'] ?? 0.0) as num)
                            .toDouble();
                        final points = _getLoyaltyPoints(c);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border:
                            Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor:
                                const Color(0xFF4A90D9),
                                child: Text('${i + 1}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(c['name'] ?? 'Unknown',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                    const SizedBox(height: 4),
                                    _buildTierBadge(tier),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.end,
                                children: [
                                  Text(
                                      'Rs.${spent.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                  Text('$points pts',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade500)),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Stats
    final total = _customers.length;
    final totalPoints = _customers.fold<int>(
        0, (sum, d) => sum + (_getLoyaltyPoints(d)));
    final revenue = _customers.fold<double>(
        0.0,
            (sum, d) =>
        sum + ((d['totalSpent'] ?? 0.0) as num).toDouble());
    final platinum =
        _customers.where((d) => _getTier(d) == 'Platinum').length;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            const Icon(Icons.workspace_premium,
                color: Colors.white, size: 22),
            const SizedBox(width: 8),
            const Text('Loyalty Program Management',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          // Add Customer button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Customer'),
              onPressed: _addCustomer,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadCustomers,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle,
                color: Colors.white, size: 28),
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: primaryColor,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset('assets/logo1.png',
                      height: 60, fit: BoxFit.contain),
                  const SizedBox(height: 12),
                  const Text('Bint e Yaseen',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Grocery Store',
                      style: TextStyle(
                          color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: const Icon(Icons.dashboard),
                    title: const Text('Dashboard'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const DashboardScreen()));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.inventory),
                    title: const Text('Inventory'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const InventoryScreen()));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.shopping_cart),
                    title: const Text('Orders'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const OrdersScreen()));
                    },
                  ),
                  ListTile(
                    leading:
                    const Icon(Icons.people, color: primaryColor),
                    title: const Text('Customers',
                        style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600)),
                    tileColor: primaryColor.withOpacity(0.1),
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.point_of_sale),
                    title: const Text('POS'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const POSScreen()));
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: primaryColor))
          : Column(
        children: [
          // Subtitle
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            alignment: Alignment.centerLeft,
            child: Text('Manage customers and loyalty rewards',
                style: TextStyle(
                    color: Colors.grey.shade600, fontSize: 13)),
          ),
          // Stats cards
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                    child: _buildStatsCard(
                        'Total Customers',
                        '$total',
                        'Active members',
                        Colors.blue,
                        Icons.people_outline)),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatsCard(
                        'Total Points',
                        NumberFormat('#,###').format(totalPoints),
                        'Rs.${(totalPoints * 0.01).toStringAsFixed(2)} value',
                        greenAccent,
                        Icons.card_giftcard_outlined)),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatsCard(
                        'Total Spent',
                        'Rs.${NumberFormat('#,###').format(revenue.toInt())}',
                        'Lifetime value',
                        Colors.purple,
                        Icons.trending_up)),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatsCard(
                        'Platinum Members',
                        '$platinum',
                        'VIP customers',
                        const Color(0xFF9C27B0),
                        Icons.diamond_outlined)),
              ],
            ),
          ),
          // Tab bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: Colors.black87,
              unselectedLabelColor: Colors.grey.shade500,
              indicator: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Customers'),
                Tab(text: 'Tier Benefits'),
                Tab(text: 'Analytics'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCustomersTab(),
                _buildTierBenefitsTab(),
                _buildAnalyticsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}