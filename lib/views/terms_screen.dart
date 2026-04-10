import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
                'Welcome to Bint e Yaseen Grocery Store ("we", "our", or "us"). These Terms of Service ("Terms") govern your access to and use of our grocery store management system, including our website, mobile applications, and in-store point-of-sale systems (collectively, the "Services"). By accessing or using our Services, you agree to be bound by these Terms.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                '2. Account Registration',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A2C5E)),
              ),
              SizedBox(height: width * 0.02),
              const Text(
                '2.1 Eligibility: You must be at least 18 years old to create an account and use our Services. By creating an account, you represent and warrant that you meet this age requirement.\n\n2.2 Account Security: You are responsible for maintaining the confidentiality of your account credentials and for all activities that occur under your account. You must notify us immediately of any unauthorized access or security breach.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                '3. User Roles and Access Levels',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A2C5E)),
              ),
              SizedBox(height: width * 0.02),
              const Text(
                '3.1 Administrator Accounts: Admin users have full access to all features including inventory management, employee management, and system settings. Admins are responsible for managing user permissions appropriately.\n\n3.2 Staff Accounts: Staff members have limited access based on their role and are authorized to operate POS systems, process orders, and manage inventory within their assigned permissions.\n\n3.3 Customer Accounts: Customers can browse products, place online orders, track deliveries, and manage their personal information and order history.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                '4. Orders and Payments',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A2C5E)),
              ),
              SizedBox(height: width * 0.02),
              const Text(
                '4.1 Order Placement: All orders are subject to acceptance and availability. We reserve the right to refuse or cancel any order for any reason, including product availability, errors in pricing, or suspected fraudulent activity.\n\n4.2 Pricing: Prices are subject to change without notice. We strive to ensure all pricing information is accurate, but errors may occur. If an error is discovered, we will notify you and give you the option to continue with the order at the correct price or cancel.\n\n4.3 Payment: Payment must be made in full at the time of purchase using accepted payment methods. For online orders, we use secure payment gateways.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: width * 0.08),

              // Add more sections if needed from the screenshot or your requirements
            ],
          ),
        ),
      ),
    );
  }
}