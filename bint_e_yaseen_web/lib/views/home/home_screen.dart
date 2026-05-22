import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/home/hero_section.dart';
import '../../widgets/home/featured_product_card.dart';
import '../../widgets/shared/app_header.dart';
import '../../widgets/shared/app_footer.dart';
import '../../widgets/home/smart_expiry_deals_section.dart';
import '../products/product_listing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;
  String? _selectedCategoryName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeViewModel>(context, listen: false).loadHomeData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategoryTap(String categoryId, String categoryName) {
    setState(() {
      if (_selectedCategoryId == categoryId) {
        _selectedCategoryId = null;
        _selectedCategoryName = null;
      } else {
        _selectedCategoryId = categoryId;
        _selectedCategoryName = categoryName;
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }

  // ── Navigate to Product Listing ──────────────────────────────────────
  void _goToProductListing() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductListingScreen(),
      ),
    );
  }

  bool _isValidNetworkUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('http://') || url.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final homeVM = Provider.of<HomeViewModel>(context);
    final cartVM = Provider.of<CartViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context);

    final categories = homeVM.categories;
    final featuredProducts = homeVM.featuredProducts;

    List filteredProducts;
    if (_searchQuery.isNotEmpty) {
      filteredProducts = featuredProducts
          .where((p) =>
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    } else if (_selectedCategoryId != null) {
      filteredProducts = featuredProducts
          .where((p) => p.category == _selectedCategoryName)
          .toList();
    } else {
      filteredProducts = featuredProducts;
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,

      // ── FIXED HEADER (stays at top always) ──────────────────────────
      appBar: AppHeader(
        searchController: _searchController,
        searchQuery: _searchQuery,
        onSearchChanged: (value) => setState(() {
          _searchQuery = value;
          if (value.isNotEmpty) {
            _selectedCategoryId = null;
            _selectedCategoryName = null;
          }
        }),
        onSearchClear: () {
          _searchController.clear();
          setState(() => _searchQuery = '');
        },
      ),

      // ── BODY: everything scrolls, footer at the very bottom ─────────
      body: homeVM.isLoading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Banner ──────────────────────────────────────
            HeroSection(
              onShopNow: _goToProductListing,   // ← Shop Now navigates
              onViewDeals: _goToProductListing, // ← View Deals navigates
            ),
            const SizedBox(height: 24),

            // ── Search result label ──────────────────────────────
            if (_searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Results for "$_searchQuery"',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // ── Categories (hidden during search) ────────────────
            if (_searchQuery.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Shop by Category',
                  style: AppTextStyles.heading2,
                ),
              ),
              const SizedBox(height: 12),

              categories.isEmpty
                  ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No categories available',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              )
                  : Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: 130,
                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                    children: List.generate(
                      categories.length,
                          (index) {
                        final category = categories[index];
                        final isSelected =
                            _selectedCategoryId == category.id;
                        final isFirst = index == 0;
                        final isLast =
                            index == categories.length - 1;

                        return Expanded(
                          child: GestureDetector(
                            onTap: () => _onCategoryTap(
                                category.id, category.name),
                            child: AnimatedContainer(
                              duration: const Duration(
                                  milliseconds: 200),
                              margin: EdgeInsets.only(
                                left: isFirst ? 0 : 5,
                                right: isLast ? 0 : 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E1B3A),
                                borderRadius:
                                BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.accent
                                      : Colors.transparent,
                                  width: 2,
                                ),
                                boxShadow: isSelected
                                    ? [
                                  BoxShadow(
                                    color: AppColors.accent
                                        .withOpacity(0.35),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  )
                                ]
                                    : [
                                  BoxShadow(
                                    color: Colors.black
                                        .withOpacity(0.3),
                                    blurRadius: 6,
                                    offset:
                                    const Offset(0, 3),
                                  )
                                ],
                              ),
                              child: _buildCategoryContent(
                                  category),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],

            // ── Smart Expiry Deals ────────────────────────────────
            if (_searchQuery.isEmpty && _selectedCategoryId == null)
              SmartExpiryDealsSection(
                products: homeVM.allProductsForExpiry,
              ),

            // ── Selected category label + clear button ───────────
            if (_selectedCategoryId != null && _searchQuery.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _selectedCategoryName ?? '',
                      style: AppTextStyles.heading2,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() {
                        _selectedCategoryId = null;
                        _selectedCategoryName = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color:
                              AppColors.accent.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.close,
                                color: AppColors.accent, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Clear',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Section heading ──────────────────────────────────
            if (_selectedCategoryId == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _searchQuery.isNotEmpty
                      ? 'Search Results'
                      : 'Featured Products',
                  style: AppTextStyles.heading2,
                ),
              ),

            const SizedBox(height: 12),

            // ── Products Grid ────────────────────────────────────
            filteredProducts.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const Icon(
                      Icons.search_off_rounded,
                      color: Colors.white24,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _selectedCategoryId != null
                          ? 'No products in this category yet'
                          : 'No products found',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 16),
                    ),
                  ],
                ),
              ),
            )
                : GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:
                ResponsiveHelper.gridCrossAxisCount(context),
                childAspectRatio: 0.75,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                return FeaturedProductCard(
                    product: filteredProducts[index]);
              },
            ),

            const SizedBox(height: 40),

            // ── FOOTER at bottom of scroll ───────────────────────
            const AppFooter(),
          ],
        ),
      ),
    );
  }

  // ── Category card content ────────────────────────────────────────────
  Widget _buildCategoryContent(dynamic category) {
    final String imageUrl = category.imageUrl ?? '';
    final bool isValid = _isValidNetworkUrl(imageUrl);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: Color(0xFF2D2950),
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: isValid
                ? Image.network(
              imageUrl,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  _emojiWidget(category.name ?? ''),
            )
                : _emojiWidget(category.name ?? ''),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            category.name ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── Emoji fallback ───────────────────────────────────────────────────
  Widget _emojiWidget(String name) {
    final n = name.toLowerCase();
    String emoji = '📦';
    if (n.contains('dairy'))       emoji = '🥛';
    else if (n.contains('bev'))    emoji = '🥤';
    else if (n.contains('snack'))  emoji = '🍿';
    else if (n.contains('house'))  emoji = '🧹';
    else if (n.contains('froz'))   emoji = '🧊';
    else if (n.contains('baker'))  emoji = '🍞';
    else if (n.contains('fruit'))  emoji = '🍎';
    else if (n.contains('veg'))    emoji = '🥦';
    else if (n.contains('essen'))  emoji = '🛒';
    else if (n.contains('meat'))   emoji = '🥩';
    else if (n.contains('other'))  emoji = '🏷️';
    return Center(
        child: Text(emoji, style: const TextStyle(fontSize: 26)));
  }
}