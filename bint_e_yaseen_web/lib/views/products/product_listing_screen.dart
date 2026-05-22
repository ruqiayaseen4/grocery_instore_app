import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/product_viewmodel.dart';
import '../../widgets/products/product_card.dart';
import '../../widgets/shared/app_header.dart';
import '../../widgets/shared/app_footer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_helper.dart';

enum SortOption { popularity, priceLowToHigh, priceHighToLow, nameAtoZ }

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  SortOption _selectedSort = SortOption.popularity;

  static const List<String> _categories = [
    'All',
    'Dairy',
    'Essentials',
    'Fruits',
    'Others',
    'Vegetables',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductViewModel>(context, listen: false).loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _sortLabel(SortOption option) {
    switch (option) {
      case SortOption.popularity:
        return 'Popularity';
      case SortOption.priceLowToHigh:
        return 'Price: Low to High';
      case SortOption.priceHighToLow:
        return 'Price: High to Low';
      case SortOption.nameAtoZ:
        return 'Name: A to Z';
    }
  }

  List applySorting(List products) {
    final sorted = List.from(products);
    switch (_selectedSort) {
      case SortOption.popularity:
        break;
      case SortOption.priceLowToHigh:
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHighToLow:
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.nameAtoZ:
        sorted.sort((a, b) =>
            a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final productVM = Provider.of<ProductViewModel>(context);
    final isMobile = MediaQuery.of(context).size.width < 600;
    final sortedProducts = applySorting(productVM.products);

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,
      appBar: AppHeader(
        searchController: _searchController,
        searchQuery: _searchQuery,
        onSearchChanged: (value) {
          setState(() => _searchQuery = value);
          productVM.searchProducts(value);
        },
        onSearchClear: () {
          _searchController.clear();
          setState(() => _searchQuery = '');
          productVM.searchProducts('');
        },
      ),
      body: productVM.isLoading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary))
          : isMobile
          ? _buildMobileLayout(productVM, sortedProducts)
          : _buildDesktopLayout(productVM, sortedProducts),
    );
  }

  // ── Mobile layout ────────────────────────────────────────────────────
  Widget _buildMobileLayout(ProductViewModel productVM, List sortedProducts) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCategoryChips(productVM),
          _buildProductsHeader(productVM, sortedProducts),
          _buildProductsGrid(sortedProducts),
          const SizedBox(height: 40),
          const AppFooter(),
        ],
      ),
    );
  }

  // ── Desktop layout ────────────────────────────────────────────────────
  // FINAL FIX:
  // - Ek hi SingleChildScrollView poori screen scroll karta hai
  // - Row mein sirf sidebar + products hain
  // - AppFooter Row ke BAHAR Column ka last child hai → puri width ✅
  // - Koi IntrinsicHeight ya Expanded nahi → koi crash nahi ✅
  Widget _buildDesktopLayout(ProductViewModel productVM, List sortedProducts) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Sidebar + Products ────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Left Sidebar ────────────────────────────────────
              SizedBox(
                width: 220,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Filters',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              productVM.clearFilter();
                              setState(() =>
                              _selectedSort = SortOption.popularity);
                            },
                            child: Text(
                              'Clear All',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Category',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),

                      ..._categories.map((cat) {
                        final isSelected = productVM.selectedCategory == cat;
                        return GestureDetector(
                          onTap: () => productVM.filterByCategory(cat),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.white38,
                                      width: 2,
                                    ),
                                    color: isSelected
                                        ? AppColors.primary
                                        : Colors.transparent,
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check,
                                      size: 10, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  cat,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white70,
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),

                      const SizedBox(height: 24),
                      const Divider(color: Colors.white12),
                      const SizedBox(height: 16),

                      const Text(
                        'Price Range',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),

                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.primary,
                          inactiveTrackColor: Colors.white12,
                          thumbColor: AppColors.primary,
                          overlayColor:
                          AppColors.primary.withOpacity(0.2),
                          trackHeight: 3,
                        ),
                        child: Slider(
                          value: productVM.currentMaxPrice
                              .clamp(0, productVM.maxPrice)
                              .toDouble(),
                          min: 0,
                          max: productVM.maxPrice > 0
                              ? productVM.maxPrice
                              : 10000,
                          onChanged: (value) =>
                              productVM.setPriceRange(value),
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Rs. 0',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 12),
                          ),
                          Text(
                            'Rs. ${productVM.currentMaxPrice.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Vertical divider ────────────────────────────────
              Container(width: 1, color: Colors.white10),

              // ── Right: Products ─────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProductsHeader(productVM, sortedProducts),
                    _buildProductsGrid(sortedProducts),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),

          // ── Footer — Row ke BAHAR, puri width ✅ ────────────────
          const AppFooter(),
        ],
      ),
    );
  }

  // ── Horizontal category chips (mobile) ───────────────────────────────
  Widget _buildCategoryChips(ProductViewModel productVM) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = productVM.selectedCategory == cat;
          return GestureDetector(
            onTap: () => productVM.filterByCategory(cat),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : const Color(0xFF1E1B3A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.white24,
                ),
              ),
              child: Text(
                cat,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 12,
                  fontWeight:
                  isSelected ? FontWeight.w700 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Products header with sort dropdown ───────────────────────────────
  Widget _buildProductsHeader(
      ProductViewModel productVM, List sortedProducts) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _searchQuery.isNotEmpty
                      ? 'Results for "$_searchQuery"'
                      : productVM.selectedCategory == 'All'
                      ? 'All Products'
                      : productVM.selectedCategory,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${sortedProducts.length} products found',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1B3A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white24),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<SortOption>(
                  value: _selectedSort,
                  dropdownColor: const Color(0xFF1E1B3A),
                  iconEnabledColor: Colors.white70,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                  items: SortOption.values.map((option) {
                    return DropdownMenuItem(
                      value: option,
                      child: Text(_sortLabel(option)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedSort = value);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Products grid ────────────────────────────────────────────────────
  Widget _buildProductsGrid(List sortedProducts) {
    if (sortedProducts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(60),
          child: Column(
            children: [
              Icon(Icons.search_off_rounded,
                  color: Colors.white24, size: 56),
              SizedBox(height: 16),
              Text(
                'No products found',
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: ResponsiveHelper.gridCrossAxisCount(context),
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: sortedProducts.length,
      itemBuilder: (context, index) {
        return ProductCard(product: sortedProducts[index]);
      },
    );
  }
}