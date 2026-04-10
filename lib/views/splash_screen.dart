import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/splash_viewmodel.dart';
import '../../views/auth/sign_in_screen.dart';
import '../../views/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isLoading = false;

  Future<void> _onGetStarted() async {
    setState(() => _isLoading = true);
    final vm = Provider.of<SplashViewModel>(context, listen: false);
    try {
      final isLoggedIn = await vm.checkAuthState();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
          isLoggedIn ? const DashboardScreen() : const SignInScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background ─────────────────────────────────────────
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash_background.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // ── Purple gradient overlay ─────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xEE1a0530),
                    Color(0x771a0530),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),

          // ── Content — scrollable to prevent overflow ────────────
          Positioned.fill(
            child: SingleChildScrollView(         // ✅ prevents overflow
              physics: const NeverScrollableScrollPhysics(), // no visible scroll
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: screenHeight,        // fills full screen height
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    // ✅ Centers block vertically — tweak 0.18 if needed
                    top: screenHeight * 0.18,
                    left: 48,
                    right: 48,
                    bottom: 32,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,  // ✅ shrink-wraps content
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Welcome to pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 1.5),
                        ),
                        child: const Text(
                          'Welcome to',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Brand name
                      const Text(
                        'Bint-e-Yaseen',
                        style: TextStyle(
                          fontSize: 52,          // ✅ slightly smaller to save space
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFFF5C033),
                          height: 1.05,
                          shadows: [
                            Shadow(
                              color: Color(0x99F5C033),
                              blurRadius: 24,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),

                      // GROCERY STORE
                      const Text(
                        'GROCERY STORE',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 6,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Tagline
                      const Text(
                        'Manage your store smarter, faster & more efficiently.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 24),   // ✅ reduced from 30

                      // ── Feature rows ──────────────────────────────
                      _FeatureRow(
                        icon: Icons.point_of_sale_rounded,
                        iconBgColor: const Color(0xFF2D4A6E),
                        iconColor: const Color(0xFF7ECBF7),
                        title: 'Smart-POS',
                        subtitle: 'Instant billing & receipt management',
                      ),
                      const SizedBox(height: 14),   // ✅ reduced from 16
                      _FeatureRow(
                        icon: Icons.inventory_2_rounded,
                        iconBgColor: const Color(0xFF3D3A1E),
                        iconColor: const Color(0xFFF5C842),
                        title: 'Inventory',
                        subtitle: 'Real-time item & stock tracking',
                      ),
                      const SizedBox(height: 14),
                      _FeatureRow(
                        icon: Icons.bar_chart_rounded,
                        iconBgColor: const Color(0xFF1E3D2A),
                        iconColor: const Color(0xFF50C878),
                        title: 'Reports',
                        subtitle: 'Complete insights & analytics',
                      ),

                      const SizedBox(height: 36),   // ✅ reduced from 44

                      // ── Get Started button ───────────────────────
                      Center(
                        child: SizedBox(
                          width: 240,
                          height: 54,              // ✅ reduced from 56
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _onGetStarted,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF1a0530),
                              disabledBackgroundColor:
                              Colors.white.withOpacity(0.8),
                              shape: const StadiumBorder(),
                              elevation: 10,
                              shadowColor: Colors.black54,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Color(0xFF1a0530),
                              ),
                            )
                                : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Get Started',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: Color(0xFF1a0530),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 24,
                                  color: Color(0xFF1a0530),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Feature row ───────────────────────────────────────────────────────────────
class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _FeatureRow({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF5C033),
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white60,
              ),
            ),
          ],
        ),
      ],
    );
  }
}