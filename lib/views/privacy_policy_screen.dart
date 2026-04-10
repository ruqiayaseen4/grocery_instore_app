import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: const Color(0xFF4A2C5E),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(width * 0.06),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Last updated: February 6, 2026',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                '1. Introduction',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A2C5E)),
              ),
              SizedBox(height: width * 0.02),
              const Text(
                'Bint e Yaseen Grocery Store ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our Services, including our website, mobile app, and in-store systems.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                '2. Information We Collect',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A2C5E)),
              ),
              SizedBox(height: width * 0.02),
              const Text(
                '2.1 Personal Information: When you register an account, place an order, or contact support, we may collect your name, email address, phone number, shipping/billing address, and payment information.\n\n2.2 Usage Data: We collect information about your interactions with our Services, such as IP address, device type, browser information, pages visited, and time spent.\n\n2.3 Location Data: With your permission, we may collect location data for features like store locator or delivery tracking.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                '3. How We Use Your Information',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A2C5E)),
              ),
              SizedBox(height: width * 0.02),
              const Text(
                'We use your information to provide and improve our Services, process orders, communicate with you, prevent fraud, and comply with legal obligations. We may also use it for marketing purposes with your consent.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                '4. Data Sharing and Security',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A2C5E)),
              ),
              SizedBox(height: width * 0.02),
              const Text(
                '4.1 Sharing: We may share your information with service providers (e.g., payment processors, delivery partners), or in case of legal requirements.\n\n4.2 Security: We use reasonable measures to protect your data, but no system is 100% secure.\n\n4.3 Your Rights: You can access, update, or delete your data by contacting us. For EU users, GDPR rights apply.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.08),

              // Add more sections as needed
            ],
          ),
        ),
      ),
    );
  }
}