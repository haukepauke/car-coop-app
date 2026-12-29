import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/paper_icons.dart';

enum LaunchArt { postcard, fullIllustration }

/// Show the Paper illustration once while the router starts underneath it.
class PaperLaunch extends StatefulWidget {
  const PaperLaunch({super.key, this.launch, required this.child});
  final LaunchArt? launch;
  final Widget child;

  @override
  State<PaperLaunch> createState() => _PaperLaunchState();
}

class _PaperLaunchState extends State<PaperLaunch> with SingleTickerProviderStateMixin {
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
    if (widget.launch == null) {
      _holdPostcard();
    } else {
      _prepareArtwork();
    }
  }

  Future<void> _prepareArtwork() async {
    final binding = WidgetsBinding.instance;
    binding.deferFirstFrame();
    try {
      await Future.wait([
        precacheImage(_city, context),
        precacheImage(const AssetImage('assets/paper/pigeon-envelope.png'), context),
      ]);
    } finally {
      binding.allowFirstFrame();
      if (mounted) {
        if (MediaQuery.disableAnimationsOf(context)) {
          _holdPostcard();
        } else {
          _expansion.forward().then((_) => _holdPostcard());
        }
      }
    }
  }

  void _holdPostcard() {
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
    final animate = widget.launch != null && !MediaQuery.disableAnimationsOf(context);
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
                launch: widget.launch,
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

const _city = AssetImage('assets/paper/tuktuk-city.webp');

class PaperSplash extends StatelessWidget {
  const PaperSplash({super.key, this.launch, this.progress = 1, this.transparent = false});
  final LaunchArt? launch;
  final double progress;
  final bool transparent;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final miniature = launch == LaunchArt.postcard;
    return ColoredBox(
      color: transparent
          ? Colors.transparent
          : Color.lerp(AppTheme.paper, dark ? AppTheme.ink : AppTheme.paper, progress)!,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final padding = MediaQuery.paddingOf(context);
          final width = constraints.maxWidth - padding.horizontal - 24;
          final height = constraints.maxHeight - padding.vertical - 24;
          final end = math.min(1.0, math.min(width / 380, height / 394)).clamp(0.0, 1.0);
          // The native miniature centers the card, without the pigeon above it.
          final start = miniature ? .39 : 288 / 394;
          final scale = start + (end - start) * progress;
          return OverflowBox(
            minWidth: 380,
            maxWidth: 380,
            minHeight: 394,
            maxHeight: 394,
            child: Transform.translate(
              offset: Offset(
                (padding.left - padding.right) * progress / 2,
                (padding.top - padding.bottom) * progress / 2 -
                    (miniature ? 37 * start * (1 - progress) : 0),
              ),
              child: Transform.scale(
                scale: scale,
                child: _LaunchIllustration(
                  pigeonOpacity: miniature ? progress : 1,
                  darkProgress: dark ? progress : 0,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LaunchIllustration extends StatelessWidget {
  const _LaunchIllustration({required this.pigeonOpacity, required this.darkProgress});
  final double pigeonOpacity;
  final double darkProgress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: pigeonOpacity,
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _FlightPath(darkProgress > .5))),
                Positioned(left: 231, top: 0, child: PaperArt.pigeonEnvelope.image(96)),
              ],
            ),
          ),
        ),
        Positioned(
          top: 99,
          left: 13,
          right: 13,
          child: Transform.rotate(angle: -.045, child: _Postcard(darkProgress)),
        ),
      ],
    );
  }
}

class _Postcard extends StatelessWidget {
  const _Postcard(this.darkProgress);
  final double darkProgress;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.cream,
        border: Border.all(color: AppTheme.ink, width: 2.5),
        borderRadius: BorderRadius.circular(9),
        boxShadow: [
          BoxShadow(
            color: Color.lerp(AppTheme.teal, AppTheme.yellow, darkProgress)!,
            offset: const Offset(5, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: const Image(
                image: _city,
                width: 330,
                height: 165,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 8),
            const Text.rich(
              TextSpan(
                text: 'Car ',
                children: [
                  TextSpan(
                    text: 'Coop',
                    style: TextStyle(color: AppTheme.raspberry),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: 'Fraunces',
                decoration: TextDecoration.none,
                fontWeight: FontWeight.w900,
                fontSize: 61,
                letterSpacing: -3,
                height: 1.1,
                color: AppTheme.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlightPath extends CustomPainter {
  const _FlightPath(this.dark);
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = dark ? AppTheme.paper : AppTheme.ink
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final trail = Path()
      ..moveTo(30, 94)
      ..cubicTo(51, 42, 138, 35, 122, 67)
      ..cubicTo(107, 95, 74, 19, 170, 47)
      ..quadraticBezierTo(212, 60, 242, 48);
    final route = trail.computeMetrics().first;
    for (double d = 0; d < route.length; d += 10) {
      canvas.drawPath(route.extractPath(d, d + 4), pen);
    }
    pen
      ..style = PaintingStyle.fill
      ..color = dark ? AppTheme.yellow : AppTheme.raspberry;
    for (final (x, y, r) in [(56.0, 33.0, 10.0), (71.0, 19.0, 5.0), (339.0, 58.0, 9.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y - r)
          ..quadraticBezierTo(x + 1, y - 1, x + r, y)
          ..quadraticBezierTo(x + 1, y + 1, x, y + r)
          ..quadraticBezierTo(x - 1, y + 1, x - r, y)
          ..quadraticBezierTo(x - 1, y - 1, x, y - r)
          ..close(),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_FlightPath oldDelegate) => oldDelegate.dark != dark;
}
