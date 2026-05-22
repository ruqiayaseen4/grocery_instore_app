import 'package:flutter/material.dart';
import '../../models/cart_model.dart';
import '../../core/constants/app_colors.dart';

class CartItemWidget extends StatelessWidget {
  final CartItem cartItem;

  const CartItemWidget({super.key, required this.cartItem});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withOpacity(0.08),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.image, color: Colors.white54),
        ),
        title: Text(cartItem.name, style: const TextStyle(color: Colors.white)),
        subtitle: Text('Rs. ${cartItem.price} × ${cartItem.quantity}', style: TextStyle(color: Colors.white70)),
        trailing: Text(
          'Rs. ${(cartItem.price * cartItem.quantity).toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
        ),
      ),
    );
  }
}