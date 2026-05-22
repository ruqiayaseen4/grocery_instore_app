import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback? onShopNow;
  final VoidCallback? onViewDeals;

  const HeroSection({super.key, this.onShopNow, this.onViewDeals});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Container(
      width: double.infinity,
      height: isMobile ? 320 : 380,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.backgroundStart, AppColors.primaryDark],
        ),
      ),
      child: Row(
        children: [
          // ── Left Side: Text + Buttons ──────────────────────────────
          Expanded(
            flex: 5,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 48,
                vertical: 24,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Fresh Essentials\nDelivered to Your\nDoorstep',
                    style: TextStyle(
                      fontSize: isMobile ? 20 : 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Shop smart with exclusive deals on near-expiry\nproducts and enjoy quality groceries at\nunbeatable prices.',
                    style: TextStyle(
                      fontSize: isMobile ? 11 : 14,
                      color: Colors.white60,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // ── Buttons ──────────────────────────────────────
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      // Shop Now button
                      ElevatedButton.icon(
                        onPressed: onShopNow ?? () {}, // ← uses callback
                        icon: const Icon(Icons.arrow_forward,
                            size: 16, color: Colors.white),
                        label: const Text(
                          'Shop Now',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      // View Deals button
                      OutlinedButton(
                        onPressed: onViewDeals ?? () {}, // ← uses callback
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white54),
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'View Deals',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Right Side: Grocery Image ──────────────────────────────
          if (!isMobile)
            Expanded(
              flex: 4,
              child: ClipRRect(
                child: Image.asset(
                  'assets/images/splash_background.jpg',
                  fit: BoxFit.cover,
                  height: double.infinity,
                ),
              ),
            ),
        ],
      ),
    );
  }
}