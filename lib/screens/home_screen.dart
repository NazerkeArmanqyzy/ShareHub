// lib/screens/home_screen.dart
// Main home/discovery screen with search, categories, and item lists

import 'package:flutter/material.dart';
import '../models/rental_item_model.dart';
import '../models/category_model.dart';
import '../services/app_controller.dart';
import '../services/mock_data_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/item_card.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  final Set<String>? favoriteIds;
  final Function(String)? onFavoriteToggle;

  const HomeScreen({
    super.key,
    this.favoriteIds,
    this.onFavoriteToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategoryId = 'all';
  List<RentalItemModel> _displayedItems = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _displayedItems = AppController.instance.items;
  }

  void _onSearch(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      _displayedItems = AppController.instance.searchItems(query);
    });
  }

  void _onCategorySelect(String categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _displayedItems = AppController.instance.itemsByCategory(categoryId);
      _isSearching = false;
      _searchController.clear();
    });
  }

  void _navigateToDetail(RentalItemModel item) {
    Navigator.pushNamed(context, AppConstants.itemDetail, arguments: item);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppController.instance;
    final favoriteIds = widget.favoriteIds ?? controller.favoriteIds;
    final onFavoriteToggle =
        widget.onFavoriteToggle ?? controller.toggleFavorite;
    final unreadNotifications = controller.unreadNotificationCount;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(context),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${AppHelpers.getGreeting()}, ${(controller.sessionUser?.name ?? 'Alex').split(' ').first}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryTextColor(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Explore nearby rentals',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.secondaryTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Notification bell
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(
                              context, AppConstants.notifications),
                          child: Stack(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceColor(context),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Icon(Icons.notifications_outlined,
                                    size: 22,
                                    color: AppTheme.primaryTextColor(context)),
                              ),
                              if (unreadNotifications > 0)
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Avatar
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(
                              context, AppConstants.profile),
                          child: AvatarWidget(
                            imageUrl: controller.sessionUser?.avatarUrl,
                            name: controller.sessionUser?.name ?? 'Alex',
                            size: 44,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Search bar
                    AppSearchBar(
                      controller: _searchController,
                      onChanged: _onSearch,
                      onFilterTap: () => _showFilterSheet(context),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // ── AI Features banner ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Smart Features'),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 100,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          AIFeatureCard(
                            title: 'Photo Research',
                            subtitle: 'Scan and identify items',
                            icon: Icons.camera_alt_rounded,
                            color: const Color(0xFF8B5CF6),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppConstants.smartFeatures,
                            ),
                          ),
                          const SizedBox(width: 10),
                          AIFeatureCard(
                            title: 'Price Advisor',
                            subtitle: 'AI pricing insights',
                            icon: Icons.auto_awesome_rounded,
                            color: AppColors.primary,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppConstants.smartFeatures,
                            ),
                          ),
                          const SizedBox(width: 10),
                          AIFeatureCard(
                            title: 'Demand Insights',
                            subtitle: 'See popular categories',
                            icon: Icons.map_rounded,
                            color: const Color(0xFF10B981),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppConstants.smartFeatures,
                            ),
                          ),
                          const SizedBox(width: 10),
                          AIFeatureCard(
                            title: 'Smart Locker',
                            subtitle: 'QR code pickup',
                            icon: Icons.lock_rounded,
                            color: const Color(0xFF3B82F6),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppConstants.smartFeatures,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ── Categories ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: SectionHeader(title: 'Categories'),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: MockDataService.categories.length,
                      itemBuilder: (context, index) {
                        final cat = MockDataService.categories[index];
                        return _CategoryChip(
                          category: cat,
                          isSelected: _selectedCategoryId == cat.id,
                          onTap: () => _onCategorySelect(cat.id),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // ── If searching: show results ────────────────────────────────
            if (_isSearching || _selectedCategoryId != 'all')
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: _isSearching
                            ? 'Search Results (${_displayedItems.length})'
                            : '${MockDataService.categories.firstWhere((c) => c.id == _selectedCategoryId).name} (${_displayedItems.length})',
                      ),
                      const SizedBox(height: 12),
                      if (_displayedItems.isEmpty)
                        const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No items found',
                          subtitle: 'Try a different search term or category',
                        )
                      else
                        ..._displayedItems.map((item) => ItemListCard(
                              item: item,
                              isFavorite: favoriteIds.contains(item.id),
                              onFavoriteTap: () => onFavoriteToggle(item.id),
                              onTap: () => _navigateToDetail(item),
                            )),
                    ],
                  ),
                ),
              )
            else ...[
              // ── Nearby items ─────────────────────────────────────────────
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: 'Nearby'),
                      SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 230,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: controller.nearbyItems.length,
                    itemBuilder: (context, index) {
                      final item = controller.nearbyItems[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: ItemCard(
                          item: item,
                          isFavorite: favoriteIds.contains(item.id),
                          onFavoriteTap: () => onFavoriteToggle(item.id),
                          onTap: () => _navigateToDetail(item),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ── Popular items ────────────────────────────────────────────
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: 'Popular Now'),
                      SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 230,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: controller.popularItems.length,
                    itemBuilder: (context, index) {
                      final item = controller.popularItems[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: ItemCard(
                          item: item,
                          isFavorite: favoriteIds.contains(item.id),
                          onFavoriteTap: () => onFavoriteToggle(item.id),
                          onTap: () => _navigateToDetail(item),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ── Recommended ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Recommended'),
                      const SizedBox(height: 12),
                      ...controller.featuredItems.map((item) => ItemListCard(
                            item: item,
                            isFavorite: favoriteIds.contains(item.id),
                            onFavoriteTap: () => onFavoriteToggle(item.id),
                            onTap: () => _navigateToDetail(item),
                          )),
                    ],
                  ),
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _FilterSheet(),
    );
  }
}

// ── Category chip widget ────────────────────────────────────────────────────
class _CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected
                    ? category.color
                    : category.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: category.color.withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                category.icon,
                color: isSelected ? Colors.white : category.color,
                size: 26,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter bottom sheet ──────────────────────────────────────────────────────
class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  RangeValues _priceRange = const RangeValues(0, 100);
  double _maxDistance = 5;
  double _minRating = 4.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Filter Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          const Text('Price per day',
              style: TextStyle(fontWeight: FontWeight.w600)),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 200,
            divisions: 20,
            activeColor: AppColors.primary,
            labels: RangeLabels('\$${_priceRange.start.toInt()}',
                '\$${_priceRange.end.toInt()}'),
            onChanged: (v) => setState(() => _priceRange = v),
          ),
          const Text('Max Distance',
              style: TextStyle(fontWeight: FontWeight.w600)),
          Slider(
            value: _maxDistance,
            min: 0.5,
            max: 20,
            divisions: 39,
            activeColor: AppColors.primary,
            label: '${_maxDistance.toStringAsFixed(1)} km',
            onChanged: (v) => setState(() => _maxDistance = v),
          ),
          const Text('Minimum Rating',
              style: TextStyle(fontWeight: FontWeight.w600)),
          Slider(
            value: _minRating,
            min: 0,
            max: 5,
            divisions: 10,
            activeColor: AppColors.primary,
            label: _minRating.toStringAsFixed(1),
            onChanged: (v) => setState(() => _minRating = v),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Apply Filters',
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
