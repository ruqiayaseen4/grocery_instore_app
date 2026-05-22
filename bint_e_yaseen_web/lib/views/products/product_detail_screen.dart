import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/product_viewmodel.dart';
import '../../models/product_model.dart';
import '../../core/constants/app_colors.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final productVM = Provider.of<ProductViewModel>(context);
    final product = productVM.products.firstWhere((p) => p.id == productId, orElse: () => ProductModel(id: '', name: '', price: 0, stockQty: 0));

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.grey[300],
              child: product.imageUrl != null
                  ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                  : const Icon(Icons.image_not_supported, size: 100),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Rs. ${product.price}', style: const TextStyle(fontSize: 22, color: AppColors.accent, fontWeight: FontWeight.w700)),

                  const SizedBox(height: 16),
                  Text('Stock: ${product.stockQty}', style: TextStyle(color: product.stockQty > 0 ? AppColors.success : AppColors.error)),

                  const SizedBox(height: 24),
                  const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  Text(product.description ?? 'No description available', style: const TextStyle(fontSize: 16)),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: product.stockQty > 0 ? () {} : null, // Add to cart logic later
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      child: const Text('Add to Cart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}