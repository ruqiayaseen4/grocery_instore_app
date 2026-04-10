import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firedart/firedart.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

// ─────────────────────────────────────────────────────────────────────────────
// pubspec.yaml — only these dependencies needed (remove zxing_lib/flutter_zxing):
//
//   image_picker: ^1.1.2
//   image: ^4.1.3
//   http: ^1.2.0
//   intl: any
//   firedart: any
//
// Barcode scanning strategy (no native decoder needed):
//   1. USB scanner   → types barcode directly into the text field + Enter
//   2. Camera/Gallery→ shows image, user types the barcode number they see
//   3. Manual        → type barcode by hand, fetch from Open Food Facts
// ─────────────────────────────────────────────────────────────────────────────

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final Firestore _firestore = Firestore.instance;
  final _searchController = TextEditingController();

  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All', 'Vegetables', 'Fruits', 'Dairy', 'Essentials', 'Others'
  ];

  final _nameController        = TextEditingController();
  final _barcodeController     = TextEditingController();
  final _priceController       = TextEditingController();
  final _stockQtyController    = TextEditingController();
  final _minStockController    = TextEditingController();
  final _descriptionController = TextEditingController();
  final _expiryDateController  = TextEditingController();
  final _promotionIdController = TextEditingController();
  final _categoryController    = TextEditingController();

  String? _editingDocId;
  String? _existingImagePath;
  String? _pickedImagePath;

  List<Map<String, dynamic>> _products = [];
  bool _isLoading  = true;
  bool _isFetching = false;

  static const Color primaryColor = Color(0xFF4A2C5E);

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _stockQtyController.dispose();
    _minStockController.dispose();
    _descriptionController.dispose();
    _expiryDateController.dispose();
    _promotionIdController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  // ─── Fetch Products ────────────────────────────────────────────────────────
  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final docs = await _firestore.collection('products').get();
      if (mounted) {
        setState(() {
          _products = docs
              .map((d) => {'id': d.id, ...Map<String, dynamic>.from(d.map)})
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── Image Picker for Product Image ───────────────────────────────────────
  Future<void> _pickImage(StateSetter setDialogState) async {
    final XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null) {
      setDialogState(() => _pickedImagePath = image.path);
    }
  }

  void _removeImage(StateSetter setDialogState) {
    setDialogState(() {
      _pickedImagePath   = null;
      _existingImagePath = null;
    });
  }

  // ─── Pick image then show barcode-confirm dialog ───────────────────────────
  Future<void> _pickBarcodeImage(StateSetter setDialogState) async {
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );
      if (image == null) return;
      _showBarcodeConfirmDialog(setDialogState, image.path);
    } catch (e) {
      _showErrorSnackbar('Could not open gallery: $e');
    }
  }

  // ─── Camera capture ────────────────────────────────────────────────────────
  Future<void> _scanWithCamera(StateSetter setDialogState) async {
    try {
      final XFile? photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 100,
      );
      if (photo == null) return;
      _showBarcodeConfirmDialog(setDialogState, photo.path);
    } catch (e) {
      _showErrorSnackbar(
          '📷 Camera not available. Use Gallery or USB scanner instead.');
      debugPrint('Camera error: $e');
    }
  }

  // ─── Show image + ask user to type the barcode number ─────────────────────
  void _showBarcodeConfirmDialog(
      StateSetter setDialogState, String imagePath) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.qr_code_scanner, color: primaryColor),
          SizedBox(width: 8),
          Flexible(
            child: Text('Enter Barcode',
                style: TextStyle(
                    color: primaryColor, fontWeight: FontWeight.bold)),
          ),
        ]),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(imagePath),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Type the barcode number shown in the image:',
                style: TextStyle(fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Barcode number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.qr_code),
                ),
                onSubmitted: (v) async {
                  final val = v.trim();
                  if (val.isNotEmpty) {
                    setDialogState(() => _barcodeController.text = val);
                    Navigator.pop(ctx);
                    await _autoFillProductDetails(val, setDialogState);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white),
            onPressed: () async {
              final val = ctrl.text.trim();
              if (val.isNotEmpty) {
                setDialogState(() => _barcodeController.text = val);
                Navigator.pop(ctx);
                _showSuccessSnackbar('✅ Barcode set: $val');
                await _autoFillProductDetails(val, setDialogState);
              }
            },
            child: const Text('Fetch & Fill'),
          ),
        ],
      ),
    );
  }

  // ─── Manual Barcode Entry ──────────────────────────────────────────────────
  void _showManualBarcodeEntry(StateSetter setDialogState) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Enter Barcode',
            style: TextStyle(
                color: primaryColor, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            labelText: 'Barcode number',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.qr_code),
            hintText: 'Type or paste barcode here',
          ),
          onSubmitted: (value) async {
            final v = value.trim();
            if (v.isNotEmpty) {
              setDialogState(() => _barcodeController.text = v);
              Navigator.pop(ctx);
              await _autoFillProductDetails(v, setDialogState);
            }
          },
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white),
            onPressed: () async {
              final v = ctrl.text.trim();
              if (v.isNotEmpty) {
                setDialogState(() => _barcodeController.text = v);
                Navigator.pop(ctx);
                _showSuccessSnackbar('✅ Barcode entered: $v');
                await _autoFillProductDetails(v, setDialogState);
              }
            },
            child: const Text('Fetch & Fill'),
          ),
        ],
      ),
    );
  }

  // ─── Fetch Product Details from Open Food Facts API ───────────────────────
  Future<Map<String, dynamic>?> _fetchProductFromBarcode(
      String barcode) async {
    try {
      final url =
          'https://world.openfoodfacts.org/api/v0/product/$barcode.json';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1) {
          final product = data['product'];
          return {
            'name': product['product_name'] ?? '',
            'brand': product['brands'] ?? '',
            'description':
            product['generic_name'] ?? product['categories'] ?? '',
            'imageUrl': product['image_url'] ?? '',
            'category': _extractCategory(product['categories'] ?? ''),
          };
        }
      }
      return null;
    } catch (e) {
      debugPrint('API error: $e');
      return null;
    }
  }

  String _extractCategory(String categories) {
    final lc = categories.toLowerCase();
    if (lc.contains('vegetable')) return 'Vegetables';
    if (lc.contains('fruit'))     return 'Fruits';
    if (lc.contains('dairy'))     return 'Dairy';
    if (lc.contains('essential')) return 'Essentials';
    return 'Others';
  }

  // ─── Auto Fill from API ────────────────────────────────────────────────────
  Future<void> _autoFillProductDetails(
      String barcode, StateSetter setDialogState) async {
    setDialogState(() => _isFetching = true);
    try {
      if (_editingDocId == null) {
        final existing = await _firestore
            .collection('products')
            .where('barcode', isEqualTo: barcode)
            .get();
        if (existing.isNotEmpty) {
          _showWarningSnackbar(
              '⚠️ Product with this barcode already exists!');
          setDialogState(() => _isFetching = false);
          return;
        }
      }

      final details = await _fetchProductFromBarcode(barcode);
      if (details != null) {
        setDialogState(() {
          if ((details['name'] as String).isNotEmpty)
            _nameController.text = details['name']!;
          if ((details['description'] as String).isNotEmpty)
            _descriptionController.text = details['description']!;
          final cat = details['category'] as String;
          if (cat.isNotEmpty && cat != 'Others')
            _categoryController.text = cat;
          final imgUrl = details['imageUrl'] as String;
          if (imgUrl.isNotEmpty) _pickedImagePath = imgUrl;
        });
        _showSuccessSnackbar(
            '📦 Product details auto-filled from database!');
      } else {
        _showInfoSnackbar(
            'ℹ️ No product found. Please fill details manually.');
      }
    } catch (e) {
      debugPrint('Auto-fill error: $e');
    } finally {
      setDialogState(() => _isFetching = false);
    }
  }

  // ─── Snackbars ─────────────────────────────────────────────────────────────
  void _showSuccessSnackbar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg)),
      ]),
      backgroundColor: Colors.green.shade600,
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void _showErrorSnackbar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.error_outline, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg)),
      ]),
      backgroundColor: Colors.red.shade600,
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 4),
    ));
  }

  void _showWarningSnackbar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.warning_amber, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg)),
      ]),
      backgroundColor: Colors.orange.shade700,
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void _showInfoSnackbar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.info_outline, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg)),
      ]),
      backgroundColor: Colors.blue.shade600,
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  // ─── Product Form Dialog ───────────────────────────────────────────────────
  void _showProductForm(
      {String? docId, Map<String, dynamic>? initialData}) {
    _editingDocId      = docId;
    _existingImagePath = initialData?['imageUrl'];
    _pickedImagePath   = null;

    _nameController.text        = initialData?['name'] ?? '';
    _barcodeController.text     = initialData?['barcode'] ?? '';
    _priceController.text       =
        (initialData?['price'] ?? 0.0).toString();
    _stockQtyController.text    =
        (initialData?['stockQty'] ?? 0).toString();
    _minStockController.text    =
        (initialData?['minStock'] ?? 10).toString();
    _descriptionController.text = initialData?['description'] ?? '';
    _promotionIdController.text = initialData?['promotionId'] ?? '';
    _categoryController.text    = initialData?['category'] ?? '';

    _expiryDateController.text = '';
    final expiryRaw = initialData?['expiryDate'];
    if (expiryRaw is String) {
      final dt = DateTime.tryParse(expiryRaw);
      if (dt != null) {
        _expiryDateController.text =
            DateFormat('yyyy-MM-dd').format(dt);
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final previewPath = _pickedImagePath ?? _existingImagePath;
          return AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: Text(
              docId == null ? 'Add New Product' : 'Edit Product',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: primaryColor),
            ),
            content: SizedBox(
              width: 550,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // ── Product Name ─────────────────────────────────────
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product Name *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.shopping_bag_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Barcode + Buttons ────────────────────────────────
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // USB scanner types here directly
                        TextField(
                          controller: _barcodeController,
                          enabled: !_isFetching,
                          decoration: InputDecoration(
                            labelText: 'Barcode',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.qr_code),
                            hintText:
                            'USB scanner or type manually',
                            suffixIcon: _isFetching
                                ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: primaryColor),
                              ),
                            )
                                : null,
                          ),
                          // USB scanner hits Enter after typing barcode
                          onSubmitted: (v) async {
                            if (v.trim().isNotEmpty) {
                              await _autoFillProductDetails(
                                  v.trim(), setDialogState);
                            }
                          },
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            // Camera button
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.camera_alt,
                                    size: 18),
                                label: const Text('Camera',
                                    style: TextStyle(fontSize: 13)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 13),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(10)),
                                ),
                                onPressed: _isFetching
                                    ? null
                                    : () => _scanWithCamera(
                                    setDialogState),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Gallery button
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.photo_library,
                                    size: 18),
                                label: const Text('Gallery',
                                    style: TextStyle(fontSize: 13)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: primaryColor,
                                  side: const BorderSide(
                                      color: primaryColor),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 13),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(10)),
                                ),
                                onPressed: _isFetching
                                    ? null
                                    : () => _pickBarcodeImage(
                                    setDialogState),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Manual entry button
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.keyboard,
                                    size: 18),
                                label: const Text('Manual',
                                    style: TextStyle(fontSize: 13)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor:
                                  Colors.grey.shade700,
                                  side: BorderSide(
                                      color: Colors.grey.shade400),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 13),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(10)),
                                ),
                                onPressed: _isFetching
                                    ? null
                                    : () => _showManualBarcodeEntry(
                                    setDialogState),
                              ),
                            ),
                          ],
                        ),

                        if (_isFetching) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: primaryColor),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Fetching product details...',
                                  style: TextStyle(
                                      color: Colors.blue.shade800,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 4),
                        Text(
                          '💡 USB barcode scanner: scan directly — barcode is typed automatically',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Price ────────────────────────────────────────────
                    TextField(
                      controller: _priceController,
                      keyboardType:
                      const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Price (Rs.) *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Stock Qty & Min Stock ────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _stockQtyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Stock Qty *',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.inventory),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _minStockController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Min Stock',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.warning_amber),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Category ─────────────────────────────────────────
                    DropdownButtonFormField<String>(
                      value: _categoryController.text.isEmpty
                          ? null
                          : _categoryController.text,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _categories
                          .skip(1)
                          .map((c) => DropdownMenuItem(
                          value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) _categoryController.text = v;
                        setDialogState(() {});
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── Description ──────────────────────────────────────
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.notes),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Expiry Date ──────────────────────────────────────
                    TextField(
                      controller: _expiryDateController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Expiry Date (optional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          _expiryDateController.text =
                              DateFormat('yyyy-MM-dd').format(picked);
                          setDialogState(() {});
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── Promotion ID ─────────────────────────────────────
                    TextField(
                      controller: _promotionIdController,
                      decoration: const InputDecoration(
                        labelText: 'Promotion ID (optional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.local_offer_outlined),
                      ),
                    ),

                    // ── Product Image ────────────────────────────────────
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Product Image',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87)),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: previewPath != null
                              ? primaryColor
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: previewPath != null
                          ? previewPath.startsWith('http')
                          ? Image.network(
                        previewPath,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                        const Center(
                            child: Icon(
                                Icons.broken_image,
                                size: 60,
                                color: Colors.grey)),
                      )
                          : Stack(children: [
                        ClipRRect(
                          borderRadius:
                          BorderRadius.circular(10),
                          child: Image.file(
                            File(previewPath),
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const Center(
                                child: Icon(
                                    Icons.broken_image,
                                    size: 60,
                                    color: Colors.grey)),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: GestureDetector(
                            onTap: () =>
                                _removeImage(setDialogState),
                            child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius:
                                  BorderRadius.circular(
                                      20)),
                              padding:
                              const EdgeInsets.all(4),
                              child: const Icon(Icons.close,
                                  color: Colors.white,
                                  size: 18),
                            ),
                          ),
                        ),
                      ])
                          : Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          Icon(
                              Icons
                                  .add_photo_alternate_outlined,
                              size: 52,
                              color: Colors.grey.shade400),
                          const SizedBox(height: 8),
                          Text('No image selected',
                              style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: Icon(
                          previewPath != null
                              ? Icons.change_circle_outlined
                              : Icons.image_search,
                          color: primaryColor,
                        ),
                        label: Text(
                          previewPath != null
                              ? 'Change Image'
                              : 'Choose Image from Gallery',
                          style:
                          const TextStyle(color: primaryColor),
                        ),
                        style: OutlinedButton.styleFrom(
                          side:
                          const BorderSide(color: primaryColor),
                          padding:
                          const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _pickImage(setDialogState),
                      ),
                    ),
                    if (previewPath != null &&
                        !previewPath.startsWith('http')) ...[
                      const SizedBox(height: 6),
                      Text(
                        previewPath
                            .split(Platform.pathSeparator)
                            .last,
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _clearForm();
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: _isFetching
                    ? null
                    : () => _saveProduct(setDialogState),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: _isFetching
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
                    : const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Clear Form ────────────────────────────────────────────────────────────
  void _clearForm() {
    _editingDocId = null;
    _nameController.clear();
    _barcodeController.clear();
    _priceController.clear();
    _stockQtyController.clear();
    _minStockController.clear();
    _descriptionController.clear();
    _expiryDateController.clear();
    _promotionIdController.clear();
    _categoryController.clear();
    _existingImagePath = null;
    _pickedImagePath   = null;
  }

  // ─── Save Product ──────────────────────────────────────────────────────────
  Future<void> _saveProduct(StateSetter setDialogState) async {
    final name        = _nameController.text.trim();
    final barcode     = _barcodeController.text.trim();
    final price       = double.tryParse(_priceController.text) ?? 0.0;
    final stockQty    = int.tryParse(_stockQtyController.text) ?? 0;
    final minStock    = int.tryParse(_minStockController.text) ?? 10;
    final description = _descriptionController.text.trim();
    final promotionId = _promotionIdController.text.trim();
    final category    = _categoryController.text.trim();
    final imagePath   = _pickedImagePath ?? _existingImagePath;

    String? expiryDateStr;
    if (_expiryDateController.text.isNotEmpty) {
      expiryDateStr = _expiryDateController.text.trim();
    }

    if (name.isEmpty || price <= 0 || stockQty < 0 || category.isEmpty) {
      _showErrorSnackbar(
          'Please fill required fields: Name, Price, Stock, Category');
      return;
    }
    if (barcode.isEmpty) {
      _showErrorSnackbar('Please scan or enter a barcode first');
      return;
    }

    final data = <String, dynamic>{
      'name':        name,
      'barcode':     barcode,
      'price':       price,
      'stockQty':    stockQty,
      'minStock':    minStock,
      'category':    category,
      'description': description,
      'promotionId': promotionId.isEmpty ? null : promotionId,
      'expiryDate':  expiryDateStr,
      'imageUrl':    imagePath,
      'updatedAt':   DateTime.now().toIso8601String(),
    };

    try {
      if (_editingDocId == null) {
        data['createdAt'] = DateTime.now().toIso8601String();
        await _firestore.collection('products').add(data);
        _showSuccessSnackbar('✅ Product added successfully');
      } else {
        await _firestore
            .collection('products')
            .document(_editingDocId!)
            .update(data);
        _showSuccessSnackbar('✅ Product updated successfully');
      }
      if (mounted) {
        Navigator.pop(context);
        _clearForm();
        await _fetchProducts();
      }
    } catch (e) {
      _showErrorSnackbar('Error saving: $e');
    }
  }

  // ─── Delete Product ────────────────────────────────────────────────────────
  Future<void> _deleteProduct(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Product'),
        content: const Text('Are you sure?'),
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
        await _firestore
            .collection('products')
            .document(docId)
            .delete();
        await _fetchProducts();
        _showSuccessSnackbar('✅ Product deleted');
      } catch (e) {
        _showErrorSnackbar('Error: $e');
      }
    }
  }

  // ─── Product Card ──────────────────────────────────────────────────────────
  Widget _buildProductCard(Map<String, dynamic> d, String docId) {
    final name      = d['name'] ?? 'Unnamed';
    final barcode   = d['barcode'] ?? 'No Barcode';
    final price     = (d['price'] as num?)?.toDouble() ?? 0.0;
    final stockQty  = (d['stockQty'] as num?)?.toInt() ?? 0;
    final minStock  = (d['minStock'] as num?)?.toInt() ?? 10;
    final category  = d['category'] ?? '—';
    final imagePath = d['imageUrl'] ?? '';

    int? daysLeft;
    final expiryRaw = d['expiryDate'];
    if (expiryRaw is String) {
      final dt = DateTime.tryParse(expiryRaw);
      if (dt != null) daysLeft = dt.difference(DateTime.now()).inDays;
    }

    String status     = 'In Stock';
    Color statusColor = Colors.green;
    if (stockQty <= 0) {
      status      = 'Out of Stock';
      statusColor = Colors.red;
    } else if (stockQty <= minStock) {
      status      = 'Low Stock';
      statusColor = Colors.orange;
    }

    Widget imageWidget;
    if (imagePath.isNotEmpty) {
      imageWidget = imagePath.startsWith('http')
          ? Image.network(imagePath,
          width: 70,
          height: 70,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholderIcon())
          : Image.file(File(imagePath),
          width: 70,
          height: 70,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholderIcon());
    } else {
      imageWidget = _placeholderIcon();
    }

    return Card(
      margin:
      const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 3,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
              SizedBox(width: 70, height: 70, child: imageWidget),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  Text('Barcode: $barcode',
                      style: const TextStyle(
                          fontSize: 13, color: Colors.grey)),
                  Text('$category • Rs. ${price.toStringAsFixed(0)}'),
                  Text('Stock: $stockQty units  •  $status',
                      style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600)),
                  if (daysLeft != null && daysLeft <= 30)
                    Text('Expires in $daysLeft days',
                        style: TextStyle(
                            color: daysLeft <= 7
                                ? Colors.red
                                : Colors.orange,
                            fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit,
                              color: Colors.blue, size: 20),
                          onPressed: () => _showProductForm(
                              docId: docId, initialData: d),
                          tooltip: 'Edit'),
                      IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red, size: 20),
                          onPressed: () => _deleteProduct(docId),
                          tooltip: 'Delete'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderIcon() => Container(
    width: 70,
    height: 70,
    color: Colors.grey.shade200,
    child: const Icon(Icons.image, size: 40, color: Colors.grey),
  );

  // ─── Main Build ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final search   = _searchController.text.trim().toLowerCase();
    final filtered = _products.where((d) {
      final name = (d['name'] ?? '').toLowerCase();
      final cat  = d['category'] ?? '';
      return name.contains(search) &&
          (_selectedCategory == 'All' || cat == _selectedCategory);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Manage Products',
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _fetchProducts,
              tooltip: 'Refresh'),
        ],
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
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 4),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add New Product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _showProductForm(),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (_, i) {
                final cat      = _categories[i];
                final selected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: primaryColor,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                        color: selected
                            ? Colors.white
                            : Colors.black87),
                    onSelected: (_) =>
                        setState(() => _selectedCategory = cat),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchProducts,
              child: filtered.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2,
                        size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No products found',
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey)),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final d = filtered[i];
                  return _buildProductCard(
                      d, d['id'] as String);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}