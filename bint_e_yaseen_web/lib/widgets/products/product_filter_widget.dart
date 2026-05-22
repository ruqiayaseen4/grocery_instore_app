import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ProductFilterWidget extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const ProductFilterWidget({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          FilterChip(
            label: const Text('All'),
            selected: selectedCategory == 'All',
            onSelected: (_) => onCategorySelected('All'),
            backgroundColor: Colors.white.withOpacity(0.1),
            selectedColor: AppColors.accent,
          ),
          const SizedBox(width: 8),
          // You can dynamically add more chips from CategoryViewModel later
        ],
      ),
    );
  }
}