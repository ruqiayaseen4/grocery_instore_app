// supplier_management_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/supplier_model.dart';
import '../viewmodels/supplier_viewmodel.dart';

class SupplierManagementScreen extends StatefulWidget {
  const SupplierManagementScreen({super.key});

  @override
  State<SupplierManagementScreen> createState() =>
      _SupplierManagementScreenState();
}

class _SupplierManagementScreenState
    extends State<SupplierManagementScreen>
    with SingleTickerProviderStateMixin {

  static const Color primaryColor = Color(0xFF4A2C5E);

  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(() {
      setState(() =>
      _searchQuery = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════════
  //  FETCH PRODUCTS (for chip selector in supplier form)
  // ═══════════════════════════════════════════════════════════

  Future<List<Map<String, dynamic>>> _fetchProducts() async {
    try {
      // reuse Firestore from ViewModel is cleaner but
      // a direct call is fine for this dialog helper
      final vm =
      Provider.of<SupplierViewModel>(context, listen: false);
      // return raw maps so we can show name + id easily
      return vm.suppliers
          .expand((s) => s.productIds.map((id) => {'id': id, 'name': id}))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  ADD / EDIT SUPPLIER DIALOG
  // ═══════════════════════════════════════════════════════════

  void _showSupplierForm(
      SupplierViewModel vm, {
        SupplierModel? existing,
      }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl =
    TextEditingController(text: existing?.name ?? '');
    final contactCtrl =
    TextEditingController(text: existing?.contactPerson ?? '');
    final phoneCtrl = TextEditingController(
        text: existing?.phone.replaceFirst('+92', '') ?? '');
    final emailCtrl =
    TextEditingController(text: existing?.email ?? '');
    final addressCtrl =
    TextEditingController(text: existing?.address ?? '');
    final notesCtrl =
    TextEditingController(text: existing?.notes ?? '');
    String status = existing?.status ?? 'pending';
    List<String> selectedProductIds =
    List<String>.from(existing?.productIds ?? []);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          title: Text(
            existing == null ? 'Add New Supplier' : 'Edit Supplier',
            style: const TextStyle(
                color: primaryColor, fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Supplier Name ──
                    _buildField(nameCtrl, 'Supplier Name',
                        validator: (v) => v!.trim().isEmpty
                            ? 'Required'
                            : null),
                    const SizedBox(height: 12),

                    // ── Contact Person ──
                    _buildField(contactCtrl, 'Contact Person',
                        validator: (v) => v!.trim().isEmpty
                            ? 'Required'
                            : null),
                    const SizedBox(height: 12),

                    // ── Phone ──
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDec(
                        'Contact Number',
                        hint: '3XX XXXXXXX',
                        prefix: '+92 ',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Required';
                        }
                        final d = v.replaceAll(' ', '');
                        if (d.length != 10 || !d.startsWith('3')) {
                          return 'Must be 10 digits starting with 3';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── Email ──
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDec('Email'),
                      validator: (v) {
                        if (v != null && v.isNotEmpty) {
                          if (!RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                              .hasMatch(v)) {
                            return 'Invalid email';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── Address ──
                    _buildField(addressCtrl, 'Address'),
                    const SizedBox(height: 12),

                    // ── Notes ──
                    _buildField(notesCtrl, 'Notes (optional)',
                        maxLines: 2),
                    const SizedBox(height: 16),

                    // ── Status ──
                    const Text('Status',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor)),
                    Row(
                      children: ['active', 'pending'].map((s) {
                        return Expanded(
                          child: RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(s[0].toUpperCase() + s.substring(1),
                                style: const TextStyle(fontSize: 13)),
                            value: s,
                            groupValue: status,
                            activeColor: primaryColor,
                            onChanged: (v) =>
                                setD(() => status = v!),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final now = DateTime.now();
                final model = SupplierModel(
                  id: existing?.id ?? '',
                  name: nameCtrl.text.trim(),
                  contactPerson: contactCtrl.text.trim(),
                  phone:
                  '+92${phoneCtrl.text.trim().replaceAll(' ', '')}',
                  email: emailCtrl.text.trim(),
                  address: addressCtrl.text.trim(),
                  notes: notesCtrl.text.trim().isEmpty
                      ? null
                      : notesCtrl.text.trim(),
                  status: status,
                  productIds: selectedProductIds,
                  lastOrderDate: existing?.lastOrderDate,
                  createdAt: existing?.createdAt ?? now,
                  updatedAt: now,
                );

                bool success;
                if (existing == null) {
                  success = await vm.addSupplier(model);
                } else {
                  success = await vm.updateSupplier(
                      existing.id, model.toJson());
                }

                if (!mounted) return;
                Navigator.pop(ctx);
                _showSnack(success
                    ? existing == null
                    ? 'Supplier added successfully'
                    : 'Supplier updated successfully'
                    : vm.errorMessage ?? 'Operation failed',
                    success ? Colors.green : Colors.red);
              },
              child:
              Text(existing == null ? 'Add Supplier' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  CREATE PURCHASE ORDER DIALOG
  // ═══════════════════════════════════════════════════════════

  void _showCreatePurchaseOrderDialog(
      SupplierViewModel vm, SupplierModel supplier) {
    // Items list — each item: productName, qty, unitCost
    final List<Map<String, dynamic>> items = [
      {'productName': '', 'quantity': 1, 'unitCost': 0.0}
    ];
    final notesCtrl = TextEditingController();
    DateTime? expectedDelivery;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          final total = items.fold<double>(
              0.0,
                  (s, i) =>
              s +
                  ((i['quantity'] as int) *
                      (i['unitCost'] as double)));

          return AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Create Purchase Order',
                    style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold)),
                Text('Supplier: ${supplier.name}',
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey[600])),
              ],
            ),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Items ──
                    const Text('Order Items',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor)),
                    const SizedBox(height: 8),
                    ...items.asMap().entries.map((entry) {
                      final i = entry.key;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: TextFormField(
                                      initialValue: items[i]
                                      ['productName'] as String,
                                      decoration: _inputDec(
                                          'Product Name'),
                                      onChanged: (v) => setD(() =>
                                      items[i]
                                      ['productName'] = v),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Remove item button
                                  if (items.length > 1)
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red, size: 20),
                                      onPressed: () => setD(
                                              () => items.removeAt(i)),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      initialValue: items[i]
                                      ['quantity']
                                          .toString(),
                                      decoration:
                                      _inputDec('Qty'),
                                      keyboardType:
                                      TextInputType.number,
                                      onChanged: (v) => setD(() =>
                                      items[i]['quantity'] =
                                          int.tryParse(v) ?? 1),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      initialValue: items[i]
                                      ['unitCost']
                                          .toString(),
                                      decoration:
                                      _inputDec('Unit Cost (Rs.)'),
                                      keyboardType:
                                      const TextInputType
                                          .numberWithOptions(
                                          decimal: true),
                                      onChanged: (v) => setD(() =>
                                      items[i]['unitCost'] =
                                          double.tryParse(v) ??
                                              0.0),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // ── Add Item Button ──
                    TextButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Item'),
                      onPressed: () => setD(() => items.add({
                        'productName': '',
                        'quantity': 1,
                        'unitCost': 0.0,
                      })),
                    ),

                    const Divider(height: 24),

                    // ── Expected Delivery ──
                    const Text('Expected Delivery Date',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.now()
                              .add(const Duration(days: 3)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now()
                              .add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setD(() => expectedDelivery = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          border:
                          Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                color: primaryColor, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              expectedDelivery == null
                                  ? 'Tap to select date'
                                  : DateFormat('dd MMM yyyy')
                                  .format(expectedDelivery!),
                              style: TextStyle(
                                color: expectedDelivery == null
                                    ? Colors.grey
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Notes ──
                    _buildField(notesCtrl, 'Notes (optional)',
                        maxLines: 2),
                    const SizedBox(height: 12),

                    // ── Total ──
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Amount',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                          Text(
                            'Rs. ${total.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: primaryColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  // Validate items
                  final validItems = items
                      .where((i) =>
                  (i['productName'] as String)
                      .trim()
                      .isNotEmpty &&
                      (i['quantity'] as int) > 0)
                      .toList();

                  if (validItems.isEmpty) {
                    _showSnack(
                        'Add at least one valid item', Colors.red);
                    return;
                  }

                  final orderItems = validItems
                      .map((i) => PurchaseOrderItem(
                    productId: '',
                    productName: i['productName'] as String,
                    quantity: i['quantity'] as int,
                    unitCost: i['unitCost'] as double,
                  ))
                      .toList();

                  final order = PurchaseOrderModel(
                    id: '',
                    supplierId: supplier.id,
                    supplierName: supplier.name,
                    items: orderItems,
                    totalAmount: total,
                    status: 'pending',
                    orderDate: DateTime.now(),
                    expectedDelivery: expectedDelivery,
                    createdBy: 'Admin',
                    notes: notesCtrl.text.trim().isEmpty
                        ? null
                        : notesCtrl.text.trim(),
                  );

                  final success =
                  await vm.createPurchaseOrder(order);
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  _showSnack(
                    success
                        ? '✅ Purchase order created successfully'
                        : vm.errorMessage ?? 'Failed',
                    success ? Colors.green : Colors.red,
                  );
                },
                child: const Text('Create Order'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SupplierViewModel(),
      child: Consumer<SupplierViewModel>(
        builder: (context, vm, _) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: primaryColor,
              elevation: 0,
              leading: IconButton(
                icon:
                const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text('Supplier Management',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600)),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: vm.loadAll,
                  tooltip: 'Refresh',
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                tabs: [
                  Tab(
                      icon: const Icon(Icons.people),
                      text: 'Suppliers (${vm.totalSuppliers})'),
                  Tab(
                      icon: const Icon(Icons.shopping_cart),
                      text: 'Orders (${vm.pendingOrders} pending)'),
                ],
              ),
            ),
            body: vm.isLoading
                ? const Center(
                child: CircularProgressIndicator(
                    color: primaryColor))
                : TabBarView(
              controller: _tabController,
              children: [
                _buildSuppliersTab(vm),
                _buildPurchaseOrdersTab(vm),
              ],
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  TAB 1 — SUPPLIERS
  // ═══════════════════════════════════════════════════════════

  Widget _buildSuppliersTab(SupplierViewModel vm) {
    final filtered = vm.suppliers
        .where((s) =>
    s.name.toLowerCase().contains(_searchQuery) ||
        s.contactPerson.toLowerCase().contains(_searchQuery))
        .toList();

    return Column(
      children: [
        // Stats
        Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              _statCard('Total', vm.totalSuppliers, Colors.blue),
              const SizedBox(width: 8),
              _statCard('Active', vm.activeSuppliers, Colors.green),
              const SizedBox(width: 8),
              _statCard(
                  'Pending', vm.pendingSuppliers, Colors.orange),
            ],
          ),
        ),

        // Add button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ElevatedButton.icon(
            icon:
            const Icon(Icons.add, color: Colors.white, size: 20),
            label: const Text('Add New Supplier',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => _showSupplierForm(vm),
          ),
        ),
        const SizedBox(height: 10),

        // Search
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search suppliers...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // List
        Expanded(
          child: filtered.isEmpty
              ? _emptyState('No suppliers found', Icons.people_outline)
              : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filtered.length,
            itemBuilder: (_, i) =>
                _supplierCard(vm, filtered[i]),
          ),
        ),
      ],
    );
  }

  Widget _supplierCard(SupplierViewModel vm, SupplierModel s) {
    final statusColor =
    s.status == 'active' ? Colors.green : Colors.orange;
    final lastOrder = s.lastOrderDate == null
        ? 'No orders yet'
        : DateFormat('dd MMM yyyy').format(s.lastOrderDate!);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 10),
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name + Status
            Row(
              children: [
                Expanded(
                  child: Text(s.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(s.status.toUpperCase(),
                      style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Details
            _infoRow(Icons.person, s.contactPerson),
            _infoRow(Icons.phone, s.phone),
            if (s.email.isNotEmpty) _infoRow(Icons.email, s.email),
            _infoRow(Icons.location_on, s.address),
            _infoRow(Icons.inventory_2,
                '${s.productIds.length} products supplied'),
            _infoRow(Icons.access_time, 'Last order: $lastOrder'),
            if (s.notes != null && s.notes!.isNotEmpty)
              _infoRow(Icons.notes, s.notes!),

            const SizedBox(height: 10),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Create Purchase Order
                TextButton.icon(
                  icon: const Icon(Icons.add_shopping_cart,
                      size: 18, color: primaryColor),
                  label: const Text('Order',
                      style: TextStyle(color: primaryColor)),
                  onPressed: () =>
                      _showCreatePurchaseOrderDialog(vm, s),
                ),
                // Edit
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () =>
                      _showSupplierForm(vm, existing: s),
                ),
                // Delete
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(vm, s),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      SupplierViewModel vm, SupplierModel s) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Supplier'),
        content:
        Text('Delete "${s.name}"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      final success = await vm.deleteSupplier(s.id);
      _showSnack(success ? 'Supplier deleted' : 'Delete failed',
          success ? Colors.green : Colors.red);
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  TAB 2 — PURCHASE ORDERS
  // ═══════════════════════════════════════════════════════════

  Widget _buildPurchaseOrdersTab(SupplierViewModel vm) {
    final orders = vm.purchaseOrders;

    return Column(
      children: [
        // Stats row
        Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              _statCard(
                  'Total', orders.length, Colors.blue),
              const SizedBox(width: 8),
              _statCard(
                  'Pending', vm.pendingOrders, Colors.orange),
              const SizedBox(width: 8),
              _statCard(
                  'Received', vm.receivedOrders, Colors.green),
            ],
          ),
        ),

        Expanded(
          child: orders.isEmpty
              ? _emptyState(
              'No purchase orders yet.\nCreate one from the Suppliers tab.',
              Icons.shopping_cart_outlined)
              : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: orders.length,
            itemBuilder: (_, i) =>
                _purchaseOrderCard(vm, orders[i]),
          ),
        ),
      ],
    );
  }

  Widget _purchaseOrderCard(
      SupplierViewModel vm, PurchaseOrderModel order) {
    final statusColors = {
      'pending': Colors.orange,
      'approved': Colors.blue,
      'received': Colors.green,
      'cancelled': Colors.red,
    };
    final color = statusColors[order.status] ?? Colors.grey;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 10),
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.supplierName,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis),
                      Text(
                        DateFormat('dd MMM yyyy  hh:mm a')
                            .format(order.orderDate),
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(order.status.toUpperCase(),
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                          fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Items summary
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      child: Text(item.productName,
                          overflow: TextOverflow.ellipsis)),
                  Text(
                      '${item.quantity} × Rs.${item.unitCost.toStringAsFixed(0)}',
                      style:
                      TextStyle(color: Colors.grey[600])),
                ],
              ),
            )),

            const Divider(),

            // Total + expected delivery
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: Rs.${order.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryColor),
                ),
                if (order.expectedDelivery != null)
                  Text(
                    'Expected: ${DateFormat('dd MMM').format(order.expectedDelivery!)}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ),
            if (order.notes != null && order.notes!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Note: ${order.notes}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey[600])),
              ),

            const SizedBox(height: 10),

            // Action buttons
            if (order.status == 'pending') ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle,
                          size: 16),
                      label: const Text('Confirm Delivery',
                          style: TextStyle(fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Confirm Delivery'),
                            content: const Text(
                                'This will automatically update stock quantities for all items in this order. Continue?'),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, false),
                                  child: const Text('Cancel')),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, true),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    Colors.green),
                                child: const Text('Confirm',
                                    style: TextStyle(
                                        color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          final success =
                          await vm.confirmDelivery(order);
                          _showSnack(
                            success
                                ? '✅ Delivery confirmed! Stock updated.'
                                : vm.errorMessage ?? 'Failed',
                            success ? Colors.green : Colors.red,
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      final success = await vm
                          .cancelPurchaseOrder(order.id);
                      _showSnack(
                        success
                            ? 'Order cancelled'
                            : vm.errorMessage ?? 'Failed',
                        success ? Colors.orange : Colors.red,
                      );
                    },
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ] else if (order.status == 'received' &&
                order.receivedDate != null) ...[
              Text(
                '✅ Received on ${DateFormat('dd MMM yyyy').format(order.receivedDate!)}',
                style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w500),
              ),
            ] else if (order.status == 'cancelled') ...[
              const Text('❌ This order was cancelled',
                  style: TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  HELPER WIDGETS
  // ═══════════════════════════════════════════════════════════

  Widget _statCard(String title, int value, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text('$value',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color)),
              const SizedBox(height: 4),
              Text(title,
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey[700])),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey[700]),
                  overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _emptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  TextFormField _buildField(
      TextEditingController ctrl,
      String label, {
        String? Function(String?)? validator,
        int maxLines = 1,
      }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      decoration: _inputDec(label),
      validator: validator,
    );
  }

  InputDecoration _inputDec(String label,
      {String? hint, String? prefix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      duration: const Duration(seconds: 4),
    ));
  }
}