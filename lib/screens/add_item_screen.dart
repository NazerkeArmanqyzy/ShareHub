import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/rental_item_model.dart';
import '../services/app_controller.dart';
import '../services/mock_data_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _depositController = TextEditingController();
  final _locationController = TextEditingController();
  final List<_PhotoChoice> _photoChoices = const [
    _PhotoChoice(
      label: 'Camera',
      url:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&fit=crop&w=900&q=80',
    ),
    _PhotoChoice(
      label: 'Action Cam',
      url:
          'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?auto=format&fit=crop&w=900&q=80',
    ),
    _PhotoChoice(
      label: 'Drill Set',
      url:
          'https://images.unsplash.com/photo-1504148455328-c376907d081c?auto=format&fit=crop&w=900&q=80',
    ),
    _PhotoChoice(
      label: 'Camping Gear',
      url:
          'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=80',
    ),
    _PhotoChoice(
      label: 'Laptop',
      url:
          'https://images.unsplash.com/photo-1517336714739-489689fd1ca8?auto=format&fit=crop&w=900&q=80',
    ),
    _PhotoChoice(
      label: 'Projector',
      url:
          'https://images.unsplash.com/photo-1528395874238-34ebe249b3f2?auto=format&fit=crop&w=900&q=80',
    ),
  ];

  CategoryModel? _selectedCategory;
  bool _isLoading = false;
  bool _smartLockerEnabled = false;
  bool _showPriceAdvisor = false;
  bool _didLoadInitialState = false;
  List<String> _photos = <String>[];
  RentalItemModel? _editingItem;

  bool get _isEditing => _editingItem != null;

  Map<String, double> get _priceRange {
    if (_selectedCategory == null) return {'min': 20, 'max': 45};
    return AppController.instance.recommendedPriceRange(_selectedCategory!.id);
  }

  String get _demandLevel {
    if (_selectedCategory == null) return 'Select a category';
    return AppController.instance.demandLevel(_selectedCategory!.id);
  }

  String get _demandDescription {
    if (_selectedCategory == null) {
      return 'Pick a category to estimate pricing and local demand.';
    }
    return AppController.instance.demandDescription(_selectedCategory!.id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadInitialState) return;
    _didLoadInitialState = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is RentalItemModel) {
      _editingItem = args;
      _titleController.text = args.title;
      _descController.text = args.description;
      _priceController.text = args.pricePerDay.toStringAsFixed(0);
      _depositController.text = args.deposit.toStringAsFixed(0);
      _locationController.text = args.location;
      _selectedCategory = MockDataService.categories.firstWhere(
        (category) => category.id == args.categoryId,
        orElse: () => MockDataService.categories[1],
      );
      _smartLockerEnabled = args.features.contains('Smart locker pickup');
      _photos = List<String>.from(args.imageUrls);
    }
  }

  Future<void> _pickPhotos() async {
    final workingSelection = List<String>.from(_photos);
    final selected = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.borderColor(context),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Add Photos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose up to 5 images for your listing. Tap again to remove one.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.secondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: _photoChoices.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (context, index) {
                      final choice = _photoChoices[index];
                      final selected = workingSelection.contains(choice.url);
                      return GestureDetector(
                        onTap: () {
                          setSheetState(() {
                            if (selected) {
                              workingSelection.remove(choice.url);
                            } else if (workingSelection.length < 5) {
                              workingSelection.add(choice.url);
                            }
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : AppTheme.borderColor(context),
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(16),
                                        ),
                                        child: Image.network(
                                          choice.url,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? AppColors.primary
                                              : Colors.black.withValues(
                                                  alpha: 0.45),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          selected
                                              ? Icons.check_rounded
                                              : Icons.add_rounded,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  choice.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryTextColor(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Use Selected Photos',
                  onTap: () => Navigator.pop(context, workingSelection),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (selected == null) return;
    setState(() => _photos = selected);
  }

  void _movePhoto(int index, int direction) {
    final target = index + direction;
    if (target < 0 || target >= _photos.length) return;
    setState(() {
      final photo = _photos.removeAt(index);
      _photos.insert(target, photo);
    });
  }

  Future<void> _usePhotoResearch() async {
    final presets = [
      (
        categoryId: 'electronics',
        title: 'GoPro Hero 12 Bundle',
        description:
            'Action camera kit with charger, memory card, and protective case.',
        price: '19',
        image:
            'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?auto=format&fit=crop&w=900&q=80',
      ),
      (
        categoryId: 'cameras',
        title: 'Canon EOS R Camera Kit',
        description:
            'Mirrorless camera with lens, battery, strap, and carry pouch.',
        price: '42',
        image:
            'https://images.unsplash.com/photo-1510127034890-ba27508e9f1c?auto=format&fit=crop&w=900&q=80',
      ),
      (
        categoryId: 'tools',
        title: 'Makita Drill Combo Set',
        description:
            'Cordless drill, charger, spare battery, and bit set for home projects.',
        price: '16',
        image:
            'https://images.unsplash.com/photo-1504148455328-c376907d081c?auto=format&fit=crop&w=900&q=80',
      ),
    ];

    final selected = await showModalBottomSheet<
        ({
          String categoryId,
          String description,
          String image,
          String price,
          String title
        })>(
      context: context,
      backgroundColor: AppTheme.surfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Photo Research',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose a detected item type to apply suggested title, category, image, and pricing.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.secondaryTextColor(context),
              ),
            ),
            const SizedBox(height: 12),
            ...presets.map(
              (preset) => ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(preset.image),
                ),
                title: Text(preset.title),
                subtitle: const Text('Apply research result'),
                onTap: () => Navigator.pop(context, preset),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected == null) return;
    setState(() {
      _selectedCategory = MockDataService.categories.firstWhere(
        (category) => category.id == selected.categoryId,
      );
      _titleController.text = selected.title;
      _descController.text = selected.description;
      _priceController.text = selected.price;
      _locationController.text = _locationController.text.isEmpty
          ? 'Campus Center pickup'
          : _locationController.text;
      _photos = [selected.image];
      _showPriceAdvisor = true;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Photo Research filled in listing details.')),
    );
  }

  void _showPriceSuggestions() {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a category first.')),
      );
      return;
    }
    setState(() => _showPriceAdvisor = true);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill in the required listing details.')),
      );
      return;
    }
    setState(() => _isLoading = true);
    final item = await AppController.instance.saveListing(
      itemId: _editingItem?.id,
      title: _titleController.text,
      description: _descController.text,
      categoryId: _selectedCategory!.id,
      categoryName: _selectedCategory!.name,
      pricePerDay: double.parse(_priceController.text),
      deposit: double.tryParse(_depositController.text) ?? 0,
      location: _locationController.text,
      hasSmartLocker: _smartLockerEnabled,
      imageUrls: _photos.isEmpty
          ? [_photoChoices.first.url]
          : _photos,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isEditing ? 'Listing Updated' : 'Listing Published'),
        content: Text(
          _isEditing
              ? '${item.title} has been updated successfully.'
              : '${item.title} is now live and available for nearby renters.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back to Profile'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _depositController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(context),
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Listing' : 'Add Listing'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageIntro(
                  eyebrow: _isEditing ? 'Update Listing' : 'Create Listing',
                  title: _isEditing
                      ? 'Refresh your listing details'
                      : 'List an item with confidence',
                  subtitle:
                      'Upload strong photos, set a fair price, and keep pickup details clear for renters.',
                ),
                const SizedBox(height: 20),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Photos',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryTextColor(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Add up to 5 photos. The first image becomes the cover photo.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.secondaryTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 132,
                            child: PrimaryButton(
                              label: 'Add Photos',
                              height: 46,
                              onTap: _pickPhotos,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_photos.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 24,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: AppTheme.elevatedSurfaceColor(context),
                            border: Border.all(
                              color: AppTheme.borderColor(context),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 34,
                                color: AppTheme.hintColor(context),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No photos selected yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryTextColor(context),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Add multiple photos to make your listing feel trustworthy and complete.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.secondaryTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Column(
                          children: List.generate(_photos.length, (index) {
                            final url = _photos[index];
                            return Container(
                              margin: EdgeInsets.only(
                                bottom: index == _photos.length - 1 ? 0 : 12,
                              ),
                              child: SurfaceCard(
                                padding: const EdgeInsets.all(10),
                                color: AppTheme.elevatedSurfaceColor(context),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        url,
                                        width: 78,
                                        height: 78,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            index == 0
                                                ? 'Cover photo'
                                                : 'Photo ${index + 1}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.primaryTextColor(
                                                context,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Use the arrows to change order or remove an image you no longer want.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppTheme
                                                  .secondaryTextColor(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      children: [
                                        IconButton(
                                          onPressed: index == 0
                                              ? null
                                              : () => _movePhoto(index, -1),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_up_rounded,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: index == _photos.length - 1
                                              ? null
                                              : () => _movePhoto(index, 1),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => setState(
                                            () => _photos.removeAt(index),
                                          ),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'Use Photo Research',
                        leading: const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        onTap: _usePhotoResearch,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Listing details',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _AppField(
                        controller: _titleController,
                        label: 'Title',
                        hint: 'What are you listing?',
                        validator: (value) => (value ?? '').trim().isEmpty
                            ? 'Enter a listing title.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _CategorySelector(
                        selectedCategory: _selectedCategory,
                        onChanged: (category) => setState(() {
                          _selectedCategory = category;
                          _showPriceAdvisor = false;
                        }),
                      ),
                      const SizedBox(height: 14),
                      _AppField(
                        controller: _descController,
                        label: 'Description',
                        hint:
                            'Describe condition, included accessories, and anything renters should know.',
                        maxLines: 4,
                        validator: (value) => (value ?? '').trim().length < 12
                            ? 'Add a little more detail for renters.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _AppField(
                              controller: _priceController,
                              label: 'Price per day',
                              hint: '25',
                              keyboardType: TextInputType.number,
                              validator: (value) =>
                                  double.tryParse(value ?? '') == null
                                      ? 'Enter a valid amount.'
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _AppField(
                              controller: _depositController,
                              label: 'Deposit',
                              hint: '50',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _AppField(
                        controller: _locationController,
                        label: 'Pickup location',
                        hint: 'Library entrance, campus center, etc.',
                        validator: (value) => (value ?? '').trim().isEmpty
                            ? 'Enter a pickup location.'
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Pricing guidance',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryTextColor(context),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _showPriceSuggestions,
                            child: const Text('Show advisor'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _MetricChip(
                            label: 'Suggested range',
                            value:
                                '\$${_priceRange['min']!.toStringAsFixed(0)} - \$${_priceRange['max']!.toStringAsFixed(0)}',
                          ),
                          _MetricChip(
                            label: 'Demand',
                            value: _demandLevel,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _demandDescription,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppTheme.secondaryTextColor(context),
                        ),
                      ),
                      if (_showPriceAdvisor) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Tip: listings near the middle of the suggested range usually convert better while still feeling fair to renters.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.primaryTextColor(context),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.info,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Enable Smart Locker pickup',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryTextColor(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Offer secure self-serve pickup with a generated locker code.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.secondaryTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _smartLockerEnabled,
                        onChanged: (value) =>
                            setState(() => _smartLockerEnabled = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: _isEditing ? 'Save Changes' : 'Publish Listing',
                  onTap: _isLoading ? null : _submit,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppField extends StatelessWidget {
  const _AppField({
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryTextColor(context),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
          ),
        ),
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({
    required this.selectedCategory,
    required this.onChanged,
  });

  final CategoryModel? selectedCategory;
  final ValueChanged<CategoryModel?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryTextColor(context),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<CategoryModel>(
          initialValue: selectedCategory,
          decoration: const InputDecoration(
            hintText: 'Choose a category',
          ),
          items: MockDataService.categories
              .where((category) => category.id != 'all')
              .map(
                (category) => DropdownMenuItem<CategoryModel>(
                  value: category,
                  child: Text(category.name),
                ),
              )
              .toList(),
          onChanged: onChanged,
          validator: (value) =>
              value == null ? 'Choose a category for the listing.' : null,
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.elevatedSurfaceColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.secondaryTextColor(context),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoChoice {
  final String label;
  final String url;

  const _PhotoChoice({
    required this.label,
    required this.url,
  });
}
