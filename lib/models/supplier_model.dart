// supplier_model.dart
// No json_annotation needed — manual fromJson/toJson
// so you do NOT need to run build_runner again.

class SupplierModel {
  final String id;
  final String name;           // "supplierName" in Firestore
  final String contactPerson;
  final String phone;          // stored as "+92XXXXXXXXXX"
  final String email;
  final String address;
  final String? notes;
  final String status;         // "active" | "pending"
  final List<String> productIds;
  final DateTime? lastOrderDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  SupplierModel({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.phone,
    required this.email,
    required this.address,
    this.notes,
    this.status = 'pending',
    this.productIds = const [],
    this.lastOrderDate,
    required this.createdAt,
    required this.updatedAt,
  });

  // ── fromJson ────────────────────────────────────────────────────────────────
  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    // Support both old screen format and new model format
    final contactInfo = json['contactInfo'] as Map<String, dynamic>?;

    return SupplierModel(
      id: json['id'] as String? ?? '',
      name: (json['supplierName'] ?? json['name'] ?? '') as String,
      contactPerson:
      (json['contactPerson'] ?? '') as String,
      phone: contactInfo != null
          ? (contactInfo['phone'] ?? '') as String
          : (json['phone'] ?? '') as String,
      email: contactInfo != null
          ? (contactInfo['email'] ?? '') as String
          : (json['email'] ?? '') as String,
      address: (json['address'] ?? '') as String,
      notes: json['notes'] as String?,
      status: (json['status'] ?? 'pending') as String,
      productIds: List<String>.from(json['productIds'] ?? []),
      lastOrderDate: _parseDate(json['lastOrderDate']),
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(json['updatedAt']) ?? DateTime.now(),
    );
  }

  // ── toJson ──────────────────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'supplierName': name,
    'contactPerson': contactPerson,
    'contactInfo': {
      'phone': phone,
      'email': email,
    },
    'address': address,
    if (notes != null) 'notes': notes,
    'status': status,
    'productIds': productIds,
    'lastOrderDate': lastOrderDate?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  // ── copyWith ────────────────────────────────────────────────────────────────
  SupplierModel copyWith({
    String? id,
    String? name,
    String? contactPerson,
    String? phone,
    String? email,
    String? address,
    String? notes,
    String? status,
    List<String>? productIds,
    DateTime? lastOrderDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SupplierModel(
      id: id ?? this.id,
      name: name ?? this.name,
      contactPerson: contactPerson ?? this.contactPerson,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      productIds: productIds ?? this.productIds,
      lastOrderDate: lastOrderDate ?? this.lastOrderDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ── helper ──────────────────────────────────────────────────────────────────
  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return DateTime.tryParse(raw);
    if (raw is Map && raw.containsKey('seconds')) {
      return DateTime.fromMillisecondsSinceEpoch(
          (raw['seconds'] as int) * 1000);
    }
    return null;
  }
}

// ── Purchase Order Model ─────────────────────────────────────────────────────

class PurchaseOrderModel {
  final String id;
  final String supplierId;
  final String supplierName;
  final List<PurchaseOrderItem> items;
  final double totalAmount;
  final String status; // 'pending' | 'approved' | 'received' | 'cancelled'
  final DateTime orderDate;
  final DateTime? expectedDelivery;
  final DateTime? receivedDate;
  final String createdBy;
  final String? notes;

  PurchaseOrderModel({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.items,
    required this.totalAmount,
    this.status = 'pending',
    required this.orderDate,
    this.expectedDelivery,
    this.receivedDate,
    required this.createdBy,
    this.notes,
  });

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderModel(
      id: json['id'] as String? ?? '',
      supplierId: json['supplierId'] as String? ?? '',
      supplierName: json['supplierName'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) =>
          PurchaseOrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'pending',
      orderDate: SupplierModel._parseDate(json['orderDate']) ?? DateTime.now(),
      expectedDelivery: SupplierModel._parseDate(json['expectedDelivery']),
      receivedDate: SupplierModel._parseDate(json['receivedDate']),
      createdBy: json['createdBy'] as String? ?? '',
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'supplierId': supplierId,
    'supplierName': supplierName,
    'items': items.map((e) => e.toJson()).toList(),
    'totalAmount': totalAmount,
    'status': status,
    'orderDate': orderDate.toIso8601String(),
    'expectedDelivery': expectedDelivery?.toIso8601String(),
    'receivedDate': receivedDate?.toIso8601String(),
    'createdBy': createdBy,
    if (notes != null) 'notes': notes,
  };

  PurchaseOrderModel copyWith({String? status, DateTime? receivedDate}) {
    return PurchaseOrderModel(
      id: id,
      supplierId: supplierId,
      supplierName: supplierName,
      items: items,
      totalAmount: totalAmount,
      status: status ?? this.status,
      orderDate: orderDate,
      expectedDelivery: expectedDelivery,
      receivedDate: receivedDate ?? this.receivedDate,
      createdBy: createdBy,
      notes: notes,
    );
  }
}

class PurchaseOrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitCost;

  PurchaseOrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitCost,
  });

  double get totalCost => quantity * unitCost;

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderItem(
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitCost: (json['unitCost'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'unitCost': unitCost,
    'totalCost': totalCost,
  };
}