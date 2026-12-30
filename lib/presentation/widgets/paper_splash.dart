import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Show the Paper illustration once while the router starts underneath it.
class PaperLaunch extends StatefulWidget {
  const PaperLaunch({super.key, this.expand = false, required this.child});
  final bool expand;
  final Widget child;

  @override
  State<PaperLaunch> createState() => _PaperLaunchState();
}

class _PaperLaunchState extends State<PaperLaunch>
    with SingleTickerProviderStateMixin {
  static const _hold = Duration(seconds: 5);
  late final _expansion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 525),
  );
  Timer? _timer;
  bool _started = false;
  bool _fading = false;
  bool _finished = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.expand) {
      _holdIllustration();
    } else {
      _prepareArtwork();
    }
  }

  Future<void> _prepareArtwork() async {
    final binding = WidgetsBinding.instance;
    binding.deferFirstFrame();
    try {
      await precacheImage(PaperSplash.artwork, context);
    } finally {
      binding.allowFirstFrame();
      if (mounted) {
        if (MediaQuery.disableAnimationsOf(context)) {
          _holdIllustration();
        } else {
          _expansion.forward().then((_) => _holdIllustration());
        }
      }
    }
  }

  void _holdIllustration() {
    // Keep the full illustration on screen without ticking an idle animation.
    _timer = Timer(_hold, () {
      setState(() {
        if (MediaQuery.disableAnimationsOf(context)) {
          _finished = true;
        } else {
          _fading = true;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _expansion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = widget.expand && !MediaQuery.disableAnimationsOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: !_finished, child: widget.child),
        if (!_finished)
          AnimatedOpacity(
            opacity: _fading ? 0 : 1,
            duration: const Duration(milliseconds: 275),
            onEnd: () => setState(() => _finished = true),
            child: AnimatedBuilder(
              animation: _expansion,
              builder: (context, _) => PaperSplash(
                progress: animate
                    ? const Interval(
                        .07,
                        1,
                        curve: Curves.easeInOutCubic,
                      ).transform(_expansion.value)
                    : 1,
              ),
            ),
          ),
      ],
    );
  }
}

class PaperSplash extends StatelessWidget {
  const PaperSplash({super.key, this.progress = 1, this.transparent = false});
  static const artwork = AssetImage('assets/paper/berlin.webp');
  final double progress;
  final bool transparent;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: transparent
          ? Colors.transparent
          : Color.lerp(
              AppTheme.paper,
              dark ? AppTheme.ink : AppTheme.paper,
              progress,
            )!,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep the entire group visible on wide screens and within Android's
          // 192 dp circular launch mask on the first frame.
          final size = constraints.biggest;
          if (size.isEmpty) return const SizedBox.shrink();
          final diameter = math.min(188.0, size.shortestSide);
          final width = math.min(size.width, size.height * .75);
          final frame = Size.lerp(
            Size.square(diameter),
            Size(width, size.height),
            progress,
          )!;
          // Extend only the sky and buildings above the people on tall phones.
          // Lay out in source pixels so the nine-patch margins fit at any DPI.
          const sourceWidth = 941.0;
          const sourceHeight = 1672.0;
          final height = math.max(
            sourceHeight,
            sourceWidth * frame.height / frame.width,
          );
          return Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                diameter / 2 * (1 - progress),
              ),
              child: SizedBox.fromSize(
                size: frame,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      alignment: Alignment(0, -.05 + .3 * progress),
                      child: SizedBox(
                        width: sourceWidth,
                        height: height,
                        child: Image(
                          image: artwork,
                          fit: BoxFit.fill,
                          centerSlice: height > sourceHeight
                              ? const Rect.fromLTRB(0, 0, sourceWidth, 530)
                              : null,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    // Keep the lettering in the visible sky as the crop opens.
                    Align(
                      alignment: Alignment(
                        .38 * progress,
                        -.76 +
                            .1 * progress +
                            .14 *
                                (frame.height / frame.width - 1.4).clamp(
                                  0.0,
                                  1.0,
                                ),
                      ),
                      child: SizedBox(
                        width: frame.width * (.44 + .10 * progress),
                        child: const FittedBox(child: _SplashTitle()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SplashTitle extends StatelessWidget {
  const _SplashTitle();

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        text: 'Car ',
        children: [
          TextSpan(
            text: 'Coop',
            style: TextStyle(color: AppTheme.raspberry),
          ),
        ],
      ),
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontFamily: 'Fraunces',
        fontWeight: FontWeight.w900,
        fontSize: 64,
        height: 1.1,
        letterSpacing: -3,
        color: AppTheme.ink,
        decoration: TextDecoration.none,
        shadows: [
          Shadow(color: AppTheme.paper, offset: Offset(-2, -2)),
          Shadow(color: AppTheme.paper, offset: Offset(2, -2)),
          Shadow(color: AppTheme.paper, offset: Offset(-2, 2)),
          Shadow(color: AppTheme.paper, offset: Offset(2, 2)),
        ],
      ),
    );
  }
}
