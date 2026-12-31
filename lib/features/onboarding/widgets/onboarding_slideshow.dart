import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../data/sources/destination_data.dart';

/// Auto-playing travel photo slideshow: cross-fade + slow "Ken Burns" zoom,
/// with the place name and page dots at the bottom.
class OnboardingSlideshow extends StatefulWidget {
  const OnboardingSlideshow({super.key, this.fallbackAsset = 'assets/Untitled.jpg'});

  /// Shown if a network photo can't load (offline).
  final String fallbackAsset;

  @override
  State<OnboardingSlideshow> createState() => _OnboardingSlideshowState();
}

class _OnboardingSlideshowState extends State<OnboardingSlideshow> {
  static const _interval = Duration(seconds: 4);

  late final List<({String url, String name})> _slides = DestinationData.all
      .take(6)
      .map((d) => (url: d.imageUrl, name: d.location))
      .toList();

  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  /// (Re)starts auto-play. Called again after the user swipes so the
  /// slideshow doesn't jump away right after a manual swipe.
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted || _slides.isEmpty || !_controller.hasClients) return;
      final next = (_index + 1) % _slides.length;
      _controller.animateToPage(
        next,
        duration: next == 0
            ? const Duration(milliseconds: 700)
            : const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  bool _warmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_warmed) return;
    _warmed = true;
    // Warm up the slideshow photos so the fade is smooth.
    for (final s in _slides) {
      AppNetworkImage.precache(context, s.url, width: 800);
    }
    // Other photos are downloaded a bit later, one by one, so they never
    // slow down the "Get Started" tap or the first screen.
    Future<void>(() async {
      for (final d in DestinationData.all) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (!mounted) return;
        await AppNetworkImage.precache(context, d.imageUrl, width: 450);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _fallback() => Image.asset(
        widget.fallbackAsset,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(color: AppColors.surface),
      );

  @override
  Widget build(BuildContext context) {
    if (_slides.isEmpty) return _fallback();
    final slide = _slides[_index];

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.surface),
        NotificationListener<ScrollStartNotification>(
          onNotification: (n) {
            // User started swiping: restart the auto-play countdown.
            if (n.dragDetails != null) _startTimer();
            return false;
          },
          child: PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _KenBurns(
              child: Image(
                image: AppNetworkImage.provider(_slides[i].url, 800),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              ),
            ),
          ),
        ),
        // Dark gradient so the caption is readable.
        const IgnorePointer(
          child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0x99000000)],
              stops: [0.55, 1],
            ),
          ),
        ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 38,
          child: IgnorePointer(
            child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
                    .animate(anim),
                child: child,
              ),
            ),
            child: Row(
              key: ValueKey(_index),
              children: [
                const Icon(Icons.location_on_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    slide.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _slides.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _index ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _index ? AppColors.primary : Colors.white70,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slow zoom + drift (restarts each time its page is built) on one photo.
class _KenBurns extends StatelessWidget {
  const _KenBurns({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 5500),
      curve: Curves.linear,
      builder: (context, t, child) => Transform.scale(
        scale: 1.0 + 0.14 * t,
        alignment: Alignment(0.3 * t, -0.2 * t),
        child: child,
      ),
      child: child,
    );
  }
}
