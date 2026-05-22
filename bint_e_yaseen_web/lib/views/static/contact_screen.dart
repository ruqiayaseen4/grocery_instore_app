import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Us'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Get in Touch',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            const Text(
              'We are here to help you 24/7',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 32),

            ListTile(
              leading: const Icon(Icons.phone, color: AppColors.accent, size: 28),
              title: const Text('Call Us', style: TextStyle(color: Colors.white)),
              subtitle: const Text('+92 300 1234567', style: TextStyle(color: Colors.white70)),
            ),
            ListTile(
              leading: const Icon(Icons.email, color: AppColors.accent, size: 28),
              title: const Text('Email Us', style: TextStyle(color: Colors.white)),
              subtitle: const Text('support@bint-e-yaseen.com', style: TextStyle(color: Colors.white70)),
            ),
            ListTile(
              leading: const Icon(Icons.location_on, color: AppColors.accent, size: 28),
              title: const Text('Visit Us', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Rawalpindi, Pakistan', style: TextStyle(color: Colors.white70)),
            ),

            const SizedBox(height: 40),
            const Text(
              'Business Hours',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            const SizedBox(height: 12),
            const Text(
              'Monday - Sunday\n10:00 AM - 10:00 PM',
              style: TextStyle(color: Colors.white70, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}