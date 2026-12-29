import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../catalog/domain/entities/service_category.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';

/// Create, edit and delete service categories.
class ManageCategoriesPage extends StatelessWidget {
  const ManageCategoriesPage({super.key});

  Future<void> _openEditor(BuildContext context, [ServiceCategory? category]) async {
    final catalog = context.read<CatalogProvider>();
    final result = await showModalBottomSheet<ServiceCategory>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CategorySheet(category: category),
    );
    if (result == null || !context.mounted) return;
    await runWithFeedback(
      context,
      () => catalog.saveCategory(result),
      successMessage: category == null ? 'Category added' : 'Category updated',
    );
  }

  Future<void> _delete(BuildContext context, ServiceCategory category) async {
    final catalog = context.read<CatalogProvider>();
    final confirmed = await confirmAction(
      context,
      title: 'Delete "${category.name}"?',
      message: 'Existing services keep their label, but providers can no '
          'longer choose this category.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runWithFeedback(
      context,
      () => catalog.deleteCategory(category.id),
      successMessage: 'Category deleted',
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final hasCategories = catalog.categories.isNotEmpty;

    return AppPage(
      title: 'Categories',
      subtitle: hasCategories
          ? '${Formatters.plural(catalog.categories.length, 'category')} in the catalogue'
          : 'Organise how customers discover services.',
      actions: [
        CircleIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Add category',
          onPressed: () => _openEditor(context),
        ),
      ],
      floatingActionButton: hasCategories
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New category'),
            )
          : null,
      children: [
        if (catalog.isLoading)
          const SkeletonList(itemHeight: 72)
        else if (!hasCategories)
          EmptyState(
            icon: Icons.category_outlined,
            title: 'No categories yet',
            message: 'Load the starter set (Electrical, Plumbing, AC service) '
                'or add your own.',
            actionLabel: 'Load starter categories',
            onAction: () => runWithFeedback(
              context,
              catalog.seedDefaults,
              successMessage: 'Starter categories added',
            ),
          )
        else
          for (final category in catalog.categories)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: _CategoryItem(
                category: category,
                serviceCount: catalog.serviceCountIn(category.id),
                onEdit: () => _openEditor(context, category),
                onDelete: () => _delete(context, category),
              ),
            ),
      ],
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.category,
    required this.serviceCount,
    required this.onEdit,
    required this.onDelete,
  });

  final ServiceCategory category;
  final int serviceCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category.iconKey);
    return AppCard(
      onTap: onEdit,
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      child: Row(
        children: [
          IconBox(style.icon, color: style.color),
          const Gap(Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.name, style: AppText.subtitle),
                Text(
                  Formatters.plural(serviceCount, 'live service'),
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined, color: AppColors.muted),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet to add / edit a category: name + icon picker.
class _CategorySheet extends StatefulWidget {
  const _CategorySheet({this.category});

  final ServiceCategory? category;

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late String _iconKey = widget.category?.iconKey ?? 'general';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ServiceCategory(
        id: widget.category?.id ?? '',
        name: _name.text.trim(),
        iconKey: _iconKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Lift the sheet above the keyboard.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        0,
        context.pagePadding,
        keyboard + Space.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.category == null ? 'New category' : 'Edit category',
                style: AppText.title,
              ),
              const Gap(Space.lg),
              AppTextField(
                label: 'Name',
                controller: _name,
                hint: 'e.g. Carpentry',
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.required(v, 'Name'),
              ),
              Text('Icon', style: AppText.label),
              const Gap(Space.xs),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final key in CategoryStyle.keys)
                    _IconOption(
                      style: CategoryStyle.of(key),
                      selected: key == _iconKey,
                      onTap: () => setState(() => _iconKey = key),
                    ),
                ],
              ),
              const Gap(Space.xl),
              AppButton.primary(label: 'Save category', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final CategoryStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: style.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: Container(
          width: 84,
          padding: const EdgeInsets.symmetric(vertical: Space.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(
              color: selected ? style.color : AppColors.border,
              width: selected ? 2 : 1,
            ),
            color: selected ? Color.lerp(style.color, Colors.white, 0.9) : AppColors.surface,
          ),
          child: Column(
            children: [
              Icon(style.icon, color: style.color),
              const Gap(Space.xxs),
              Text(
                style.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(fontSize: 11, color: AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
