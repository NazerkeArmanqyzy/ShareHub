import 'package:flutter/material.dart';

import '../models/booking_model.dart';
import '../models/category_model.dart';
import '../models/rental_item_model.dart';
import '../services/app_controller.dart';
import '../services/mock_data_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import '../widgets/item_card.dart';

class SmartFeaturesScreen extends StatefulWidget {
  const SmartFeaturesScreen({super.key});

  @override
  State<SmartFeaturesScreen> createState() => _SmartFeaturesScreenState();
}

class _SmartFeaturesScreenState extends State<SmartFeaturesScreen> {
  CategoryModel? _photoSearchCategory;
  CategoryModel? _pricingCategory;
  double _condition = 0.75;
  final _titleController = TextEditingController();

  List<RentalItemModel> get _photoResults {
    final controller = AppController.instance;
    if (_photoSearchCategory == null) return const [];
    return controller
        .itemsByCategory(_photoSearchCategory!.id)
        .take(6)
        .toList();
  }

  double get _suggestedPrice {
    final category = _pricingCategory;
    if (category == null) return 0;
    final items = AppController.instance.itemsByCategory(category.id);
    if (items.isEmpty) return 0;
    final average =
        items.map((item) => item.pricePerDay).reduce((a, b) => a + b) /
            items.length;
    return average * (0.7 + (_condition * 0.6));
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppController.instance;
    final lockerBookings =
        controller.bookings.where((booking) => booking.hasSmartLocker).toList();
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(context),
      appBar: AppBar(title: const Text('Smart Features')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _FeatureSection(
            title: 'Photo Research',
            subtitle:
                'Scan or choose an item type to identify it faster and reuse the result while creating a listing.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MockDataService.categories
                      .where((category) => category.id != 'all')
                      .map(
                        (category) => ChoiceChip(
                          label: Text(category.name),
                          selected: _photoSearchCategory?.id == category.id,
                          onSelected: (_) =>
                              setState(() => _photoSearchCategory = category),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                if (_photoSearchCategory == null)
                  Text(
                    'Select the item type you would upload. The app returns matching listings and helps you confirm the best category before publishing.',
                    style: TextStyle(
                      color: AppTheme.secondaryTextColor(context),
                    ),
                  )
                else if (_photoResults.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matches yet',
                    subtitle: 'Try another item type.',
                  )
                else
                  SizedBox(
                    height: 230,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _photoResults.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final item = _photoResults[index];
                        return ItemCard(
                          item: item,
                          width: 190,
                          isFavorite: controller.isFavorite(item.id),
                          onFavoriteTap: () =>
                              controller.toggleFavorite(item.id),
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
          const SizedBox(height: 16),
          _FeatureSection(
            title: 'Price Advisor',
            subtitle:
                'Estimate a fair rental price using similar nearby listings.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Item title',
                    hintText: 'e.g. Canon camera kit',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<CategoryModel>(
                  initialValue: _pricingCategory,
                  hint: const Text('Select category'),
                  items: MockDataService.categories
                      .where((category) => category.id != 'all')
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _pricingCategory = value),
                ),
                const SizedBox(height: 16),
                Text(
                  'Condition: ${(_condition * 100).round()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryTextColor(context),
                  ),
                ),
                Slider(
                  value: _condition,
                  onChanged: (value) => setState(() => _condition = value),
                ),
                if (_pricingCategory != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recommended daily price',
                          style: TextStyle(
                            color: AppTheme.secondaryTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${_suggestedPrice.toStringAsFixed(0)} / day',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          'Suggested deposit: \$${(_suggestedPrice * 2.5).toStringAsFixed(0)}',
                          style: TextStyle(
                            color: AppTheme.secondaryTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Recommendation is based on comparable ${_pricingCategory!.name.toLowerCase()} listings already active in the app.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.secondaryTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _FeatureSection(
            title: 'Demand Insights',
            subtitle: 'See which categories are hottest near campus right now.',
            child: Column(
              children: MockDataService.categories
                  .where((category) => category.id != 'all')
                  .map((category) {
                final items = controller.itemsByCategory(category.id);
                final level = controller.demandLevel(category.id);
                final levelColor = switch (level) {
                  'High' => AppColors.success,
                  'Medium' => AppColors.warning,
                  _ => AppColors.textSecondary,
                };
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: category.color.withValues(alpha: 0.15),
                    child: Icon(category.icon, color: category.color),
                  ),
                  title: Text(category.name),
                  subtitle: Text(
                    '${items.length} active listings nearby · ${controller.demandDescription(category.id)}',
                  ),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: levelColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      level,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: levelColor,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          _FeatureSection(
            title: 'Smart Lockers',
            subtitle:
                'Use secure locker pickup details for contact-free handoff and return.',
            child: lockerBookings.isEmpty
                ? const EmptyState(
                    icon: Icons.lock_outline_rounded,
                    title: 'No smart locker bookings',
                    subtitle:
                        'Enable Smart Locker during booking or when listing an item.',
                  )
                : Column(
                    children: lockerBookings.map((booking) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(booking.itemTitle),
                          subtitle: Text(
                            booking.pickupLocation ?? 'Campus locker point',
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                booking.lockerCode ?? 'Assigned',
                                style: const TextStyle(
                                  color: AppColors.info,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(booking.statusLabel),
                            ],
                          ),
                          onTap: () => _showLockerDetails(booking),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  void _showLockerDetails(BookingModel booking) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.itemTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const Text(
              'Locker pickup lets both sides exchange the item without coordinating an in-person meetup.',
            ),
            const SizedBox(height: 12),
            Text('Locker code: ${booking.lockerCode ?? 'Assigned at pickup'}'),
            Text('Pickup: ${booking.pickupLocation ?? 'Campus locker point'}'),
            Text(
                'Dates: ${booking.startDate.month}/${booking.startDate.day} - ${booking.endDate.month}/${booking.endDate.day}'),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Open booking',
              onTap: () {
                Navigator.pop(context);
                final item = AppController.instance.itemById(booking.itemId);
                if (item != null) {
                  Navigator.pushNamed(
                    this.context,
                    AppConstants.itemDetail,
                    arguments: item,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _FeatureSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryTextColor(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: AppTheme.secondaryTextColor(context)),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
