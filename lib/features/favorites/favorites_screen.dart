import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/favorites_controller.dart';
import '../../core/state/nav_controller.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/empty_state.dart';
import '../explore/widgets/destination_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> _clearAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all favorites?'),
        content: const Text('All saved places will be removed from your list.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear all', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) FavoritesController.instance.clear();
  }

  @override
  Widget build(BuildContext context) {
    final controller = FavoritesController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.destinations;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              items.isEmpty ? 'Favorites' : 'Favorites (${items.length})',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            centerTitle: true,
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: () => _clearAll(context),
                  child: const Text('Clear all', style: TextStyle(color: AppColors.danger)),
                ),
            ],
          ),
          body: items.isEmpty
              ? EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: 'No favorites yet',
                  subtitle: 'Tap the heart on any destination to save it here.',
                  actionLabel: 'Explore destinations',
                  onAction: () {
                    Navigator.pop(context);
                    NavController.openExplore();
                  },
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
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
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.detail, arguments: items[i]),
                  ),
                  ),
                ),
        );
      },
    );
  }
}
