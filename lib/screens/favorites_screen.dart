import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import '../widgets/item_card.dart';

class FavoritesScreen extends StatefulWidget {
  final Set<String>? favoriteIds;
  final Function(String)? onFavoriteToggle;

  const FavoritesScreen({
    super.key,
    this.favoriteIds,
    this.onFavoriteToggle,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    final controller = AppController.instance;
    final activeFavoriteIds = widget.favoriteIds ?? controller.favoriteIds;
    final favoriteToggle = widget.onFavoriteToggle ?? controller.toggleFavorite;
    final favorites = controller.items
        .where((item) => activeFavoriteIds.contains(item.id))
        .toList()
      ..sort(
        (a, b) => _sortAscending
            ? a.pricePerDay.compareTo(b.pricePerDay)
            : b.pricePerDay.compareTo(a.pricePerDay),
      );

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(context),
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: [
          if (favorites.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _sortAscending = !_sortAscending),
              child: Text(
                _sortAscending ? 'Price ↑' : 'Price ↓',
                style: const TextStyle(color: AppColors.primary),
              ),
            ),
        ],
      ),
      body: favorites.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No favorites yet',
              subtitle:
                  'Tap the heart icon on any item to save it here for quick access',
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${favorites.length} saved item${favorites.length == 1 ? '' : 's'}',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.secondaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Keep your shortlist here so you can compare listings and come back when you are ready to book.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.secondaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final item = favorites[index];
                        return ItemCard(
                          item: item,
                          isFavorite: true,
                          width: double.infinity,
                          onFavoriteTap: () => favoriteToggle(item.id),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppConstants.itemDetail,
                            arguments: item,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
