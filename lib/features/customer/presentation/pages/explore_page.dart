import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../../../catalog/presentation/widgets/service_card.dart';

/// Search, filter by category and sort the service catalogue.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    // Restore the previous search when the tab is revisited.
    _search = TextEditingController(text: context.read<CatalogProvider>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearAll(CatalogProvider catalog) {
    _search.clear();
    catalog.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final results = catalog.filteredServices;

    // Keep the text box in sync when filters are cleared elsewhere.
    if (catalog.query.isEmpty && _search.text.isNotEmpty) _search.clear();

    // Chip 0 is "All"; the others map to categories.
    final chips = [
      const ChipOption('All'),
      for (final c in catalog.categories)
        ChipOption(c.name, icon: CategoryStyle.of(c.iconKey).icon),
    ];
    final selectedIndex = 1 +
        catalog.categories.indexWhere((c) => c.id == catalog.selectedCategoryId);

    return AppPage(
      title: 'Explore',
      subtitle: 'Find the right professional for the job.',
      children: [
        SearchField(
          controller: _search,
          onChanged: catalog.setQuery,
          onClear: () {
            _search.clear();
            catalog.setQuery('');
          },
        ),
        const Gap(Space.sm),
        EdgeToEdge(
          builder: (context, padding) => ChoiceChipBar(
            options: chips,
            selectedIndex: selectedIndex,
            padding: padding,
            onSelected: (index) => catalog.selectCategory(
              index == 0 ? null : catalog.categories[index - 1].id,
            ),
          ),
        ),
        const Gap(Space.sm),
        Row(
          children: [
            Expanded(
              child: Text(
                catalog.isLoading
                    ? 'Loading services…'
                    : '${Formatters.plural(results.length, 'service')} found',
                style: AppText.caption,
              ),
            ),
            _SortButton(
              value: catalog.sort,
              onChanged: catalog.setSort,
            ),
          ],
        ),
        const Gap(Space.xs),
        if (catalog.isLoading)
          const SkeletonList(count: 4)
        else if (results.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No services found',
            message: catalog.error ?? 'Try another word or category.',
            actionLabel: catalog.hasFilters ? 'Clear filters' : null,
            onAction: () => _clearAll(catalog),
          )
        else
          for (final service in results)
            ServiceCard(
              service: service,
              onTap: () => context.push(AppRoutes.serviceDetails(service.id)),
            ),
      ],
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.value, required this.onChanged});

  final ServiceSort value;
  final ValueChanged<ServiceSort> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ServiceSort>(
      tooltip: 'Sort services',
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final option in ServiceSort.values)
          PopupMenuItem(value: option, child: Text(option.label)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm, horizontal: Space.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.primary),
            const Gap(Space.xxs),
            Text(
              'Sort',
              style: AppText.label.copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
