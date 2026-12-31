import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class RatingRow extends StatelessWidget {
  const RatingRow({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          final icon = rating >= i + 1
              ? Icons.star_rounded
              : rating > i
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded;
          return Icon(icon, size: size, color: AppColors.star);
        }),
        const SizedBox(width: 6),
        Text(
          rating.toString(),
          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
        ),
      ],
    );
  }
}
