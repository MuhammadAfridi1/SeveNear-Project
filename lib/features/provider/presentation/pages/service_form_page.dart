import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/ui.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/domain/entities/service_category.dart';
import '../../../catalog/domain/entities/service_listing.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../../../catalog/presentation/providers/provider_services_provider.dart';
import '../../../catalog/presentation/widgets/service_card.dart';

/// Add or edit a service. When [existing] is null a new service is created.
///
/// A live preview shows exactly how customers will see the listing.
class ServiceFormPage extends StatefulWidget {
  const ServiceFormPage({super.key, this.existing});

  final ServiceListing? existing;

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _price = TextEditingController(
    text: widget.existing == null ? '' : '${widget.existing!.price}',
  );
  late final _description =
      TextEditingController(text: widget.existing?.description);

  String? _categoryId;
  late String _city;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.existing?.categoryId;
    final city = widget.existing?.city ?? context.read<AuthProvider>().user?.city;
    _city = AppConstants.cities.contains(city) ? city! : AppConstants.defaultCity;
    // Refresh the live preview while typing.
    for (final controller in [_title, _price, _description]) {
      controller.addListener(_refreshPreview);
    }
  }

  void _refreshPreview() => setState(() {});

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  void _close() => context.popOrGo(AppRoutes.providerServices);

  /// Builds the listing from the current form values.
  ServiceListing _draft(ServiceCategory? category) {
    final user = context.read<AuthProvider>().user!;
    final price = num.tryParse(_price.text.trim()) ?? 0;
    final base = widget.existing ??
        ServiceListing(
          id: '',
          providerId: user.uid,
          providerName: user.name,
          categoryId: '',
          categoryName: '',
          categoryIconKey: 'general',
          title: '',
          description: '',
          price: 0,
          city: _city,
        );
    return base.copyWith(
      categoryId: category?.id ?? base.categoryId,
      categoryName: category?.name ?? base.categoryName,
      categoryIconKey: category?.iconKey ?? base.categoryIconKey,
      title: _title.text.trim(),
      description: _description.text.trim(),
      price: price,
      city: _city,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final catalog = context.read<CatalogProvider>();
    final services = context.read<ProviderServicesProvider>();
    final service = _draft(catalog.categoryById(_categoryId!));

    setState(() => _saving = true);
    final ok = await runWithFeedback(
      context,
      () => services.save(service),
      successMessage: _isEditing ? 'Service updated' : 'Service published',
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) _close();
  }

  Future<void> _delete() async {
    final services = context.read<ProviderServicesProvider>();
    final confirmed = await confirmAction(
      context,
      title: 'Delete this service?',
      message: '"${widget.existing!.title}" will be removed permanently.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await runWithFeedback(
      context,
      () => services.delete(widget.existing!),
      successMessage: 'Service deleted',
    );
    if (ok && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final categories = catalog.categories;
    final selected =
        _categoryId == null ? null : catalog.categoryById(_categoryId!);

    return AppPage(
      onBack: _close,
      title: _isEditing ? 'Edit service' : 'New service',
      subtitle: _isEditing
          ? 'Changes are visible to customers right away.'
          : 'Tell customers what you offer.',
      actions: [
        if (_isEditing)
          CircleIconButton(
            icon: Icons.delete_outline_rounded,
            tooltip: 'Delete service',
            onPressed: _saving ? null : _delete,
          ),
      ],
      bottomBar: AppButton.primary(
        label: _isEditing ? 'Save changes' : 'Publish service',
        icon: _isEditing ? Icons.check_rounded : Icons.rocket_launch_outlined,
        loading: _saving,
        onPressed: _save,
      ),
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CategoryPicker(
                categories: categories,
                selectedId: _categoryId,
                onChanged: (id) => setState(() => _categoryId = id),
              ),
              AppTextField(
                label: 'Service title',
                controller: _title,
                hint: 'e.g. Ceiling fan installation',
                icon: Icons.title_rounded,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.required(v, 'Title'),
              ),
              AppTextField(
                label: 'Starting price',
                controller: _price,
                hint: '1500',
                prefixText: 'Rs. ',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.positiveNumber(v, 'Price'),
              ),
              AppDropdown<String>(
                label: 'City',
                value: _city,
                icon: Icons.location_city_rounded,
                items: [
                  for (final city in AppConstants.cities)
                    DropdownMenuItem(value: city, child: Text(city)),
                ],
                onChanged: (value) => setState(() => _city = value ?? _city),
              ),
              AppTextField(
                label: 'Description',
                controller: _description,
                hint: 'What is included? How long does it take?',
                maxLines: 5,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => Validators.required(v, 'Description'),
              ),
            ],
          ),
        ),
        Text('PREVIEW', style: AppText.overline),
        const Gap(Space.xs),
        IgnorePointer(
          child: ServiceCard(service: _draft(selected), onTap: null),
        ),
      ],
    );
  }
}

/// Category choice as tappable chips (with validation).
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  final List<ServiceCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      label: 'Category',
      child: FormField<String>(
        initialValue: selectedId,
        validator: (_) => selectedId == null ? 'Choose a category' : null,
        builder: (field) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (categories.isEmpty)
              Text(
                'No categories yet. Ask an administrator to add some.',
                style: AppText.caption,
              ),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final category in categories)
                  _CategoryChip(
                    category: category,
                    selected: category.id == selectedId,
                    onTap: () {
                      onChanged(category.id);
                      field.didChange(category.id);
                    },
                  ),
              ],
            ),
            if (field.hasError) ...[
              const Gap(6),
              Text(
                field.errorText!,
                style: AppText.caption.copyWith(color: AppColors.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ServiceCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category.iconKey);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? Color.lerp(style.color, Colors.white, 0.86) : AppColors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? style.color : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(style.icon, size: 18, color: style.color),
                const Gap(6),
                Text(category.name, style: AppText.label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
