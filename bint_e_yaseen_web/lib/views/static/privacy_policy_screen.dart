import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Privacy Policy',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 20),
            Text(
              'Last updated: April 09, 2026\n\n'
                  'Bint-e-Yaseen Grocery respects your privacy and is committed to protecting your personal data.\n\n'
                  '1. Information We Collect\n'
                  'We collect your name, email, phone number, delivery address, and order history to provide better service.\n\n'
                  '2. How We Use Your Information\n'
                  '• To process your orders\n'
                  '• To send order updates\n'
                  '• To improve our services\n\n'
                  '3. Data Sharing\n'
                  'We do not sell your personal data to third parties.\n\n'
                  '4. Your Rights\n'
                  'You have the right to access, update, or delete your personal information at any time.\n\n'
                  'For any questions, please contact us at support@bint-e-yaseen.com',
              style: TextStyle(color: Colors.white70, height: 1.8, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}