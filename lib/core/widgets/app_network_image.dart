import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import 'animations.dart';

/// Network image tuned for speed:
///  * asks Unsplash for a small, compressed version (instead of the huge original),
///  * decodes it at the display size (less memory, faster paint),
///  * shares one [ImageProvider] per url+width so precaching really hits the cache,
///  * fades in smoothly with a pulsing placeholder while loading.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width = 600,
  });

  final String url;
  final BoxFit fit;

  /// Pixel width to request/decode. Use ~300 for small thumbnails, 600 for cards,
  /// 900 for full-width hero photos.
  final int width;

  /// Rewrites an Unsplash url to a small, compressed, auto-format version.
  static String sized(String url, int width) {
    if (!url.contains('images.unsplash.com')) return url;
    final base = url.split('?').first;
    return '$base?w=$width&q=70&auto=format&fit=crop';
  }

  /// Provider used for both display and [precache], so they share the cache entry.
  static ImageProvider provider(String url, int width) =>
      ResizeImage(NetworkImage(sized(url, width)), width: width);

  /// Downloads the photo in the background so it appears instantly later.
  static Future<void> precache(BuildContext context, String url, {int width = 600}) =>
      precacheImage(provider(url, width), context, onError: (_, __) {});

  @override
  Widget build(BuildContext context) {
    return Image(
      image: provider(url, width),
      fit: fit,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSync) {
        if (wasSync) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const Pulse(color: AppColors.surface),
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.surface,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, color: AppColors.textGrey),
        ),
      ),
    );
  }
}
