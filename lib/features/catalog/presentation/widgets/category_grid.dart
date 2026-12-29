import 'package:flutter/material.dart';

import '../../../../core/ui.dart';
import '../../domain/entities/service_category.dart';

/// Grid of category tiles that adapts its column count to the screen:
/// 3 columns on small phones, 4 on most phones, more on tablets.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.onSelected,
  });

  final List<ServiceCategory> categories;
  final ValueChanged<ServiceCategory> onSelected;

  static const double _spacing = Space.xs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 88).floor().clamp(3, 7);
        final tileWidth =
            (constraints.maxWidth - _spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: _spacing,
          runSpacing: Space.sm,
          children: [
            for (final category in categories)
              SizedBox(
                width: tileWidth,
                child: CategoryTile(
                  category: category,
                  onTap: () => onSelected(category),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Icon + name. Used in the grid above.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});

  final ServiceCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category.iconKey);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(Radii.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(child: IconBox(style.icon, color: style.color, size: 42)),
            ),
            const Gap(Space.xs),
            Text(
              category.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
