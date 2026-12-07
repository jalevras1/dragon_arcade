import 'package:flutter/material.dart';

/// A brief, skippable, 2D title reveal. This widget deliberately owns no
/// gameplay, audio, save data or navigation state: its parent decides when
/// to reveal the existing menu.
class CelestialOpeningSequence extends StatefulWidget {
  const CelestialOpeningSequence({
    super.key,
    required this.onFinished,
    this.backgroundAsset =
        'assets/images/branding/lunaryvell_eclipse_opening.webp',
    this.duration = const Duration(milliseconds: 2600),
    this.reduceMotion = false,
  });

  final VoidCallback onFinished;
  final String backgroundAsset;
  final Duration duration;
  final bool reduceMotion;

  @override
  State<CelestialOpeningSequence> createState() =>
      _CelestialOpeningSequenceState();
}

class _CelestialOpeningSequenceState extends State<CelestialOpeningSequence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _finished) return;
      if (widget.reduceMotion ||
          (MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
        _finish();
      } else {
        _reveal.forward();
      }
    });
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _reveal.stop();
    widget.onFinished();
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF060B20),
        child: Semantics(
          label: 'DRAGON LUNARYVELL opening',
          child: AnimatedBuilder(
            animation: _reveal,
            builder: (context, _) {
              final t = Curves.easeOutCubic.transform(_reveal.value);
              final emblemT =
                  ((_reveal.value - .04) / .55).clamp(0.0, 1.0).toDouble();
              final emblemOpacity = Curves.easeOut.transform(emblemT);
              final titleT =
                  ((_reveal.value - .18) / .52).clamp(0.0, 1.0).toDouble();
              final titleOpacity = Curves.easeInOut.transform(titleT);
              final emblemSize =
                  (MediaQuery.sizeOf(context).height * .24)
                      .clamp(90.0, 166.0).toDouble();
              return Stack(fit: StackFit.expand, children: [
                ExcludeSemantics(
                  child: Transform.scale(
                    scale: 1.045 - .045 * t,
                    child: Image.asset(
                      widget.backgroundAsset,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (context, error, stackTrace) =>
                          const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF142B5A), Color(0xFF030817)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [.0, .42, 1],
                      colors: [
                        Color(0x24030816),
                        Color(0x4B030817),
                        Color(0xBD030817),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                            // The existing 2D dragon crest reveals before the
                            // wordmark. This is a logo, not a seventh dragon.
                            Opacity(
                              opacity: emblemOpacity,
                              child: Transform.scale(
                                scale: .87 + .13 * emblemT,
                                child: Image.asset(
                                  'assets/images/branding/lunaryvell_emblem.png',
                                  width: emblemSize,
                                  height: emblemSize,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) =>
                                      SizedBox(height: emblemSize),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Transform.translate(
                              offset: Offset(0, 26 * (1 - titleOpacity)),
                              child: Opacity(
                                opacity: titleOpacity,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                            const Text('DRAGON',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFFFE1A4),
                                  fontSize: 31,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 6.5,
                                  shadows: [Shadow(
                                    blurRadius: 22,
                                    color: Color(0xFF02081A),
                                  )],
                                )),
                            const SizedBox(height: 3),
                            const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('LUNARYVELL',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFF4F8FF),
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 3.2,
                                    shadows: [Shadow(
                                      blurRadius: 22,
                                      color: Color(0xFF02081A),
                                    )],
                                  )),
                            ),
                            const SizedBox(height: 13),
                            const Text('RISE ABOVE THE ECLIPSE',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFBDEAFF),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.3,
                                )),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 12,
                  child: SafeArea(
                    child: TextButton(
                      key: const ValueKey('opening_skip_button'),
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE8E5DF),
                        backgroundColor: const Color(0x99111E3D),
                        minimumSize: const Size(70, 44),
                      ),
                      child: const Text('SKIP',
                          style: TextStyle(
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w800,
                          )),
                    ),
                  ),
                ),
              ]);
            },
          ),
        ),
      );
}
