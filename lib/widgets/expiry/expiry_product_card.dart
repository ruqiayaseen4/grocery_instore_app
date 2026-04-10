// lib/widgets/expiry/expiry_product_card.dart

import 'package:flutter/material.dart';
import '../../models/expiry_product_model.dart';

class ExpiryProductCard extends StatelessWidget {
  final ExpiryProductModel product;
  const ExpiryProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Status dot
                Container(width: 10, height: 10,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                // Discount badge
                if (product.hasDiscount)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(product.discountLabel,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(product.category,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  'Expires: ${product.expiryDate.toLocal().toString().split(' ').first}',
                  style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                Text(
                  product.isExpired
                      ? 'Expired ${product.daysUntilExpiry.abs()} day(s) ago'
                      : product.isExpiringToday
                      ? 'Expires today!'
                      : 'In ${product.daysUntilExpiry} day(s)',
                  style: TextStyle(color: color, fontSize: 12),
                ),
              ],
            ),
            // Price row
            if (product.originalPrice > 0) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  if (product.hasDiscount) ...[
                    Text(
                      'PKR ${product.originalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'PKR ${product.discountedPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ] else
                    Text('PKR ${product.originalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 13)),
                ],
              ),
            ],
            // Auto-discount note
            if (product.autoDiscountNote.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(product.autoDiscountNote,
                    style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ],
            if (product.barcode != null) ...[
              const SizedBox(height: 4),
              Text('Barcode: ${product.barcode}',
                  style: const TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }

  Color _statusColor() {
    if (product.isExpired)       return Colors.red;
    if (product.isExpiringToday) return Colors.orange;
    if (product.daysUntilExpiry <= 3) return Colors.deepOrange;
    if (product.isThisWeek)      return Colors.amber.shade700;
    return Colors.green;
  }
}