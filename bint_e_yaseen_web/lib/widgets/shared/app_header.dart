import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';

/// Drop-in replacement for the inline AppBar.
/// Usage in any screen:
///   appBar: const AppHeader(),
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController? searchController;
  final String searchQuery;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSearchClear;

  const AppHeader({
    super.key,
    this.searchController,
    this.searchQuery = '',
    this.onSearchChanged,
    this.onSearchClear,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    final cartVM = Provider.of<CartViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context);
    final isGuest = authVM.currentUser == null;

    return PreferredSize(
      preferredSize: preferredSize,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.backgroundStart, AppColors.primaryDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // ── Brand ──────────────────────────────────────────────────
                GestureDetector(
                  onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (r) => false),
                  child: Row(
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/logo1.png',
                          width: 42,
                          height: 42,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 42,
                            height: 42,
                            color: AppColors.primary,
                            child:
                            const Icon(Icons.store, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Bint-e-Yaseen',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // ── Search Bar ─────────────────────────────────────────────
                if (searchController != null)
                  Expanded(
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.5)),
                      ),
                      child: TextField(
                        controller: searchController,
                        style: const TextStyle(color: Colors.white),
                        onChanged: onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Search for products...',
                          hintStyle: const TextStyle(
                              color: Colors.white54, fontSize: 14),
                          prefixIcon: const Icon(Icons.search,
                              color: Colors.white54, size: 20),
                          suffixIcon: (searchQuery.isNotEmpty)
                              ? IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.white54, size: 18),
                            onPressed: onSearchClear,
                          )
                              : null,
                          border: InputBorder.none,
                          contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),

                const SizedBox(width: 8),

                // ── Profile / Sign In button ───────────────────────────────
                if (isGuest)
                // Guest: show a compact "Sign In" text button
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/sign-in'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      backgroundColor: AppColors.primary.withOpacity(0.25),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    icon: const Icon(Icons.person_outline,
                        color: Colors.white, size: 18),
                    label: const Text(
                      'Sign In',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  )
                else
                // Logged in: show profile icon with user's initial
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/profile'),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withOpacity(0.4),
                        border: Border.all(
                            color: AppColors.accent.withOpacity(0.6),
                            width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          // Show first letter of user's name
                          (authVM.currentUser?.name.isNotEmpty == true)
                              ? authVM.currentUser!.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(width: 4),

                // ── Cart with badge ────────────────────────────────────────
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined,
                          color: Colors.white),
                      onPressed: () {
                        if (isGuest) {
                          // Guest taps cart → go to sign-in, redirect to cart after
                          Navigator.pushNamed(
                            context,
                            '/sign-in',
                            arguments: '/cart',
                          );
                        } else {
                          Navigator.pushNamed(context, '/cart');
                        }
                      },
                    ),
                    if (cartVM.itemCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${cartVM.itemCount}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}