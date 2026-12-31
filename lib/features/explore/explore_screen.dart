import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/nav_controller.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/destination.dart';
import '../../data/sources/destination_data.dart';
import 'widgets/destination_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';

  List<Destination> _filter(String category) => DestinationData.all.where((d) {
        final matchesCategory = category == 'All' || d.category == category;
        final q = _query.trim().toLowerCase();
        final matchesQuery =
            q.isEmpty || d.name.toLowerCase().contains(q) || d.location.toLowerCase().contains(q);
        return matchesCategory && matchesQuery;
      }).toList();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: NavController.exploreCategory,
      builder: (context, category, _) {
        final items = _filter(category);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                FadeSlideIn(child: Text(AppStrings.whereToNext, style: Theme.of(context).textTheme.headlineMedium)),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: AppStrings.search,
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: EdgeInsets.zero,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  index: 2,
                  child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DestinationData.categories.length,
                    separatorBuilder: (_,__) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final c = DestinationData.categories[i];
                      final selected = c == category;
                      return ChoiceChip(
                        label: Text(c),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppColors.navy,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        labelStyle: TextStyle(color: selected ? Colors.white : AppColors.navy),
                        onSelected: (_) => NavController.exploreCategory.value = c,
                      );
                    },
                  ),
                ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: items.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No results',
                          subtitle: 'Try a different search or category.',
                        )
                      : GridView.builder(
                          itemCount: items.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.82,
                          ),
                          itemBuilder: (_, i) => FadeSlideIn(
                            key: ValueKey(items[i].id),
                            index: i,
                            child: DestinationCard(
                            destination: items[i],
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.detail,
                              arguments: items[i],
                            ),
                          ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
