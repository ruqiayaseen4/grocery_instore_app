import 'package:flutter/material.dart';
import '../../widgets/common/custom_textfield.dart';

class AddressFormWidget extends StatelessWidget {
  final TextEditingController controller;

  const AddressFormWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: 'Full Delivery Address',
      icon: Icons.location_on_outlined,
      validator: (value) => value == null || value.isEmpty ? 'Address is required' : null,
    );
  }
}