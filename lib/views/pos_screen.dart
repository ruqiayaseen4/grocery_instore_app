import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firedart/firedart.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../views/auth/sign_in_screen.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  static const Color primaryColor = Color(0xFF4A2C5E);

  final Firestore _firestore = Firestore.instance;

  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _manualNameController = TextEditingController();
  final TextEditingController _manualPriceController = TextEditingController();
  final TextEditingController _manualQtyController =
  TextEditingController(text: '1');

  final FocusNode _barcodeFocusNode = FocusNode();

  String _userName = 'Cashier';
  List<Map<String, dynamic>> _cartItems = [];
  double _subtotal = 0.0;
  double _total = 0.0;

  // ─── Customer Loyalty State ───────────────────────────────────────────────
  Map<String, dynamic>? _linkedCustomer;
  String? _linkedCustomerDocId;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _barcodeFocusNode.dispose();
    _barcodeController.dispose();
    _customerNameController.dispose();
    _manualNameController.dispose();
    _manualPriceController.dispose();
    _manualQtyController.dispose();
    super.dispose();
  }

  // ─── Tier Helpers (mirrors customers_screen.dart) ─────────────────────────
  String _getCustomerTier(Map<String, dynamic> customer) {
    final spent = ((customer['totalSpent'] ?? 0.0) as num).toDouble();
    if (spent >= 2000) return 'Platinum';
    if (spent >= 500) return 'Gold';
    return 'Silver';
  }

  int _getTierDiscount(String tier) {
    switch (tier) {
      case 'Platinum':
        return 10;
      case 'Gold':
        return 5;
      default:
        return 2; // Silver
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = await FirebaseAuth.instance.getUser();
      final displayName = user.displayName;
      final email = user.email ?? '';
      setState(() {
        _userName = (displayName != null && displayName.isNotEmpty)
            ? displayName
            : email.split('@').first;
      });
      try {
        final doc =
        await _firestore.collection('users').document(user.id).get();
        final name = doc['name'] as String?;
        if (name != null && name.isNotEmpty && mounted) {
          setState(() => _userName = name);
        }
      } catch (_) {}
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  // ─── Lookup Customer by Phone ─────────────────────────────────────────────
  Future<void> _showLookupCustomerDialog() async {
    final phoneController = TextEditingController();
    bool isSearching = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Lookup Customer',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter the customer phone number to link their loyalty account',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),
              const Text('Phone Number',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'e.g. 03001234567',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.phone),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 14, color: Colors.amber.shade700),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Spaces and dashes are ignored. '
                            '03001234567 and 0300-123-4567 both work.',
                        style: TextStyle(
                            fontSize: 11, color: Colors.amber.shade800),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: isSearching
                    ? null
                    : () async {
                  final rawPhone = phoneController.text.trim();
                  if (rawPhone.isEmpty) return;

                  setDialogState(() => isSearching = true);

                  final normalizedInput =
                  rawPhone.replaceAll(RegExp(r'[\s\-\.]'), '');

                  try {
                    final allDocs =
                    await _firestore.collection('customers').get();

                    Document? matchedDoc;
                    for (final doc in allDocs) {
                      final storedPhone =
                      (doc['phone'] as String? ?? '').trim();
                      final normalizedStored = storedPhone
                          .replaceAll(RegExp(r'[\s\-\.]'), '');

                      if (normalizedStored == normalizedInput) {
                        matchedDoc = doc;
                        break;
                      }
                    }

                    if (!ctx.mounted) return;

                    if (matchedDoc == null) {
                      setDialogState(() => isSearching = false);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'No customer found with phone: $rawPhone\n'
                                    'Tip: Check the exact number saved in the Customers page.'),
                            backgroundColor: Colors.orange,
                            duration: const Duration(seconds: 4),
                          ),
                        );
                      }
                      return;
                    }

                    final data =
                    Map<String, dynamic>.from(matchedDoc.map);
                    data['_docId'] = matchedDoc.id;

                    setState(() {
                      _linkedCustomer = data;
                      _linkedCustomerDocId = matchedDoc!.id;
                      _customerNameController.text =
                          data['name'] ?? '';
                      // Recalculate totals with discount
                      _updateTotals();
                    });

                    Navigator.pop(ctx);

                    final tier = _getCustomerTier(data);
                    final discountPct = _getTierDiscount(tier);

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              '✅ Linked: ${data['name']} ($tier) — '
                                  '${data['loyaltyPoints'] ?? 0} pts · $discountPct% discount applied'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    setDialogState(() => isSearching = false);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.red),
                      );
                    }
                  }
                },
                child: isSearching
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
                    : const Text('Lookup Customer',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Remove linked customer ───────────────────────────────────────────────
  void _removeLinkedCustomer() {
    setState(() {
      _linkedCustomer = null;
      _linkedCustomerDocId = null;
      _customerNameController.clear();
      _updateTotals(); // recalculate without discount
    });
  }

  // ─── Sign Out & go to SignIn ──────────────────────────────────────────────
  Future<void> _signOutAndGoToSignIn() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final authVM = Provider.of<AuthViewModel>(context, listen: false);
      await authVM.signOut();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
      );
    }
  }

  // ─── Add Item Dialog ──────────────────────────────────────────────────────
  Future<void> _showAddItemDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.keyboard, color: primaryColor),
              title: const Text('Enter Barcode Manually'),
              onTap: () {
                Navigator.pop(context);
                _barcodeController.clear();
                _barcodeFocusNode.requestFocus();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                      Text('Type barcode and press Enter or Add')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: primaryColor),
              title: const Text('Manual Product Entry (no barcode)'),
              onTap: () {
                Navigator.pop(context);
                _showManualEntryForm();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // ─── Add Item from Barcode ────────────────────────────────────────────────
  Future<void> _addItemFromBarcode() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) return;
    try {
      final docs = await _firestore
          .collection('products')
          .where('barcode', isEqualTo: barcode)
          .limit(1)
          .get();
      if (docs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Product not found'),
                backgroundColor: Colors.red),
          );
        }
        return;
      }
      final doc = docs.first;
      final product = Map<String, dynamic>.from(doc.map);
      final stock = (product['stockQty'] as num?)?.toInt() ?? 0;
      if (stock <= 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Out of stock'),
                backgroundColor: Colors.orange),
          );
        }
        return;
      }
      product['id'] = doc.id;
      product['qty'] = 1;
      setState(() {
        _cartItems.add(product);
        _updateTotals();
        _barcodeController.clear();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ─── Manual Entry Form ────────────────────────────────────────────────────
  Future<void> _showManualEntryForm() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Manual Add Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _manualNameController,
                decoration: const InputDecoration(
                    labelText: 'Product Name',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _manualPriceController,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Price (Rs.)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _manualQtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final name = _manualNameController.text.trim();
                final price =
                    double.tryParse(_manualPriceController.text.trim()) ??
                        0.0;
                final qty =
                    int.tryParse(_manualQtyController.text.trim()) ?? 1;
                if (name.isEmpty || price <= 0 || qty <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Invalid input'),
                          backgroundColor: Colors.red));
                  return;
                }
                setState(() {
                  _cartItems.add(
                      {'name': name, 'price': price, 'qty': qty, 'id': ''});
                  _updateTotals();
                });
                _manualNameController.clear();
                _manualPriceController.clear();
                _manualQtyController.text = '1';
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // ─── Quick Access ─────────────────────────────────────────────────────────
  void _addQuickAccessItem(Map<String, dynamic> product) {
    final stock = (product['stockQty'] as num?)?.toInt() ?? 0;
    if (stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Out of stock'), backgroundColor: Colors.orange),
      );
      return;
    }
    final item = Map<String, dynamic>.from(product);
    item['qty'] = 1;
    setState(() {
      _cartItems.add(item);
      _updateTotals();
    });
  }

  // ─── Cart Controls ────────────────────────────────────────────────────────
  void _increaseQty(int index) {
    setState(() {
      final item = _cartItems[index];
      final stock = (item['stockQty'] as num?)?.toInt() ?? 999;
      final currentQty = item['qty'] as int? ?? 1;
      if (currentQty < stock) {
        item['qty'] = currentQty + 1;
        _updateTotals();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Not enough stock'),
            backgroundColor: Colors.orange));
      }
    });
  }

  void _decreaseQty(int index) {
    setState(() {
      final item = _cartItems[index];
      final currentQty = item['qty'] as int? ?? 1;
      if (currentQty > 1) {
        item['qty'] = currentQty - 1;
        _updateTotals();
      } else {
        _cartItems.removeAt(index);
        _updateTotals();
      }
    });
  }

  // ─── Update Totals (with tier discount) ───────────────────────────────────
  void _updateTotals() {
    _subtotal = _cartItems.fold(0.0, (sum, item) {
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final qty = item['qty'] as int? ?? 1;
      return sum + (price * qty);
    });

    if (_linkedCustomer != null) {
      final tier = _getCustomerTier(_linkedCustomer!);
      final discountPct = _getTierDiscount(tier);
      final discountAmt = _subtotal * discountPct / 100;
      _total = _subtotal - discountAmt;
    } else {
      _total = _subtotal;
    }
  }

  // ─── Month/Year Picker ────────────────────────────────────────────────────
  Future<String?> _showMonthYearPicker(BuildContext context) async {
    final now = DateTime.now();
    int selectedMonth = now.month;
    int selectedYear = now.year;

    final years = List.generate(11, (i) => now.year + i);
    final months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return showDialog<String>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setPickerState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.calendar_today, color: primaryColor),
                  const SizedBox(width: 8),
                  const Text('Select Expiry Date',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Year',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                              fontSize: 14)),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: years.length,
                        itemBuilder: (_, i) {
                          final yr = years[i];
                          final isSelected = yr == selectedYear;
                          return GestureDetector(
                            onTap: () =>
                                setPickerState(() => selectedYear = yr),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryColor
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isSelected
                                      ? primaryColor
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Text(
                                '$yr',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Month',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                              fontSize: 14)),
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 1.6,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                      ),
                      itemCount: 12,
                      itemBuilder: (_, i) {
                        final monthNum = i + 1;
                        final isSelected = monthNum == selectedMonth;
                        final isPast = selectedYear == now.year &&
                            monthNum < now.month;
                        return GestureDetector(
                          onTap: isPast
                              ? null
                              : () => setPickerState(
                                  () => selectedMonth = monthNum),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryColor
                                  : isPast
                                  ? Colors.grey.shade200
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? primaryColor
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                months[i].substring(0, 3),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? Colors.white
                                      : isPast
                                      ? Colors.grey
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: primaryColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.credit_card,
                              color: primaryColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Expiry: ${selectedMonth.toString().padLeft(2, '0')}/${selectedYear.toString().substring(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, null),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final mm =
                    selectedMonth.toString().padLeft(2, '0');
                    final yy = selectedYear.toString().substring(2);
                    Navigator.pop(ctx, '$mm/$yy');
                  },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ─── HTML Receipt Builder ─────────────────────────────────────────────────
  String _buildReceiptHtml(String paymentMethod) {
    final now = DateTime.now();
    final dateStr = DateFormat('M/d/yyyy').format(now);
    final timeStr = DateFormat('h:mm:ss a').format(now);
    final receiptNo = (now.millisecondsSinceEpoch % 100000).toString();
    final customerName = _customerNameController.text.trim().isEmpty
        ? 'Walk-in'
        : _customerNameController.text.trim();

    // ── Tier & discount calculation ──────────────────────────────────────────
    String tier = '';
    int discountPct = 0;
    double discountAmt = 0.0;

    if (_linkedCustomer != null) {
      tier = _getCustomerTier(_linkedCustomer!);
      discountPct = _getTierDiscount(tier);
      discountAmt = _subtotal * discountPct / 100;
    }

    // ── Loyalty header block ─────────────────────────────────────────────────
    final loyaltyHeader = _linkedCustomer != null
        ? '''
    <div class="loyalty-block">
      <div class="info-row"><strong>Loyalty Member:</strong> ${_linkedCustomer!['name'] ?? ''}</div>
      <div class="info-row"><strong>Tier:</strong> $tier</div>
      <div class="info-row"><strong>Current Points:</strong> ${_linkedCustomer!['loyaltyPoints'] ?? 0} pts</div>
    </div>'''
        : '';

    // ── Item rows ────────────────────────────────────────────────────────────
    final itemRows = _cartItems.map((item) {
      final name = item['name'] ?? 'Item';
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final qty = item['qty'] as int? ?? 1;
      final total = price * qty;
      return '''
        <tr>
          <td>$name</td>
          <td style="text-align:center;">$qty</td>
          <td style="text-align:right;">Rs.${price.toStringAsFixed(0)}</td>
          <td style="text-align:right;">Rs.${total.toStringAsFixed(0)}</td>
        </tr>''';
    }).join('\n');

    // ── Discount line (shown in green) ───────────────────────────────────────
    final loyaltyDiscountLine = _linkedCustomer != null
        ? '<div class="row" style="color:green;"><span>Loyalty Discount ($tier · $discountPct%):</span><span>-Rs.${discountAmt.toStringAsFixed(0)}</span></div>'
        : '';

    // ── Earned points ────────────────────────────────────────────────────────
    final earnedPoints =
    _linkedCustomer != null ? (_total / 10).floor() : 0;
    final newBalance = _linkedCustomer != null
        ? ((_linkedCustomer!['loyaltyPoints'] ?? 0) as int) + earnedPoints
        : 0;

    final loyaltyFooter = _linkedCustomer != null
        ? '''
    <div class="loyalty-footer">
      <div class="row" style="color:green;font-weight:bold;">
        <span>Points Earned:</span><span>+$earnedPoints pts</span>
      </div>
      <div class="row" style="color:green;">
        <span>New Balance:</span><span>$newBalance pts</span>
      </div>
      <div style="text-align:center;margin-top:6px;font-size:12px;color:#555;">
        Thank you for being a $tier member!
      </div>
    </div>'''
        : '';

    return '''<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <title>Receipt - Bint-e-Yaseen</title>
  <style>
    * { margin:0; padding:0; box-sizing:border-box; }
    body {
      font-family: 'Courier New', Courier, monospace;
      background: #d0d0d0;
      display: flex;
      justify-content: center;
      padding: 40px 20px;
      min-height: 100vh;
    }
    .page {
      background: white;
      width: 680px;
      min-height: 900px;
      padding: 48px 60px;
      box-shadow: 0 4px 24px rgba(0,0,0,0.18);
    }
    .store-name {
      text-align: center;
      font-size: 22px;
      font-weight: bold;
      letter-spacing: 3px;
      text-transform: uppercase;
      margin-bottom: 6px;
    }
    .tagline { text-align:center; font-size:13px; margin-bottom:14px; }
    .divider { border:none; border-top:2px dashed #333; margin:10px 0; }
    .info-row { font-size:13px; margin:4px 0; }
    .loyalty-block {
      margin: 10px 0;
      padding: 10px 12px;
      border: 1px dashed #888;
      border-radius: 6px;
      background: #fafafa;
    }
    table { width:100%; border-collapse:collapse; margin:12px 0; font-size:13px; }
    thead tr th { text-align:left; padding:4px 0; border-bottom:1px solid #333; font-weight:bold; }
    thead tr th:nth-child(2) { text-align:center; }
    thead tr th:nth-child(3), thead tr th:nth-child(4) { text-align:right; }
    tbody tr td { padding:5px 0; }
    .totals { margin-top:10px; font-size:13px; }
    .totals .row { display:flex; justify-content:space-between; margin:4px 0; }
    .totals .grand-total { font-size:17px; font-weight:bold; margin-top:6px; }
    .loyalty-footer {
      margin-top: 10px;
      padding: 10px 12px;
      border: 1px dashed #4CAF50;
      border-radius: 6px;
      background: #f0fff0;
      font-size: 13px;
    }
    .loyalty-footer .row { display:flex; justify-content:space-between; margin:4px 0; }
    .footer { text-align:center; font-size:13px; margin-top:18px; }
    @media print {
      body { background:white; padding:0; }
      .page { box-shadow:none; padding:20px; }
    }
  </style>
</head>
<body>
  <div class="page">
    <div class="store-name">Bint-e-Yaseen</div>
    <div class="tagline">Thank You For Shopping!</div>
    <hr class="divider"/>
    <div class="info-row">Date: $dateStr</div>
    <div class="info-row">Time: $timeStr</div>
    <div class="info-row">Cashier: $_userName</div>
    <div class="info-row">Customer: $customerName</div>
    <div class="info-row">Receipt #: $receiptNo</div>
    <div class="info-row">Payment: $paymentMethod</div>
    $loyaltyHeader
    <hr class="divider"/>
    <table>
      <thead>
        <tr><th>Item</th><th>Qty</th><th>Price</th><th>Total</th></tr>
      </thead>
      <tbody>$itemRows</tbody>
    </table>
    <hr class="divider"/>
    <div class="totals">
      <div class="row"><span>Subtotal:</span><span>Rs.${_subtotal.toStringAsFixed(0)}</span></div>
      $loyaltyDiscountLine
      <div class="row grand-total"><span>TOTAL:</span><span>Rs.${_total.toStringAsFixed(0)}</span></div>
    </div>
    $loyaltyFooter
    <hr class="divider"/>
    <div class="footer">
      <div>Thank you for your business!</div>
      <div>Visit us again soon!</div>
    </div>
  </div>
</body>
</html>''';
  }

  Future<String> _saveReceiptHtml(String html) async {
    Directory dir;
    try {
      final home = Platform.environment['USERPROFILE'] ??
          Platform.environment['HOME'] ??
          '';
      final desktop =
      Directory('$home${Platform.pathSeparator}Desktop');
      dir = desktop.existsSync()
          ? desktop
          : await getApplicationDocumentsDirectory();
    } catch (_) {
      dir = await getApplicationDocumentsDirectory();
    }

    final receiptsDir =
    Directory('${dir.path}${Platform.pathSeparator}Receipts');
    if (!receiptsDir.existsSync()) {
      receiptsDir.createSync(recursive: true);
    }

    final fileName =
        'Receipt_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.html';
    final file =
    File('${receiptsDir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(html);
    return file.path;
  }

  Future<void> _openInBrowser(String filePath) async {
    try {
      if (Platform.isWindows) {
        await Process.run('cmd', ['/c', 'start', '', filePath]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [filePath]);
      } else {
        await Process.run('xdg-open', [filePath]);
      }
    } catch (e) {
      debugPrint('Could not open browser: $e');
    }
  }

  // ─── Card Payment Dialog ──────────────────────────────────────────────────
  Future<void> _showCardPaymentDialog() async {
    final cardNumberController = TextEditingController();
    final cardHolderController = TextEditingController();
    final cvvController = TextEditingController();
    String selectedExpiry = '';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Card Payment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Enter Card Details',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: cardNumberController,
                      keyboardType: TextInputType.number,
                      maxLength: 16,
                      decoration: const InputDecoration(
                        labelText: 'Card Number',
                        hintText: '1234 5678 9012 3456',
                        prefixIcon: Icon(Icons.credit_card),
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cardHolderController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Card Holder Name',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final picked =
                              await _showMonthYearPicker(context);
                              if (picked != null) {
                                setDialogState(
                                        () => selectedExpiry = picked);
                              }
                            },
                            child: AbsorbPointer(
                              child: TextField(
                                readOnly: true,
                                decoration: InputDecoration(
                                  labelText: 'Expiry (MM/YY)',
                                  hintText: selectedExpiry.isEmpty
                                      ? 'Tap to select'
                                      : selectedExpiry,
                                  prefixIcon: const Icon(
                                      Icons.calendar_month,
                                      color: primaryColor),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: selectedExpiry.isNotEmpty
                                          ? primaryColor
                                          : Colors.grey,
                                    ),
                                  ),
                                  suffixText: selectedExpiry.isNotEmpty
                                      ? selectedExpiry
                                      : null,
                                  suffixStyle: const TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                controller: TextEditingController(
                                    text: selectedExpiry),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            maxLength: 3,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'CVV',
                              prefixIcon: Icon(Icons.lock),
                              border: OutlineInputBorder(),
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (selectedExpiry.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border:
                          Border.all(color: Colors.green.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle,
                                color: Colors.green, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Expiry set: $selectedExpiry',
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white),
                  onPressed: () {
                    if (cardNumberController.text.trim().length == 16 &&
                        cardHolderController.text.trim().isNotEmpty &&
                        selectedExpiry.isNotEmpty &&
                        cvvController.text.trim().length == 3) {
                      Navigator.pop(context, true);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Please fill all card details correctly'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text('Confirm Payment'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      await _completePayment('Card', printReceipt: true);
    }
  }

  // ─── Complete Payment ─────────────────────────────────────────────────────
  Future<void> _completePayment(String paymentMethod,
      {bool printReceipt = false}) async {
    if (_cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Cart is empty'),
          backgroundColor: Colors.orange));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Processing payment...'),
            ]),
          ),
        ),
      ),
    );

    try {
      // ── Check & update stock ──────────────────────────────────────────────
      final productUpdates = <String, int>{};
      for (var item in _cartItems) {
        final productId = item['id'] as String?;
        final requestedQty = item['qty'] as int? ?? 1;
        if (productId == null || productId.isEmpty) continue;
        final productDoc = await _firestore
            .collection('products')
            .document(productId)
            .get();
        final currentStock =
            (productDoc['stockQty'] as num?)?.toInt() ?? 0;
        if (currentStock < requestedQty) {
          throw Exception(
              'Insufficient stock for "${item['name']}" '
                  '(Available: $currentStock, Needed: $requestedQty)');
        }
        productUpdates[productId] = currentStock - requestedQty;
      }

      for (var entry in productUpdates.entries) {
        await _firestore
            .collection('products')
            .document(entry.key)
            .update({'stockQty': entry.value});
      }

      // ── Build receipt (uses already-calculated _subtotal / _total) ────────
      final receiptHtml = _buildReceiptHtml(paymentMethod);

      // ── Tier discount info for order record ───────────────────────────────
      String tier = '';
      int discountPct = 0;
      double discountAmt = 0.0;
      if (_linkedCustomer != null) {
        tier = _getCustomerTier(_linkedCustomer!);
        discountPct = _getTierDiscount(tier);
        discountAmt = _subtotal * discountPct / 100;
      }

      // ── Save order ────────────────────────────────────────────────────────
      await _firestore.collection('orders').add({
        'cashier': _userName,
        'customerName': _customerNameController.text.trim().isEmpty
            ? 'Walk-in'
            : _customerNameController.text.trim(),
        'customerId': _linkedCustomerDocId ?? '',
        'items': _cartItems
            .map((item) => {
          'name': item['name'],
          'price': item['price'],
          'qty': item['qty'],
          'id': item['id'] ?? '',
        })
            .toList(),
        'subtotal': _subtotal,
        'discountTier': tier,
        'discountPercent': discountPct,
        'discountAmount': discountAmt,
        'total': _total,
        'totalAmount': _total,
        'paymentMethod': paymentMethod,
        'orderDate': DateTime.now().toIso8601String(),
        'status': 'Completed',
      });

      // ── Award loyalty points (1 pt per Rs.10 of discounted total) ─────────
      int earnedPoints = 0;
      if (_linkedCustomerDocId != null && _linkedCustomer != null) {
        try {
          earnedPoints = (_total / 10).floor();
          final currentPoints =
              (_linkedCustomer!['loyaltyPoints'] as num?)?.toInt() ?? 0;
          final newPoints = currentPoints + earnedPoints;
          final currentSpent =
              (_linkedCustomer!['totalSpent'] as num?)?.toDouble() ?? 0.0;
          final currentOrders =
              (_linkedCustomer!['ordersCount'] as num?)?.toInt() ?? 0;

          await _firestore
              .collection('customers')
              .document(_linkedCustomerDocId!)
              .update({
            'loyaltyPoints': newPoints,
            'totalSpent': currentSpent + _total,
            'ordersCount': currentOrders + 1,
            'updatedAt': DateTime.now().toIso8601String(),
          });
        } catch (e) {
          debugPrint('Loyalty update error: $e');
        }
      }

      if (mounted) Navigator.pop(context);

      // ── Print receipt ─────────────────────────────────────────────────────
      String? savedPath;
      if (printReceipt) {
        try {
          savedPath = await _saveReceiptHtml(receiptHtml);
          await _openInBrowser(savedPath);
        } catch (e) {
          debugPrint('Receipt save/open error: $e');
        }
      }

      // ── Reset state ───────────────────────────────────────────────────────
      setState(() {
        _cartItems.clear();
        _subtotal = 0.0;
        _total = 0.0;
        _customerNameController.clear();
        _linkedCustomer = null;
        _linkedCustomerDocId = null;
      });

      if (mounted) {
        String msg = '✅ Payment successful via $paymentMethod!';
        if (discountPct > 0) {
          msg += ' $discountPct% $tier discount applied.';
        }
        if (earnedPoints > 0) {
          msg += ' +$earnedPoints loyalty pts earned.';
        }
        if (printReceipt && savedPath != null) {
          msg += ' Receipt opened in browser.';
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('❌ Payment failed: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        ));
      }
    }
  }

  void _clearCart() {
    setState(() {
      _cartItems.clear();
      _subtotal = 0.0;
      _total = 0.0;
    });
  }

  // ─── UI ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // Compute discount info for live UI display
    final String liveTier =
    _linkedCustomer != null ? _getCustomerTier(_linkedCustomer!) : '';
    final int liveDiscountPct =
    _linkedCustomer != null ? _getTierDiscount(liveTier) : 0;
    final double liveDiscountAmt =
    _linkedCustomer != null ? _subtotal * liveDiscountPct / 100 : 0.0;

    return WillPopScope(
      onWillPop: () async {
        await _signOutAndGoToSignIn();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: primaryColor,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Cashier POS',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Text('Cashier: $_userName',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 12)),
            ],
          ),
          actions: [
            // ── Customer loyalty pill OR "Add Customer" button ────────────
            if (_linkedCustomer != null)
              Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: GestureDetector(
                  onTap: _showLookupCustomerDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person,
                            color: Colors.white, size: 15),
                        const SizedBox(width: 5),
                        Text(
                          '${_linkedCustomer!['name']}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade600,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_linkedCustomer!['loyaltyPoints'] ?? 0} pts',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: _removeLinkedCustomer,
                          child: const Icon(Icons.close,
                              color: Colors.white70, size: 15),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white60),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                  ),
                  icon: const Icon(Icons.person_search, size: 17),
                  label: const Text('Add Customer',
                      style: TextStyle(fontSize: 12)),
                  onPressed: _showLookupCustomerDialog,
                ),
              ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              tooltip: 'Log Out',
              onPressed: _signOutAndGoToSignIn,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: primaryColor,
          child: const Icon(Icons.add, color: Colors.white),
          onPressed: _showAddItemDialog,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Loyalty info card (shown when customer linked) ──────────
                if (_linkedCustomer != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: primaryColor.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                          primaryColor.withOpacity(0.15),
                          radius: 22,
                          child: Text(
                            (_linkedCustomer!['name'] as String? ?? '?')
                                .isNotEmpty
                                ? (_linkedCustomer!['name'] as String)[0]
                                .toUpperCase()
                                : '?',
                            style: const TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                _linkedCustomer!['name'] ?? '',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14),
                              ),
                              Text(
                                '$liveTier Customer  •  ${_linkedCustomer!['phone'] ?? ''}',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius:
                                BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.amber.shade400),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.stars,
                                      color: Colors.amber.shade700,
                                      size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${_linkedCustomer!['loyaltyPoints'] ?? 0} pts',
                                    style: TextStyle(
                                        color: Colors.amber.shade800,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            // ── Live discount badge ─────────────────────────
                            if (liveDiscountPct > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius:
                                  BorderRadius.circular(10),
                                  border: Border.all(
                                      color: Colors.green.shade300),
                                ),
                                child: Text(
                                  '$liveDiscountPct% $liveTier discount',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.green.shade700,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            const SizedBox(height: 2),
                            Text(
                              'Earning: +${(_total / 10).floor()} pts',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // ── Barcode input ───────────────────────────────────────────
                TextField(
                  controller: _barcodeController,
                  focusNode: _barcodeFocusNode,
                  decoration: InputDecoration(
                    labelText: 'Barcode',
                    hintText:
                    'Type or scan barcode here and press Enter',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.qr_code_scanner),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () =>
                                _barcodeController.clear()),
                        IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: primaryColor),
                          tooltip: 'Add item',
                          onPressed: _addItemFromBarcode,
                        ),
                      ],
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onSubmitted: (_) => _addItemFromBarcode(),
                ),
                const SizedBox(height: 16),

                // ── Quick Access ────────────────────────────────────────────
                const Text('Quick Access',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: FutureBuilder<List<Document>>(
                    future: _firestore
                        .collection('products')
                        .limit(10)
                        .get(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator(
                                strokeWidth: 2));
                      }
                      final docs = snapshot.data ?? [];
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = Map<String, dynamic>.from(
                              docs[index].map);
                          data['id'] = docs[index].id;
                          final name = data['name'] ?? 'Unnamed';
                          final price =
                              (data['price'] as num?)?.toDouble() ??
                                  0.0;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () =>
                                  _addQuickAccessItem(data),
                              borderRadius:
                              BorderRadius.circular(12),
                              child: Container(
                                width: 100,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius:
                                  BorderRadius.circular(12),
                                  border: Border.all(
                                      color: Colors.grey.shade300),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    Text(name,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            fontSize: 12),
                                        maxLines: 2,
                                        overflow:
                                        TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rs. ${price.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // ── Customer Name (auto-filled when linked) ─────────────────
                TextField(
                  controller: _customerNameController,
                  decoration: InputDecoration(
                    labelText: 'Customer Name (optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Cart Items ──────────────────────────────────────────────
                _cartItems.isEmpty
                    ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text('Cart is empty',
                        style: TextStyle(
                            color: Colors.grey, fontSize: 16)),
                  ),
                )
                    : Column(
                  children: _cartItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final name = item['name'] ?? 'Unnamed';
                    final price =
                        (item['price'] as num?)?.toDouble() ?? 0.0;
                    final qty = item['qty'] as int? ?? 1;
                    final itemTotal = price * qty;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(name,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight:
                                          FontWeight.w600)),
                                  Text(
                                      'Rs. ${price.toStringAsFixed(0)} × $qty',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color:
                                          Colors.grey[700])),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 20,
                                      color: Colors.red),
                                  onPressed: () =>
                                      _decreaseQty(index),
                                ),
                                Text('$qty',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                        FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(
                                      Icons.add_circle_outline,
                                      size: 20,
                                      color: Colors.green),
                                  onPressed: () =>
                                      _increaseQty(index),
                                ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            Text(
                                'Rs. ${itemTotal.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // ── Totals ──────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal',
                        style: TextStyle(fontSize: 16)),
                    Text('Rs. ${_subtotal.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 16)),
                  ],
                ),

                // ── Live discount row ───────────────────────────────────────
                if (_linkedCustomer != null && liveDiscountAmt > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Loyalty Discount ($liveTier · $liveDiscountPct%)',
                        style: TextStyle(
                            fontSize: 14, color: Colors.green.shade700),
                      ),
                      Text(
                        '-Rs. ${liveDiscountAmt.toStringAsFixed(0)}',
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    Text('Rs. ${_total.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                  ],
                ),

                // ── Loyalty earning preview ─────────────────────────────────
                if (_linkedCustomer != null && _total > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.stars,
                              color: Colors.amber.shade600, size: 16),
                          const SizedBox(width: 4),
                          const Text('Loyalty Points to Earn',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey)),
                        ],
                      ),
                      Text(
                        '+${(_total / 10).floor()} pts',
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                // ── Payment Buttons ─────────────────────────────────────────
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.monetization_on, size: 20),
                      label: const Text('Cash'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding:
                        const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () =>
                          _completePayment('Cash', printReceipt: false),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.credit_card, size: 20),
                      label: const Text('Card'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: primaryColor,
                        side: const BorderSide(color: primaryColor),
                        padding:
                        const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _showCardPaymentDialog,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side:
                              const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                            ),
                            onPressed: _clearCart,
                            child: const Text('Clear'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.print, size: 20),
                            label: const Text('Pay & Print'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                            ),
                            onPressed: () => _completePayment('Cash',
                                printReceipt: true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }
}