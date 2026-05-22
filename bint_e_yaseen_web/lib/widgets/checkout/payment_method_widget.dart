import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PaymentMethodWidget extends StatelessWidget {
  final String selectedMethod;
  final ValueChanged<String?> onChanged;

  const PaymentMethodWidget({
    super.key,
    required this.selectedMethod,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RadioListTile<String>(
          value: 'cash',
          groupValue: selectedMethod,
          onChanged: onChanged,
          title: const Text('Cash on Delivery', style: TextStyle(color: Colors.white)),
          activeColor: AppColors.accent,
        ),
        RadioListTile<String>(
          value: 'card',
          groupValue: selectedMethod,
          onChanged: onChanged,
          title: const Text('Credit / Debit Card', style: TextStyle(color: Colors.white)),
          activeColor: AppColors.accent,
        ),
        RadioListTile<String>(
          value: 'mobile',
          groupValue: selectedMethod,
          onChanged: onChanged,
          title: const Text('EasyPaisa / JazzCash', style: TextStyle(color: Colors.white)),
          activeColor: AppColors.accent,
        ),
      ],
    );
  }
}