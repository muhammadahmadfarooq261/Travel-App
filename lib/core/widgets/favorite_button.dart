import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../state/favorites_controller.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.destinationId,
    this.withBackground = false,
    this.size = 20,
    this.inactiveColor,
  });

  final String destinationId;
  final bool withBackground;
  final double size;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final controller = FavoritesController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isFav = controller.isFavorite(destinationId);
        final icon = AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.elasticOut,
          transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
          child: Icon(
            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(isFav),
            size: size,
            color: isFav
                ? AppColors.primary
                : (inactiveColor ?? (withBackground ? AppColors.navy : Colors.white)),
          ),
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => controller.toggle(destinationId),
          child: withBackground
              ? Container(
                  width: size + 20,
                  height: size + 20,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: icon,
                )
              : Padding(padding: const EdgeInsets.all(4), child: icon),
        );
      },
    );
  }
}
