import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/category_icons.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/nav_controller.dart';
import '../../core/state/profile_controller.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/user_avatar.dart';
import '../../core/widgets/section_header.dart';
import '../../data/sources/destination_data.dart';
import '../explore/widgets/destination_card.dart';
import 'widgets/destination_list_tile.dart';
import 'widgets/featured_carousel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topRated = DestinationData.topRated();
    final categories = DestinationData.categories.where((c) => c != 'All').toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 24),
        children: [
          // Header
          const FadeSlideIn(child: _HomeHeader()),
          const SizedBox(height: 18),

          // Search bar (opens Explore)
          FadeSlideIn(
            index: 1,
            child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TapScale(
              scale: 0.98,
              onTap: NavController.openExplore,
              child: Container(
                height: 52,
                padding: const EdgeInsets.only(left: 14, right: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.textGrey),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Search destinations', style: TextStyle(color: AppColors.textGrey)),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ),
          const SizedBox(height: 24),

          // Featured
          const SectionHeader(title: 'Featured'),
          const SizedBox(height: 12),
          FadeSlideIn(index: 2, child: FeaturedCarousel(destinations: topRated.take(4).toList())),
          const SizedBox(height: 24),

          // Categories
          const SectionHeader(title: 'Categories'),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: categories
                  .toList()
                  .asMap()
                  .entries
                  .map(
                    (e) => FadeSlideIn(
                      index: 3 + e.key,
                      child: TapScale(
                      onTap: () => NavController.openExplore(category: e.value),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(CategoryIcons.of(e.value), color: AppColors.navy),
                          ),
                          const SizedBox(height: 6),
                          Text(e.value, style: const TextStyle(fontSize: 12, color: AppColors.navy)),
                        ],
                      ),
                    ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),

          // Popular
          SectionHeader(
            title: 'Popular destinations',
            actionLabel: 'See all',
            onAction: NavController.openExplore,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: topRated.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => SizedBox(
                width: 165,
                child: DestinationCard(
                  destination: topRated[i],
                  onTap: () => Navigator.pushNamed(context, AppRoutes.detail, arguments: topRated[i]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Recommended
          const SectionHeader(title: 'Recommended for you'),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: topRated
                  .take(4)
                  .toList()
                  .asMap()
                  .entries
                  .map((e) => FadeSlideIn(
                        index: e.key,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DestinationListTile(
                            destination: e.value,
                            onTap: () => Navigator.pushNamed(context, AppRoutes.detail,
                                arguments: e.value),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileController.instance,
      builder: (context, _) {
        final user = ProfileController.instance.profile;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_greeting, ${user.firstName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text('Find your next stay', style: Theme.of(context).textTheme.headlineMedium),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => NavController.tabIndex.value = NavController.profile,
                child: UserAvatar(profile: user, radius: 22),
              ),
            ],
          ),
        );
      },
    );
  }
}
