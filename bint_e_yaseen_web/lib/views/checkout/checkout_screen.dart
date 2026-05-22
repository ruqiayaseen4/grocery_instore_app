import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/checkout_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../models/order_model.dart';
import '../../widgets/shared/app_header.dart';
import '../../widgets/shared/app_footer.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();
  final _pointsController = TextEditingController();

  String _selectedPaymentMethod = 'cash';
  String _selectedDeliverySlot = 'morning';
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isPlacingOrder = true);

    final cartVM = Provider.of<CartViewModel>(context, listen: false);
    final checkoutVM = Provider.of<CheckoutViewModel>(context, listen: false);
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final currentUser = authVM.currentUser;

    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      cashierId: currentUser?.uid ?? '',
      customerId: currentUser?.uid,
      items: (cartVM.cart?.items ?? [])
          .map((item) => OrderItem(
        productId: item.productId,
        name: item.name,
        price: item.price,
        quantity: item.quantity,
      ))
          .toList(),
      subtotal: cartVM.cart?.subtotal ?? 0,
      total: cartVM.cart?.total ?? 0,
      paymentMethod: _selectedPaymentMethod,
      orderDate: DateTime.now(),
      status: 'pending',
    );

    final orderId = await checkoutVM.placeOrder(order);

    if (mounted) {
      setState(() => _isPlacingOrder = false);

      if (orderId != null) {
        await cartVM.clearCart();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Order placed! ID: ${orderId.substring(0, orderId.length > 8 ? 8 : orderId.length)}'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pushReplacementNamed(context, '/order-tracking',
            arguments: orderId);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to place order. Please try again.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartVM = Provider.of<CartViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context);
    final isMobile = ResponsiveHelper.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,
      appBar: const AppHeader(),

      // KEY FIX:
      // Poora page ek single CustomScrollView hai.
      // Footer content ke BAAD aata hai — scroll karo toh milega,
      // lekin content clip nahi hoti aur footer beech mein nahi aata.
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Title
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: const Text(
                    'Checkout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Main content
                isMobile
                    ? _buildMobileLayout(cartVM, authVM)
                    : _buildDesktopLayout(cartVM, authVM),

                // Footer — content ke bilkul baad, scroll ke saath aata hai
                // full width, natural position at end of page
                const AppFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // DESKTOP: Left = form | Right = order summary — side by side
  Widget _buildDesktopLayout(CartViewModel cartVM, AuthViewModel authVM) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LEFT: form
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 12, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDeliveryForm(),
                    const SizedBox(height: 24),
                    _buildPaymentSection(),
                    const SizedBox(height: 24),
                    _buildDeliverySchedule(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),

          // RIGHT: order summary
          SizedBox(
            width: 380,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 24, 40),
              child: _buildOrderSummary(cartVM),
            ),
          ),
        ],
      ),
    );
  }

  // MOBILE: stacked
  Widget _buildMobileLayout(CartViewModel cartVM, AuthViewModel authVM) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(cartVM),
            const SizedBox(height: 20),
            _buildDeliveryForm(),
            const SizedBox(height: 20),
            _buildPaymentSection(),
            const SizedBox(height: 20),
            _buildDeliverySchedule(),
            const SizedBox(height: 20),
            _buildPlaceOrderButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryForm() {
    return _sectionCard(
      title: 'Delivery Information',
      icon: Icons.local_shipping_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _darkField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  validator: (v) =>
                  v!.isEmpty ? 'Please enter your name' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _darkField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                  v!.isEmpty ? 'Please enter your phone' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _darkField(
            controller: _emailController,
            label: 'Email (optional)',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          _darkField(
            controller: _addressController,
            label: 'Delivery Address',
            icon: Icons.location_on_outlined,
            maxLines: 3,
            validator: (v) =>
            v!.isEmpty ? 'Please enter your address' : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _darkField(
                  controller: _cityController,
                  label: 'City',
                  icon: Icons.location_city_outlined,
                  validator: (v) =>
                  v!.isEmpty ? 'Please enter city' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _darkField(
                  controller: _postalController,
                  label: 'Postal Code (optional)',
                  icon: Icons.markunread_mailbox_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection() {
    final methods = <Map<String, Object>>[
      {
        'value': 'cash',
        'label': 'Cash on Delivery',
        'sub': 'Pay when you receive',
        'icon': Icons.payments_outlined,
      },
      {
        'value': 'card',
        'label': 'Credit / Debit Card',
        'sub': 'Pay securely online',
        'icon': Icons.credit_card_outlined,
      },
      {
        'value': 'wallet',
        'label': 'Mobile Wallet',
        'sub': 'EasyPaisa / JazzCash',
        'icon': Icons.phone_android_outlined,
      },
    ];

    return _sectionCard(
      title: 'Payment Method',
      icon: Icons.payment_outlined,
      child: Column(
        children: methods.map((m) {
          final isSelected = _selectedPaymentMethod == m['value'];
          return GestureDetector(
            onTap: () =>
                setState(() => _selectedPaymentMethod = m['value'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.25)
                    : Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accent
                      : Colors.white.withOpacity(0.1),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(m['icon'] as IconData,
                      color: isSelected ? AppColors.accent : Colors.white54,
                      size: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m['label'] as String,
                            style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white70,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                        Text(m['sub'] as String,
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ),
                  Radio<String>(
                    value: m['value'] as String,
                    groupValue: _selectedPaymentMethod,
                    onChanged: (v) =>
                        setState(() => _selectedPaymentMethod = v!),
                    activeColor: AppColors.accent,
                    fillColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                          ? AppColors.accent
                          : Colors.white38,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDeliverySchedule() {
    final slots = <Map<String, String>>[
      {'value': 'morning', 'label': 'Morning', 'sub': '9 AM - 12 PM'},
      {'value': 'afternoon', 'label': 'Afternoon', 'sub': '12 PM - 5 PM'},
      {'value': 'evening', 'label': 'Evening', 'sub': '5 PM - 9 PM'},
    ];

    return _sectionCard(
      title: 'Delivery Schedule',
      icon: Icons.schedule_outlined,
      child: Row(
        children: slots.map((slot) {
          final isSelected = _selectedDeliverySlot == slot['value'];
          return Expanded(
            child: GestureDetector(
              onTap: () =>
                  setState(() => _selectedDeliverySlot = slot['value']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(
                    right: slot['value'] != 'evening' ? 10 : 0),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.25)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.accent
                        : Colors.white.withOpacity(0.1),
                  ),
                ),
                child: Column(
                  children: [
                    Text(slot['label']!,
                        style: TextStyle(
                            color: isSelected
                                ? AppColors.accent
                                : Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(slot['sub']!,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderSummary(CartViewModel cartVM) {
    final items = cartVM.cart?.items ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.imageUrl != null &&
                      item.imageUrl!.startsWith('http')
                      ? Image.network(item.imageUrl!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _miniImgPlaceholder())
                      : _miniImgPlaceholder(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      Text('Qty: ${item.quantity}',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
                Text(
                  'Rs. ${(item.price * item.quantity).toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          )),

          const Divider(color: Colors.white12, height: 24),

          _summaryRow('Subtotal',
              'Rs. ${(cartVM.cart?.subtotal ?? 0).toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          _summaryRow('Delivery Fee', 'Free',
              valueColor: Colors.greenAccent),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Loyalty Points',
                  style: TextStyle(color: Colors.white60, fontSize: 14)),
              Text('250 available',
                  style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: TextField(
              controller: _pointsController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Enter points to redeem',
                hintStyle: TextStyle(color: Colors.white30, fontSize: 13),
                border: InputBorder.none,
                contentPadding:
                EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),

          const Divider(color: Colors.white12, height: 24),

          _summaryRow(
            'Total',
            'Rs. ${(cartVM.cart?.total ?? 0).toStringAsFixed(0)}',
            isBold: true,
            valueColor: AppColors.accent,
          ),

          const SizedBox(height: 20),
          _buildPlaceOrderButton(),
        ],
      ),
    );
  }

  Widget _buildPlaceOrderButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isPlacingOrder ? null : _placeOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: _isPlacingOrder
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
              color: Colors.white, strokeWidth: 2.5),
        )
            : const Text(
          'Place Order',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.accent, size: 20),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _darkField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isBold ? Colors.white : Colors.white60,
                fontSize: isBold ? 16 : 14,
                fontWeight:
                isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: valueColor ??
                    (isBold ? Colors.white : Colors.white70),
                fontSize: isBold ? 20 : 14,
                fontWeight:
                isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _miniImgPlaceholder() {
    return Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.image_outlined,
            color: Colors.white30, size: 22));
  }
}