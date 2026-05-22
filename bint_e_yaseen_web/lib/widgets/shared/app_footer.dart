import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  void _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _launchEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,  // ← ADD THIS LINE
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D0B1E), AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          top: BorderSide(color: Color(0xFF6C3FC5), width: 1),
        ),
      ),
      child: Column(
        children: [
          // ── Main Footer Content ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 600;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _brandSection(context)),
                      const SizedBox(width: 24),
                      Expanded(child: _quickLinksSection(context)),
                      const SizedBox(width: 24),
                      Expanded(child: _contactSection()),
                      const SizedBox(width: 24),
                      Expanded(child: _socialSection()),
                    ],
                  );
                } else {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _brandSection(context),
                      const SizedBox(height: 28),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _quickLinksSection(context)),
                          const SizedBox(width: 16),
                          Expanded(child: _contactSection()),
                        ],
                      ),
                      const SizedBox(height: 28),
                      _socialSection(),
                    ],
                  );
                }
              },
            ),
          ),

          // ── Divider ──────────────────────────────────────────────────
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.accent.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // ── Bottom Bar ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '© 2026 Bint-e-Yaseen Grocery Store. All rights reserved.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Brand Section ────────────────────────────────────────────────────
  Widget _brandSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text(
                  'BY',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Bint-e-Yaseen',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Fresh essentials delivered to your doorstep.',
          style: TextStyle(
            color: Colors.white.withOpacity(0.55),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ── Quick Links Section ──────────────────────────────────────────────
  Widget _quickLinksSection(BuildContext context) {
    final links = [
      {'label': 'Home', 'route': '/home'},
      {'label': 'Products', 'route': '/products'},
      {'label': 'My Account', 'route': '/profile'},
      {'label': 'Cart', 'route': '/cart'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerHeading('Quick Links'),
        const SizedBox(height: 12),
        ...links.map((link) => _linkButton(
          label: link['label']!,
          onTap: () => Navigator.pushNamed(context, link['route']!),
        )),
      ],
    );
  }

  // ── Contact Section ──────────────────────────────────────────────────
  Widget _contactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerHeading('Contact Us'),
        const SizedBox(height: 12),
        _contactRow(
          icon: Icons.phone_outlined,
          label: '+92 340 5511950',
          onTap: () => _launchPhone('+923001234567'),
        ),
        const SizedBox(height: 10),
        _contactRow(
          icon: Icons.email_outlined,
          label: 'binteyaseen837@gmail.com',
          onTap: () => _launchEmail('binteyaseen837@gmail.com'),
        ),
        const SizedBox(height: 10),
        _contactRow(
          icon: Icons.location_on_outlined,
          label: 'Islamabad, Pakistan',
          onTap: () => _launchUrl(
              'https://maps.google.com/?q=Karachi,Pakistan'),
        ),
      ],
    );
  }

  // ── Social Section ───────────────────────────────────────────────────
  Widget _socialSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerHeading('Follow Us'),
        const SizedBox(height: 12),
        Row(
          children: [
            _socialButton(
              icon: Icons.facebook_rounded,
              onTap: () => _launchUrl('https://facebook.com'),
            ),
            const SizedBox(width: 10),
            _socialButton(
              customIcon: _twitterXIcon(),
              onTap: () => _launchUrl('https://x.com'),
            ),
            const SizedBox(width: 10),
            _socialButton(
              icon: Icons.camera_alt_outlined,
              onTap: () => _launchUrl('https://instagram.com'),
            ),
          ],
        ),
      ],
    );
  }

  // ── Helper Widgets ───────────────────────────────────────────────────
  Widget _footerHeading(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _linkButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _contactRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent, size: 16),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _socialButton({
    IconData? icon,
    Widget? customIcon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.3),
          ),
        ),
        child: Center(
          child: customIcon ??
              Icon(icon, color: Colors.white.withOpacity(0.8), size: 18),
        ),
      ),
    );
  }

  Widget _twitterXIcon() {
    return Text(
      'X',
      style: TextStyle(
        color: Colors.white.withOpacity(0.8),
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}