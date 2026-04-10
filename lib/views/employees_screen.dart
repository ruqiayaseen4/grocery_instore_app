import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// ✅ FIX: Use firedart (desktop SDK) instead of firebase_auth / cloud_firestore
import 'package:firedart/firedart.dart';

import '../../viewmodels/auth_viewmodel.dart';
import 'dashboard_screen.dart';
import 'inventory_screens.dart';
import 'orders_screen.dart';
import '../../views/auth/sign_in_screen.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  // ✅ FIX: Use firedart Firestore
  final Firestore _firestore = Firestore.instance;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const Color primaryColor = Color(0xFF4A2C5E);

  String? _currentUserEmail;
  List<Map<String, dynamic>> _employees = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _fetchEmployees();
    _searchController.addListener(() {
      setState(
              () => _searchQuery = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    try {
      // ✅ FIX: firedart getUser()
      final user = await FirebaseAuth.instance.getUser();
      if (mounted) {
        setState(() => _currentUserEmail = user.email ?? 'Admin');
      }
    } catch (_) {}
  }

  Future<void> _fetchEmployees() async {
    setState(() => _isLoading = true);
    try {
      // ✅ FIX: firedart collection get()
      final docs = await _firestore.collection('employees').get();
      if (mounted) {
        setState(() {
          _employees = docs
              .map((d) => {'id': d.id, ...Map<String, dynamic>.from(d.map)})
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Fetch employees error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ✅ FIX: Logout uses AuthViewModel (firedart-backed)
  Future<void> _logout() async {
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

  void _showEmployeeForm(
      {String? docId, Map<String, dynamic>? initialData}) {
    final formKey = GlobalKey<FormState>();
    final nameController =
    TextEditingController(text: initialData?['name'] ?? '');
    final emailController =
    TextEditingController(text: initialData?['email'] ?? '');
    final phoneController =
    TextEditingController(text: initialData?['phone'] ?? '');
    final roleController = TextEditingController(
        text: initialData?['role'] ?? 'Store Associate');
    bool isActive = initialData?['isActive'] ?? true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            docId == null ? 'Add New Employee' : 'Edit Employee',
            style: const TextStyle(
                color: primaryColor, fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) =>
                    v?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) {
                      if (v?.trim().isEmpty ?? true) return 'Required';
                      if (!v!.contains('@')) return 'Invalid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) =>
                    v?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: roleController,
                    decoration: InputDecoration(
                      labelText: 'Role (e.g. Cashier, Manager)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) =>
                    v?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: const Text('Active'),
                    value: isActive,
                    activeColor: primaryColor,
                    onChanged: (val) =>
                        setDialogState(() => isActive = val),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final data = {
                    'name': nameController.text.trim(),
                    'email': emailController.text.trim(),
                    'phone': phoneController.text.trim(),
                    'role': roleController.text.trim(),
                    'isActive': isActive,
                    'joinedDate': initialData?['joinedDate'] ??
                        DateTime.now().toIso8601String(),
                    'updatedAt': DateTime.now().toIso8601String(),
                    'performance':
                    initialData?['performance'] ?? 0.0,
                    'totalOrders': initialData?['totalOrders'] ?? 0,
                  };

                  try {
                    // ✅ FIX: firedart add/update
                    if (docId == null) {
                      await _firestore
                          .collection('employees')
                          .add(data);
                    } else {
                      await _firestore
                          .collection('employees')
                          .document(docId)
                          .update(data);
                    }
                    Navigator.pop(context);
                    await _fetchEmployees();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(docId == null
                              ? 'Employee added!'
                              : 'Employee updated!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.red),
                      );
                    }
                  }
                }
              },
              child:
              Text(docId == null ? 'Add Employee' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEmployee(String docId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Are you sure you want to delete $name?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // ✅ FIX: firedart delete
        await _firestore
            .collection('employees')
            .document(docId)
            .delete();
        await _fetchEmployees();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Employee deleted'),
                backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Error: $e'),
                backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _employees.where((data) {
      final name = (data['name'] ?? '').toLowerCase();
      final role = (data['role'] ?? '').toLowerCase();
      return name.contains(_searchQuery) ||
          role.contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Employee Management',
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Text(
                  _currentUserEmail?.split('@')[0] ?? 'Admin',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: _logout,
                ),
              ],
            ),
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/logo1.png', height: 60),
                  const SizedBox(height: 12),
                  const Text('Bint e Yaseen',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Grocery Store',
                      style:
                      TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(Icons.dashboard, 'Dashboard', false,
                          () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const DashboardScreen()));
                      }),
                  _buildDrawerItem(Icons.inventory, 'Inventory', false,
                          () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const InventoryScreen()));
                      }),
                  _buildDrawerItem(
                      Icons.people, 'Employees', true, () => Navigator.pop(context)),
                  _buildDrawerItem(Icons.shopping_cart, 'Orders', false,
                          () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const OrdersScreen()));
                      }),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Employee',
            style: TextStyle(color: Colors.white)),
        onPressed: () => _showEmployeeForm(),
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: primaryColor))
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or role...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                child: Text('No employees found'))
                : RefreshIndicator(
              onRefresh: _fetchEmployees,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final data = filtered[index];
                  final docId = data['id'] as String;
                  final name = data['name'] ?? 'Unknown';
                  final email = data['email'] ?? 'N/A';
                  final phone = data['phone'] ?? 'N/A';
                  final role = data['role'] ?? 'Staff';
                  // ✅ FIX: firedart stores dates as String
                  final joinedRaw =
                  data['joinedDate'];
                  String joinedStr = 'N/A';
                  if (joinedRaw is String) {
                    final dt =
                    DateTime.tryParse(joinedRaw);
                    if (dt != null) {
                      joinedStr = DateFormat(
                          'MMM dd, yyyy')
                          .format(dt);
                    }
                  }
                  final isActive =
                      data['isActive'] ?? true;
                  final performance =
                      (data['performance'] as num?)
                          ?.toDouble() ??
                          0.0;
                  final orders =
                      (data['totalOrders'] as num?)
                          ?.toInt() ??
                          0;

                  return Card(
                    margin: const EdgeInsets.only(
                        bottom: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(16)),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor:
                                primaryColor
                                    .withOpacity(0.2),
                                child: Text(
                                  name.isNotEmpty
                                      ? name[0]
                                      .toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                      fontSize: 28,
                                      color: primaryColor,
                                      fontWeight:
                                      FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                                  children: [
                                    Text(name,
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight:
                                            FontWeight
                                                .bold)),
                                    const SizedBox(
                                        height: 4),
                                    Text(role,
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: Colors
                                                .grey
                                                .shade700)),
                                  ],
                                ),
                              ),
                              Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                    horizontal: 12,
                                    vertical: 6),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,
                                  borderRadius:
                                  BorderRadius.circular(
                                      20),
                                ),
                                child: Text(
                                  isActive
                                      ? 'ACTIVE'
                                      : 'INACTIVE',
                                  style: TextStyle(
                                    color: isActive
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                    fontWeight:
                                    FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(children: [
                            Icon(Icons.email,
                                size: 16,
                                color: Colors.grey.shade600),
                            const SizedBox(width: 6),
                            Text(email,
                                style: TextStyle(
                                    color:
                                    Colors.grey.shade700)),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            Icon(Icons.phone,
                                size: 16,
                                color: Colors.grey.shade600),
                            const SizedBox(width: 6),
                            Text(phone,
                                style: TextStyle(
                                    color:
                                    Colors.grey.shade700)),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            Icon(Icons.calendar_today,
                                size: 16,
                                color: Colors.grey.shade600),
                            const SizedBox(width: 6),
                            Text('Joined: $joinedStr',
                                style: TextStyle(
                                    color:
                                    Colors.grey.shade700)),
                          ]),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,
                            children: [
                              Row(children: [
                                const Icon(
                                    Icons.trending_up,
                                    color: Colors.green,
                                    size: 18),
                                const SizedBox(width: 6),
                                Text(
                                    'Performance: ${performance.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                        fontWeight:
                                        FontWeight.w600)),
                              ]),
                              Row(children: [
                                Icon(Icons.shopping_cart,
                                    color: primaryColor,
                                    size: 18),
                                const SizedBox(width: 6),
                                Text('Orders: $orders'),
                              ]),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blue),
                                onPressed: () =>
                                    _showEmployeeForm(
                                        docId: docId,
                                        initialData: data),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () =>
                                    _deleteEmployee(
                                        docId, name),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
      IconData icon, String title, bool selected, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon,
          color: selected ? primaryColor : Colors.grey.shade700),
      title: Text(title,
          style: TextStyle(
              color: selected ? primaryColor : Colors.black87)),
      selected: selected,
      selectedTileColor: primaryColor.withOpacity(0.1),
      onTap: onTap,
    );
  }
}