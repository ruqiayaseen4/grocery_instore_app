import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firedart/firedart.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});
  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final Firestore _firestore = Firestore.instance;

  static const Color primaryColor = Color(0xFF4A2C5E);
  static const Color orangeColor  = Color(0xFFFF9800);

  List<Map<String, dynamic>> _products   = [];
  List<Map<String, dynamic>> _promotions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAll();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // FETCH — double-fetch forces firedart to bypass cache
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _fetchAll() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      // First call warms firedart's internal cache
      await _firestore.collection('promotions').get();
      await Future.delayed(const Duration(milliseconds: 300));

      // Second call gets fresh data
      final pDocs    = await _firestore.collection('products').get();
      final promDocs = await _firestore.collection('promotions').get();

      debugPrint('✅ Products: ${pDocs.length} | Promotions: ${promDocs.length}');
      for (final d in promDocs) {
        debugPrint('  📋 ${d.id} → name:${d.map['name']} active:${d.map['isActive']} start:${d.map['startDate']} end:${d.map['endDate']}');
      }

      if (mounted) {
        setState(() {
          _products = pDocs
              .map((d) => {'id': d.id, ...Map<String, dynamic>.from(d.map)})
              .toList();
          _promotions = promDocs
              .map((d) => {'id': d.id, ...Map<String, dynamic>.from(d.map)})
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Fetch error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────────────────
  DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  String _formatDate(dynamic raw) {
    final dt = _parseDate(raw);
    return dt != null ? DateFormat('MMM dd, yyyy').format(dt) : 'N/A';
  }

  double _suggestDiscount(int daysLeft, int stockQty, String? category) {
    double base = daysLeft <= 1 ? 40.0
        : daysLeft <= 3 ? 30.0
        : daysLeft <= 5 ? 20.0
        : daysLeft <= 7 ? 15.0
        : 10.0;
    if (stockQty > 100) base += 10.0;
    else if (stockQty > 50) base += 5.0;
    else if (stockQty > 20) base += 2.0;
    if (category != null) {
      final c = category.toLowerCase();
      if (c.contains('dairy') || c.contains('milk') || c.contains('yogurt')) base += 5.0;
      else if (c.contains('meat') || c.contains('fish') || c.contains('chicken')) base += 8.0;
      else if (c.contains('vegetable') || c.contains('fruit')) base += 5.0;
      else if (c.contains('bakery') || c.contains('bread')) base += 3.0;
    }
    return base.clamp(10.0, 70.0);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SAVE PROMOTION
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _savePromotion({
    required String? docId,
    required Map<String, dynamic> data,
    required BuildContext dialogContext,
  }) async {
    try {
      if (docId == null) {
        final ref = await _firestore.collection('promotions').add(data);
        debugPrint('✅ Saved with ID: ${ref.id}');
      } else {
        await _firestore.collection('promotions').document(docId).update(data);
        debugPrint('✅ Updated: $docId');
      }
      // ✅ Close dialog first
      if (mounted) Navigator.of(dialogContext).pop();
      // ✅ Wait for firedart to sync
      await Future.delayed(const Duration(milliseconds: 500));
      // ✅ Refresh list
      await _fetchAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(docId == null ? 'Promotion created!' : 'Promotion updated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Save error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PROMOTION FORM
  // ─────────────────────────────────────────────────────────────────────────
  void _showPromotionForm({
    String? docId,
    Map<String, dynamic>? initialData,
    List<String>? selectedProductIds,
    double? suggestedDiscount,
  }) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: initialData?['name'] ?? '');
    final descCtrl = TextEditingController(text: initialData?['description'] ?? '');
    final discCtrl = TextEditingController(
      text: suggestedDiscount?.toStringAsFixed(0)
          ?? initialData?['discountRate']?.toString()
          ?? '',
    );

    DateTime? startDate = _parseDate(initialData?['startDate']);
    DateTime? endDate   = _parseDate(initialData?['endDate']);
    String discountType = initialData?['discountType'] ?? 'percentage';
    bool   isActive     = initialData?['isActive'] ?? true;
    bool   applyToAll   = initialData?['applyToAll'] ?? false;
    bool   isAutoExpiry = initialData?['isAutoExpiry'] ?? false;

    List<String> selectedProducts = List<String>.from(initialData?['productIds'] ?? []);
    if (selectedProductIds != null) {
      for (final id in selectedProductIds) {
        if (!selectedProducts.contains(id)) selectedProducts.add(id);
      }
      applyToAll = false;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            titlePadding: EdgeInsets.zero,
            contentPadding: EdgeInsets.zero,
            title: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
              decoration: const BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(children: [
                const Icon(Icons.local_offer, color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    docId == null ? 'Create New Promotion' : 'Edit Promotion',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ]),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Auto expiry badge ────────────────────────────
                      if (isAutoExpiry)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: orangeColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: orangeColor.withOpacity(0.4)),
                          ),
                          child: const Row(children: [
                            Icon(Icons.auto_awesome, color: orangeColor, size: 16),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Smart expiry discount — auto-filled by AI recommendation',
                                style: TextStyle(fontSize: 12, color: orangeColor),
                              ),
                            ),
                          ]),
                        ),

                      // ── Promotion Details ────────────────────────────
                      _sectionLabel('Promotion Details'),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: nameCtrl,
                        decoration: _inputDecoration('Promotion Name', Icons.label_outline),
                        validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: _inputDecoration('Description (optional)', Icons.notes),
                      ),

                      // ── Discount Type ────────────────────────────────
                      const SizedBox(height: 20),
                      _sectionLabel('Discount Type'),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: _typeToggle(
                          label: 'Percentage',
                          icon: Icons.percent,
                          selected: discountType == 'percentage',
                          onTap: () => setDialogState(() => discountType = 'percentage'),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _typeToggle(
                          label: 'Buy X Get Y',
                          icon: Icons.card_giftcard,
                          selected: discountType == 'buy_x_get_y',
                          onTap: () => setDialogState(() => discountType = 'buy_x_get_y'),
                        )),
                      ]),
                      const SizedBox(height: 12),
                      discountType == 'percentage'
                          ? TextFormField(
                        controller: discCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Discount Rate (%)', Icons.percent),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          final d = num.tryParse(v);
                          if (d == null || d <= 0 || d > 100) return 'Enter 1–100';
                          return null;
                        },
                      )
                          : TextFormField(
                        controller: discCtrl,
                        decoration: _inputDecoration(
                            'Offer details (e.g. Buy 2 Get 1)', Icons.card_giftcard_outlined),
                        validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                      ),

                      // ── Dates ────────────────────────────────────────
                      const SizedBox(height: 20),
                      _sectionLabel('Promotion Period'),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: _datePicker(
                          context: ctx,
                          label: 'Start Date',
                          date: startDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          onPicked: (d) => setDialogState(() => startDate = d),
                          validator: (_) => startDate == null ? 'Required' : null,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _datePicker(
                          context: ctx,
                          label: 'End Date',
                          date: endDate,
                          firstDate: startDate ?? DateTime.now(),
                          onPicked: (d) => setDialogState(() => endDate = d),
                          validator: (_) {
                            if (endDate == null) return 'Required';
                            if (startDate != null && endDate!.isBefore(startDate!)) {
                              return 'After start date';
                            }
                            return null;
                          },
                        )),
                      ]),

                      // ── Apply To ─────────────────────────────────────
                      const SizedBox(height: 20),
                      _sectionLabel('Apply Promotion To'),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: _scopeToggle(
                          label: 'All Products',
                          icon: Icons.select_all,
                          selected: applyToAll,
                          onTap: () => setDialogState(() => applyToAll = true),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _scopeToggle(
                          label: 'Specific Products',
                          icon: Icons.checklist,
                          selected: !applyToAll,
                          onTap: () => setDialogState(() => applyToAll = false),
                        )),
                      ]),

                      // ── Product chips ────────────────────────────────
                      if (!applyToAll) ...[
                        const SizedBox(height: 14),
                        if (_products.isEmpty)
                          const Text('No products available',
                              style: TextStyle(color: Colors.grey, fontSize: 13))
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${selectedProducts.length} product(s) selected',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _products.map((p) {
                                  final id  = p['id'] as String;
                                  final sel = selectedProducts.contains(id);
                                  return FilterChip(
                                    label: Text(p['name'] ?? 'Unnamed',
                                        style: const TextStyle(fontSize: 13)),
                                    selected: sel,
                                    selectedColor: primaryColor.withOpacity(0.15),
                                    checkmarkColor: primaryColor,
                                    side: BorderSide(
                                        color: sel ? primaryColor : Colors.grey.shade300),
                                    onSelected: (v) => setDialogState(() {
                                      if (v) selectedProducts.add(id);
                                      else selectedProducts.remove(id);
                                    }),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                      ],

                      // ── Active toggle ────────────────────────────────
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                          title: const Text('Active',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            isActive ? 'Promotion is currently active' : 'Promotion is inactive',
                            style: TextStyle(
                                fontSize: 12,
                                color: isActive ? Colors.green : Colors.grey),
                          ),
                          value: isActive,
                          activeColor: primaryColor,
                          onChanged: (val) => setDialogState(() => isActive = val),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: const BorderSide(color: primaryColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  if (startDate == null || endDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select both dates')),
                    );
                    return;
                  }
                  if (!applyToAll && selectedProducts.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Select at least one product or choose "All Products"')),
                    );
                    return;
                  }

                  final data = {
                    'name'        : nameCtrl.text.trim(),
                    'description' : descCtrl.text.trim(),
                    'discountType': discountType,
                    'discountRate': discountType == 'percentage'
                        ? (double.tryParse(discCtrl.text) ?? 0.0)
                        : 0.0,
                    'discountText': discountType == 'buy_x_get_y'
                        ? discCtrl.text.trim()
                        : '',
                    'productIds'  : applyToAll ? [] : selectedProducts,
                    'applyToAll'  : applyToAll,
                    'isAutoExpiry': isAutoExpiry,
                    'startDate'   : startDate!.toIso8601String(),
                    'endDate'     : endDate!.toIso8601String(),
                    'isActive'    : isActive,
                    'updatedAt'   : DateTime.now().toIso8601String(),
                    'createdAt'   : docId == null
                        ? DateTime.now().toIso8601String()
                        : (initialData?['createdAt'] ?? DateTime.now().toIso8601String()),
                  };

                  await _savePromotion(
                    docId: docId,
                    data: data,
                    dialogContext: dialogContext,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: Text(
                  docId == null ? 'Save Promotion' : 'Update',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // UI HELPER WIDGETS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: primaryColor),
  );

  InputDecoration _inputDecoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 20, color: Colors.grey.shade600),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );

  Widget _typeToggle({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? primaryColor : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? primaryColor : Colors.grey.shade300),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : Colors.grey.shade700),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: selected ? Colors.white : Colors.black87)),
            ],
          ),
        ),
      );

  Widget _scopeToggle({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? primaryColor.withOpacity(0.1) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: selected ? primaryColor : Colors.grey.shade300,
                width: selected ? 2 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16,
                  color: selected ? primaryColor : Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: selected ? primaryColor : Colors.grey.shade700)),
            ],
          ),
        ),
      );

  Widget _datePicker({
    required BuildContext context,
    required String label,
    required DateTime? date,
    required DateTime firstDate,
    required Function(DateTime) onPicked,
    required String? Function(String?) validator,
  }) =>
      GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date ?? firstDate,
            firstDate: firstDate,
            lastDate: DateTime(2100),
            builder: (ctx, child) => Theme(
              data: Theme.of(ctx).copyWith(
                colorScheme: const ColorScheme.light(primary: primaryColor),
              ),
              child: child!,
            ),
          );
          if (picked != null) onPicked(picked);
        },
        child: AbsorbPointer(
          child: TextFormField(
            controller: TextEditingController(
                text: date != null ? DateFormat('MMM dd, yyyy').format(date) : ''),
            decoration: InputDecoration(
              labelText: label,
              hintText: 'Select',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              suffixIcon: const Icon(Icons.calendar_today, size: 18),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
            validator: validator,
          ),
        ),
      );

  // ─────────────────────────────────────────────────────────────────────────
  // EXPIRING PRODUCT CARD
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildExpiringProductCard(Map<String, dynamic> product, String docId) {
    final name     = product['name'] ?? 'Unnamed';
    final stockQty = (product['stockQty'] as num?)?.toInt() ?? 0;
    final imageUrl = product['imageUrl'] as String?;
    final category = product['category'] as String?;
    final expiryDt = _parseDate(product['expiryDate']);
    final daysLeft = expiryDt != null ? expiryDt.difference(DateTime.now()).inDays : null;
    final suggested = daysLeft != null ? _suggestDiscount(daysLeft, stockQty, category) : 0.0;

    Color urgencyColor = Colors.amber;
    String urgencyText = 'Approaching';
    if (daysLeft != null) {
      if (daysLeft <= 1)      { urgencyColor = Colors.red;        urgencyText = 'Critical'; }
      else if (daysLeft <= 3) { urgencyColor = Colors.deepOrange; urgencyText = 'Urgent'; }
      else if (daysLeft <= 5) { urgencyColor = orangeColor;       urgencyText = 'Soon'; }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: urgencyColor.withOpacity(0.35), width: 2),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
              child: (imageUrl != null && imageUrl.isNotEmpty)
                  ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.inventory_2, size: 32, color: Colors.grey)))
                  : const Icon(Icons.inventory_2, size: 32, color: Colors.grey),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('Expires: ${_formatDate(product['expiryDate'])}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                const SizedBox(height: 6),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: urgencyColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      Icon(Icons.warning_amber_rounded, size: 13, color: urgencyColor),
                      const SizedBox(width: 4),
                      Text(
                        daysLeft != null ? '$daysLeft days left • $urgencyText' : urgencyText,
                        style: TextStyle(fontSize: 11, color: urgencyColor, fontWeight: FontWeight.w600),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Text('$stockQty units',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ]),
              ],
            )),
          ]),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: urgencyColor.withOpacity(0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Icon(Icons.auto_awesome, size: 20, color: urgencyColor),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AI Recommendation',
                      style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text('${suggested.toStringAsFixed(0)}% Discount',
                      style: TextStyle(fontSize: 16, color: urgencyColor, fontWeight: FontWeight.bold)),
                ],
              )),
              ElevatedButton(
                onPressed: () => _showPromotionForm(
                  selectedProductIds: [docId],
                  suggestedDiscount: suggested,
                  initialData: {
                    'name'        : 'Expiry Discount – $name',
                    'description' : 'Auto discount for product nearing expiry.',
                    'discountType': 'percentage',
                    'discountRate': suggested,
                    'isActive'    : true,
                    'isAutoExpiry': true,
                    'startDate'   : DateTime.now().toIso8601String(),
                    'endDate'     : expiryDt?.toIso8601String(),
                  },
                ),
                style: ElevatedButton.styleFrom(
                    backgroundColor: urgencyColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0),
                child: const Text('Apply', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PROMOTION CARD
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPromotionCard(Map<String, dynamic> promotion, String docId, bool isUpcoming) {
    final name         = promotion['name'] ?? 'Unnamed';
    final description  = promotion['description'] ?? '';
    final discountType = promotion['discountType'] ?? 'percentage';
    final discountRate = promotion['discountRate'];
    final discountText = promotion['discountText'] ?? '';
    final isActive     = promotion['isActive'] ?? false;
    final applyToAll   = promotion['applyToAll'] ?? false;
    final productIds   = List<String>.from(promotion['productIds'] ?? []);

    return GestureDetector(
      onTap: () => _showPromotionDetails(promotion, docId),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.15)),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(
                    discountType == 'percentage' ? Icons.percent : Icons.card_giftcard,
                    color: primaryColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
              _statusBadge(isUpcoming, isActive),
            ]),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(description,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _infoTile(
                'Discount',
                discountType == 'percentage'
                    ? '${discountRate?.toStringAsFixed(0)}% off'
                    : discountText,
                Icons.local_offer_outlined,
              )),
              Expanded(child: _infoTile(
                'Applies To',
                applyToAll ? 'All Products' : '${productIds.length} product(s)',
                Icons.inventory_2_outlined,
              )),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _infoTile('Start', _formatDate(promotion['startDate']), Icons.play_circle_outline)),
              Expanded(child: _infoTile('End',   _formatDate(promotion['endDate']),   Icons.stop_circle_outlined)),
            ]),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (!isUpcoming)
                  Row(children: [
                    Switch(
                      value: isActive,
                      activeColor: primaryColor,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (val) async {
                        await _firestore.collection('promotions').document(docId).update({'isActive': val});
                        await Future.delayed(const Duration(milliseconds: 300));
                        await _fetchAll();
                      },
                    ),
                    Text(isActive ? 'Active' : 'Inactive',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                  ])
                else
                  const SizedBox(),
                TextButton.icon(
                  onPressed: () => _showPromotionForm(docId: docId, initialData: promotion),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(foregroundColor: primaryColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(bool isUpcoming, bool isActive) {
    final Color bg    = isUpcoming ? Colors.blue.shade50   : isActive ? Colors.green.shade50  : Colors.grey.shade100;
    final Color fg    = isUpcoming ? Colors.blue           : isActive ? Colors.green           : Colors.grey;
    final String label = isUpcoming ? 'Upcoming'           : isActive ? 'Active'               : 'Inactive';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 11)),
    );
  }

  Widget _infoTile(String label, String value, IconData icon) => Row(
    children: [
      Icon(icon, size: 14, color: Colors.grey.shade500),
      const SizedBox(width: 6),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      )),
    ],
  );

  // ─────────────────────────────────────────────────────────────────────────
  // PROMOTION DETAILS DIALOG
  // ─────────────────────────────────────────────────────────────────────────
  void _showPromotionDetails(Map<String, dynamic> promotion, String docId) {
    final name         = promotion['name'] ?? 'Unnamed';
    final description  = promotion['description'] ?? '';
    final discountType = promotion['discountType'] ?? 'percentage';
    final discountRate = promotion['discountRate'];
    final discountText = promotion['discountText'] ?? '';
    final isActive     = promotion['isActive'] ?? false;
    final applyToAll   = promotion['applyToAll'] ?? false;
    final productIds   = List<String>.from(promotion['productIds'] ?? []);
    final isAutoExpiry = promotion['isAutoExpiry'] ?? false;

    final appliedProducts = _products
        .where((p) => productIds.contains(p['id']))
        .map((p) => p['name'] ?? 'Unnamed')
        .toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
          decoration: const BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(children: [
            const Icon(Icons.local_offer, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(name,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17))),
            _statusBadge(false, isActive),
          ]),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isAutoExpiry)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: orangeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Row(children: [
                      Icon(Icons.auto_awesome, color: orangeColor, size: 14),
                      SizedBox(width: 6),
                      Text('Auto Expiry Discount',
                          style: TextStyle(fontSize: 12, color: orangeColor)),
                    ]),
                  ),
                if (description.isNotEmpty) ...[
                  Text(description, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                  const SizedBox(height: 16),
                ],
                const Divider(),
                const SizedBox(height: 12),
                _detailRow('Discount',
                    discountType == 'percentage'
                        ? '${discountRate?.toStringAsFixed(0)}% off'
                        : discountText),
                _detailRow('Type', discountType == 'percentage' ? 'Percentage' : 'Buy X Get Y'),
                _detailRow('Start Date', _formatDate(promotion['startDate'])),
                _detailRow('End Date',   _formatDate(promotion['endDate'])),
                _detailRow('Applies To',
                    applyToAll ? 'All Products' : '${productIds.length} specific product(s)'),
                if (!applyToAll && appliedProducts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6, runSpacing: 6,
                    children: appliedProducts.map((n) => Chip(
                      label: Text(n, style: const TextStyle(fontSize: 12)),
                      backgroundColor: primaryColor.withOpacity(0.08),
                      side: BorderSide(color: primaryColor.withOpacity(0.2)),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    )).toList(),
                  ),
                ],
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Active', style: TextStyle(fontWeight: FontWeight.w600)),
                    Switch(
                      value: isActive,
                      activeColor: primaryColor,
                      onChanged: (val) async {
                        await _firestore.collection('promotions').document(docId).update({'isActive': val});
                        await Future.delayed(const Duration(milliseconds: 300));
                        await _fetchAll();
                        if (mounted) Navigator.of(ctx).pop();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showPromotionForm(docId: docId, initialData: promotion);
            },
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Edit'),
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        Flexible(child: Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            textAlign: TextAlign.end)),
      ],
    ),
  );

  // ─────────────────────────────────────────────────────────────────────────
  // BANNERS + STATS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStatsBar(int active, int upcoming, int expiring) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 8, spreadRadius: 1)],
    ),
    child: Row(children: [
      Expanded(child: _statCell('Active',       '$active',   Colors.green)),
      _divider(),
      Expanded(child: _statCell('Upcoming',     '$upcoming', Colors.blue)),
      _divider(),
      Expanded(child: _statCell('Expiring Soon','$expiring', orangeColor)),
    ]),
  );

  Widget _statCell(String label, String value, Color color) => Column(
    children: [
      Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
      const SizedBox(height: 2),
      Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
    ],
  );

  Widget _divider() => Container(width: 1, height: 36, color: Colors.grey.shade200);

  Widget _buildSmartExpiryBanner() => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
      ),
      const SizedBox(width: 14),
      const Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Smart Expiry Management',
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          SizedBox(height: 3),
          Text('AI suggests discounts for products nearing expiry. Tap "Apply" to auto-fill.',
              style: TextStyle(color: Colors.white, fontSize: 12)),
        ],
      )),
    ]),
  );

  Widget _buildEmptyState(String message, IconData icon) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.grey.shade50,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Center(child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 44, color: Colors.grey.shade300),
        const SizedBox(height: 10),
        Text(message,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center),
      ],
    )),
  );

  Widget _sectionHeader(String title, String subtitle, IconData icon, Color color) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 18),
      ),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      ]),
    ]),
  );

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final expiringProducts = _products.where((p) {
      final dt = _parseDate(p['expiryDate']);
      if (dt == null) return false;
      final days = dt.difference(now).inDays;
      return days >= 0 && days <= 10;
    }).toList();

    // ✅ Lenient filter — only checks isActive + date range (no strict cast)
    final activePromotions = _promotions.where((p) {
      if (p['isActive'] != true) return false;
      final s = _parseDate(p['startDate']);
      final e = _parseDate(p['endDate']);
      if (s == null || e == null) return false;
      final sd = DateTime(s.year, s.month, s.day);
      final ed = DateTime(e.year, e.month, e.day);
      return !today.isBefore(sd) && !today.isAfter(ed);
    }).toList();

    final upcomingPromotions = _promotions.where((p) {
      final s = _parseDate(p['startDate']);
      if (s == null) return false;
      final sd = DateTime(s.year, s.month, s.day);
      return today.isBefore(sd);
    }).toList();

    debugPrint('🔍 Build — total:${_promotions.length} active:${activePromotions.length} upcoming:${upcomingPromotions.length}');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Promotions & Offers',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Smart discount management',
                style: TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchAll,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showPromotionForm,
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Promotion',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : RefreshIndicator(
        onRefresh: _fetchAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildStatsBar(activePromotions.length, upcomingPromotions.length, expiringProducts.length),
              _buildSmartExpiryBanner(),

              _sectionHeader('Products Expiring Soon',
                  '${expiringProducts.length} items within 10 days', Icons.timer_outlined, orangeColor),
              expiringProducts.isEmpty
                  ? _buildEmptyState('No products expiring soon', Icons.check_circle_outline)
                  : Column(children: expiringProducts
                  .map((p) => _buildExpiringProductCard(p, p['id'] as String))
                  .toList()),

              const SizedBox(height: 8),
              _sectionHeader('Active Promotions',
                  '${activePromotions.length} running now', Icons.local_offer, Colors.green),
              activePromotions.isEmpty
                  ? _buildEmptyState('No active promotions', Icons.local_offer_outlined)
                  : Column(children: activePromotions
                  .map((p) => _buildPromotionCard(p, p['id'] as String, false))
                  .toList()),

              const SizedBox(height: 8),
              _sectionHeader('Upcoming Promotions',
                  '${upcomingPromotions.length} scheduled', Icons.schedule, Colors.blue),
              upcomingPromotions.isEmpty
                  ? _buildEmptyState('No upcoming promotions', Icons.schedule_outlined)
                  : Column(children: upcomingPromotions
                  .map((p) => _buildPromotionCard(p, p['id'] as String, true))
                  .toList()),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}