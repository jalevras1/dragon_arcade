import 'dart:async' show Timer, unawaited;
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'celestial_opening_sequence.dart';
import 'campaign_progress_ribbon.dart';
import 'moonlight_atelier.dart';

import '../game/dragon_lunaryvell_game.dart';
import '../game/dragon_profile.dart';
import '../game/campaign_story.dart';
import '../game/run47_cinematic_story.dart';
import '../game/run47_audio.dart';
import '../game/rewarded_ads.dart';

const _navy = Color(0xFF050817);
const _blue = Color(0xFF65D9FF);
const _gold = Color(0xFFFFD77A);
const _emblem = 'assets/images/branding/lunaryvell_emblem.png';
const _homeArt = 'assets/images/run38/backgrounds/home_moon_gate.png';
const _enableTestTools = bool.fromEnvironment('DL_DEV_TOOLS', defaultValue: false);
const _developerBuildLabel = String.fromEnvironment('DL_TEST_BUILD',
    defaultValue: 'DEVELOPER TEST BUILD');

class DragonShell extends StatefulWidget {
  const DragonShell({super.key});

  @override
  State<DragonShell> createState() => _DragonShellState();
}

class _DragonShellState extends State<DragonShell> {
  DragonProfile _selected = DragonProfile.astralis;
  bool _playing = false;
  bool _campaign = false;
  int _session = 0;
  bool _opening = true;

  void _beginArcade() => setState(() {
    _campaign = false;
    _session++;
    _playing = true;
    Run47Audio.instance.start();
  });

  Future<void> _beginCampaign() async {
    Run47Audio.instance.start();
    final start = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: _navy,
        insetPadding: EdgeInsets.zero,
        child: SizedBox(
          width: MediaQuery.sizeOf(ctx).width,
          height: MediaQuery.sizeOf(ctx).height,
          child: _CinematicStoryScene(
          key: const ValueKey('run47_prologue'),
          beats: Run47Story.openingSequence,
          onComplete: () => Navigator.pop(ctx, true),
          onExit: () => Navigator.pop(ctx, false),
          ),
        ),
      ),
    );
    if (start == true && mounted) {
      Run47Audio.instance.stopNarration();
      Run47Audio.instance.start();
      setState(() { _campaign = true; _session++; _playing = true; });
    }
  }

  void _returnToMenu() {
    setState(() => _playing = false);
    // The outgoing GameScreen stops its sounds on dispose. Restart the quiet
    // title theme after that frame without keeping any gameplay cue alive.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Run47Audio.instance.start();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: _opening && !_playing
              ? CelestialOpeningSequence(
                  onFinished: () {
                    if (mounted) setState(() => _opening = false);
                  },
                )
              : _playing
              ? _GameScreen(
                  key: ValueKey(_session),
                  dragon: _selected,
                  campaignMode: _campaign,
                  onMenu: _returnToMenu,
                  onArcade: _beginArcade,
                  onCampaign: _beginCampaign,
                  onDragonChanged: (dragon) => _selected = dragon,
                )
              : _TitleScreen(
                  selected: _selected,
                  onPlay: _beginArcade,
                  onCampaign: _beginCampaign,
                  onChoose: () => _chooseDragon(
                    context,
                    selected: _selected,
                    onChoose: (dragon) => setState(() => _selected = dragon),
                  ),
                ),
        ),
      );
}

class _TitleScreen extends StatelessWidget {
  const _TitleScreen({
    required this.selected,
    required this.onPlay,
    required this.onCampaign,
    required this.onChoose,
  });

  final DragonProfile selected;
  final VoidCallback onPlay;
  final VoidCallback onCampaign;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) => _PremiumTitleBackdrop(
        child: LayoutBuilder(
          builder: (context, size) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _Emblem(size: math.min(size.maxHeight * .3, 218.0)),
                    const Column(
                      children: [
                        Text('DRAGON',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _gold, fontSize: 31,
                                fontWeight: FontWeight.w900, letterSpacing: 7,
                                shadows: [Shadow(color: Color(0xFF030713),
                                    blurRadius: 14, offset: Offset(0, 3))])),
                        Text('LUNARYVELL',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white, fontSize: 28,
                                fontWeight: FontWeight.w800, letterSpacing: 2,
                                shadows: [Shadow(color: Color(0xFF030713),
                                    blurRadius: 14, offset: Offset(0, 3))])),
                        SizedBox(height: 8),
                        Text('RISE ABOVE THE ECLIPSE',
                            style: TextStyle(
                                color: _blue, fontSize: 10,
                                letterSpacing: 2.5,
                                shadows: [Shadow(color: Color(0xFF030713),
                                    blurRadius: 10)])),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 350),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _CelestialMenuButton(
                            label: 'BEGIN FLIGHT',
                            icon: Icons.play_arrow_rounded,
                            tone: _MenuTone.royal,
                            height: 56,
                            onPressed: onPlay,
                          ),
                          const SizedBox(height: 10),
                          _CelestialMenuButton(
                            label: 'CAMPAIGN  ·  STORY MODE',
                            icon: Icons.menu_book_outlined,
                            tone: _MenuTone.moon,
                            height: 54,
                            onPressed: onCampaign,
                          ),
                          const SizedBox(height: 12),
                          _CelestialMenuButton(
                            label: 'DRAGON: ${selected.name}',
                            icon: Icons.auto_awesome,
                            tone: _MenuTone.azure,
                            height: 52,
                            onPressed: onChoose,
                          ),
                          const SizedBox(height: 10),
                          _CelestialMenuButton(
                            label: 'HOW TO PLAY',
                            icon: Icons.help_outline,
                            tone: _MenuTone.quiet,
                            height: 48,
                            onPressed: () => _info(context, 'HOW TO PLAY',
                                'Drag on the battlefield to fly. Your dragon '
                                'fires automatically. Dodge attacks and survive '
                                'each wave. Tap your special ability to use its '
                                'power. You can also switch dragons mid-flight.'),
                          ),
                          _CelestialMenuLink(
                            onPressed: () => _info(context, 'ABOUT THE GAME',
                                'DRAGON LUNARYVELL is an original 2D dragon '
                                'arcade adventure featuring six playable dragons. '
                                'Created for portrait touch-screen play.'),
                            label: 'ABOUT THE GAME',
                          ),
                          _CelestialMenuLink(
                            onPressed: () => _info(context, 'PRIVACY',
                                'This game does not require an account. Optional '
                                'rewarded ads, when enabled, use Google Mobile Ads '
                                'and may process device identifiers, ad interactions '
                                'and diagnostic data. Ads are voluntary. Use Ad '
                                'Privacy Options to review available choices. '
                                'See the public privacy policy in the Play listing.'),
                            label: 'PRIVACY',
                          ),
                          if (RewardedAds.instance.enabled)
                            _CelestialMenuLink(
                              onPressed: () => RewardedAds.instance.privacyOptions(),
                              label: 'AD PRIVACY OPTIONS',
                            ),
                          if (_enableTestTools)
                            _CelestialMenuLink(
                              onPressed: () => showModalBottomSheet<void>(
                                context: context, isScrollControlled: true,
                                backgroundColor: _navy,
                                builder: (_) => MoonlightAtelier(dragon: selected),
                              ),
                              label: 'ATELIER · COSMETIC PREVIEW',
                            ),
                          if (_enableTestTools)
                            _CelestialMenuButton(
                              label: 'DEV · QUICK TESTS',
                              icon: Icons.science_outlined,
                              tone: _MenuTone.quiet,
                              height: 44,
                              onPressed: () => _titleDeveloperPanel(
                                context, onPlay: onPlay),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// Portrait cinematic presentation with high-contrast captions for silent
/// play, optional phone/browser narration and an always-visible skip route.
class _CinematicStoryScene extends StatefulWidget {
  const _CinematicStoryScene({super.key, required this.beats,
      required this.onComplete, required this.onExit,
      this.wave = 1, this.completed = false});
  final List<StoryBeat> beats;
  final VoidCallback onComplete, onExit;
  final int wave;
  final bool completed;

  @override
  State<_CinematicStoryScene> createState() => _CinematicStorySceneState();
}

class _CinematicStorySceneState extends State<_CinematicStoryScene> {
  int _index = 0;
  int _visible = 0;
  bool _narrate = true;
  bool _wordTimingActive = false;
  DateTime _lastBoundaryAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _typewriter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _beginBeat();
    });
  }

  void _beginBeat() {
    _typewriter?.cancel();
    Run47Audio.instance.stopNarration();
    if (widget.beats.isEmpty) return;
    _wordTimingActive = false;
    setState(() => _visible = 0);
    final line = widget.beats[_index].line;
    // Faster captions keep a cinematic pace on phones; NEXT still reveals
    // the complete line immediately and narration remains optional.
    _typewriter = Timer.periodic(const Duration(milliseconds: 32), (timer) {
      if (!mounted) { timer.cancel(); return; }
      if (_visible >= line.length) { timer.cancel(); return; }
      if (_wordTimingActive && DateTime.now()
          .difference(_lastBoundaryAt).inMilliseconds < 350) {
        return;
      }
      setState(() => _visible = math.min(line.length, _visible + 1));
    });
    if (_narrate) {
      Run47Audio.instance.speak(line,
        speaker: widget.beats[_index].speaker,
        emotion: widget.beats[_index].emotion,
        onBoundary: (position) {
          if (!mounted || _index >= widget.beats.length) return;
          _wordTimingActive = true;
          _lastBoundaryAt = DateTime.now();
          final start = position.clamp(0, line.length).toInt();
          final space = line.indexOf(' ', start);
          final to = space < 0 ? line.length : space;
          if (to > _visible) setState(() => _visible = to);
        },
        onFinished: () {
          if (mounted && _index < widget.beats.length &&
              widget.beats[_index].line == line) {
            setState(() => _visible = line.length);
          }
        });
    }
  }

  void _advance() {
    if (widget.beats.isEmpty) { _finish(); return; }
    if (_visible < widget.beats[_index].line.length) {
      setState(() => _visible = widget.beats[_index].line.length);
      _typewriter?.cancel();
      return;
    }
    if (_index == widget.beats.length - 1) { _finish(); return; }
    setState(() => _index++);
    _beginBeat();
  }

  void _finish() {
    _typewriter?.cancel();
    Run47Audio.instance.stopNarration();
    widget.onComplete();
  }

  void _exit() {
    _typewriter?.cancel();
    Run47Audio.instance.stopNarration();
    widget.onExit();
  }

  @override
  void dispose() {
    _typewriter?.cancel();
    Run47Audio.instance.stopNarration();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.beats.isEmpty) {
      return Center(child: FilledButton(
          onPressed: _finish, child: const Text('CONTINUE THE JOURNEY')));
    }
    final beat = widget.beats[_index];
    final glow = beat.emotion == 'threat'
        ? const Color(0xFFFFA09D)
        : beat.emotion == 'warning'
            ? const Color(0xFFCCB0FF) : _gold;
    return Material(
      color: _navy,
      child: Stack(fit: StackFit.expand, children: [
        // One gentle 12-second illustrated camera move per painting. No
        // perpetual ticker, costly image filters or 3D effect; the movement
        // settles so widget tests and older phones remain responsive.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 720),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(beat.art),
            duration: const Duration(seconds: 12),
            tween: Tween<double>(begin: 0, end: 1),
            curve: Curves.easeInOutSine,
            builder: (context, progress, child) => Transform.translate(
              offset: Offset(-7 * progress, -11 * progress),
              child: Transform.scale(
                scale: 1.045 + progress * .035, child: child)),
            child: Image.asset(beat.art, fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, __, ___) => const _NightBackdrop(
                child: SizedBox.expand())),
          ),
        ),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xA0050B1E), Color(0x00101223),
            Color(0x66060816), Color(0xF5060919)],
          stops: [0, .32, .62, 1],
        ))),
        // Gentle painted vignette keeps captions readable without hiding
        // the illustrated sky or replacing 2D artwork with 3D graphics.
        const DecoratedBox(decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -.25),
            radius: 1.24,
            colors: [Color(0x00132242), Color(0x7D060A17)],
            stops: [.48, 1],
          ),
        )),
        SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 12, 15, 18),
          child: Column(children: [
            Row(children: [
              IconButton.outlined(onPressed: _exit,
                  style: IconButton.styleFrom(
                    foregroundColor: glow,
                    backgroundColor: const Color(0xD4081123),
                    side: BorderSide(color: glow.withValues(alpha: .55))),
                  tooltip: 'Leave story', icon: const Icon(Icons.close)),
              const SizedBox(width: 9),
              Expanded(child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: const LinearGradient(
                    colors: [Color(0xD2162844), Color(0xED081127),
                      Color(0xD51C213A)]),
                  border: Border.all(color: glow.withValues(alpha: .65)),
                  boxShadow: [BoxShadow(
                    color: glow.withValues(alpha: .10),
                    blurRadius: 13, spreadRadius: 1)],
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('DRAGON LUNARYVELL',
                      maxLines: 1, textAlign: TextAlign.center,
                      style: TextStyle(color: glow, fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6)),
                  const SizedBox(height: 2),
                  const Text('THE ECLIPSE WAR',
                      maxLines: 1, textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFDDE6F5),
                          fontSize: 8, fontWeight: FontWeight.w600,
                          letterSpacing: 2.2)),
                ]))),
              IconButton.outlined(
                  tooltip: _narrate ? 'Voice narration off' : 'Voice narration on',
                  onPressed: () {
                    setState(() => _narrate = !_narrate);
                    if (_narrate) { _beginBeat(); }
                    else { Run47Audio.instance.stopNarration(); }
                  },
                  style: IconButton.styleFrom(
                    foregroundColor: glow,
                    backgroundColor: const Color(0xD4081123),
                    side: BorderSide(color: glow.withValues(alpha: .55))),
                  icon: Icon(_narrate ? Icons.record_voice_over
                      : Icons.voice_over_off)),
              IconButton.outlined(
                  tooltip: 'Replay this narrated line',
                  onPressed: _beginBeat,
                  style: IconButton.styleFrom(
                    foregroundColor: glow,
                    backgroundColor: const Color(0xD4081123),
                    side: BorderSide(color: glow.withValues(alpha: .55))),
                  icon: const Icon(Icons.replay, size: 19)),
            ]),
            if (MediaQuery.sizeOf(context).height >= 520) ...[
              const SizedBox(height: 8),
              CampaignProgressRibbon(progress: CampaignProgress(widget.wave,
                  completed: widget.completed)),
            ],
            // Strong, brief title. Gameplay begins from the existing skip
            // route; no unskippable lore or extra loading screen.
            if (beat.heading.startsWith('PROLOGUE'))
              const Padding(
                padding: EdgeInsets.only(top: 17),
                child: Text('THE FALLING CITADELS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFFFE3A1),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.05,
                        shadows: [Shadow(
                            blurRadius: 19,
                            color: Color(0xFF070C1B))])),
              ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(23),
                gradient: LinearGradient(colors: [
                  glow.withValues(alpha: .75),
                  const Color(0xFFFBE4B0),
                  glow.withValues(alpha: .48),
                ]),
                boxShadow: [
                  BoxShadow(color: const Color(0xD0000211),
                      blurRadius: 32, offset: const Offset(0, 12)),
                  BoxShadow(color: glow.withValues(alpha: .16),
                      blurRadius: 21, spreadRadius: 2),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 17, 18, 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [Color(0xF91C2A48), Color(0xFA0A1430),
                      Color(0xFC0D0F25)]),
                  border: Border.all(color: const Color(0x557B9BBB),
                      width: .8),
                ),
                child: Stack(children: [
                  Positioned.fill(child: IgnorePointer(
                    child: CustomPaint(painter:
                        _StoryFiligreePainter(accent: glow)))),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Icon(Icons.diamond_outlined, size: 18, color: glow),
                    const SizedBox(width: 8),
                    Expanded(child: Text(beat.heading,
                        maxLines: 2, style: TextStyle(color: glow,
                            fontSize: 10.5, fontWeight: FontWeight.w900,
                            letterSpacing: 1.55))),
                    Text('${_index + 1} / ${widget.beats.length}',
                        style: const TextStyle(color: Color(0xFFD7C7A5),
                            fontSize: 10, fontWeight: FontWeight.w700,
                            letterSpacing: 1.1)),
                  ]),
                  Container(height: 1, margin: const EdgeInsets.only(
                      top: 10, bottom: 11),
                    decoration: BoxDecoration(gradient: LinearGradient(
                      colors: [glow.withValues(alpha: .8),
                        glow.withValues(alpha: .12),
                        const Color(0x009EAFC7)]))),
                  Align(alignment: Alignment.centerLeft, child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(colors: [
                        glow.withValues(alpha: .22),
                        const Color(0x60182745)]),
                      border: Border.all(
                        color: glow.withValues(alpha: .48))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.auto_awesome, size: 13, color: glow),
                      const SizedBox(width: 7),
                      Flexible(child: Text(beat.speaker.toUpperCase(),
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFFFFE5B8),
                          fontSize: 12.5, fontWeight: FontWeight.w900,
                          letterSpacing: 1.65))),
                    ]),
                  )),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 87),
                    child: Align(alignment: Alignment.topLeft,
                      child: Text(beat.line.substring(0, _visible),
                          style: const TextStyle(fontSize: 15.5,
                              fontWeight: FontWeight.w500, height: 1.45,
                              color: Color(0xFFF7F5EE),
                              shadows: [Shadow(blurRadius: 5,
                                color: Color(0x99030A17))]))),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: beat.line.isEmpty ? 1
                          : _visible / beat.line.length,
                      minHeight: 3,
                      backgroundColor: const Color(0x70525E7F),
                      valueColor: AlwaysStoppedAnimation<Color>(glow),
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(children: [
                    Expanded(child: OutlinedButton.icon(
                      onPressed: _finish,
                      icon: const Icon(Icons.fast_forward, size: 15),
                      label: const Text('SKIP SCENE'),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE1D7C5),
                          side: BorderSide(color: glow.withValues(alpha: .38)),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: .5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13))))),
                    const SizedBox(width: 8),
                    Expanded(child: FilledButton.icon(
                      onPressed: () {
                        Run47Audio.instance.start();
                        _advance();
                      },
                      icon: const Icon(Icons.arrow_forward, size: 17),
                      label: Text(_index == widget.beats.length - 1
                          ? (widget.completed ? 'RETURN HOME' : 'TAKE FLIGHT')
                          : 'NEXT'),
                      style: FilledButton.styleFrom(
                        foregroundColor: const Color(0xFF1B1630),
                        backgroundColor: _gold,
                        elevation: 5,
                        shadowColor: glow.withValues(alpha: .5),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: .6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13))))),
                  ]),
                ])]),
              ),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.beats.length, (index) =>
                AnimatedContainer(
                  duration: const Duration(milliseconds: 330),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 3.5,
                  width: _index == index ? 25 : 7,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: index <= _index
                        ? glow.withValues(alpha: .9)
                        : const Color(0xFF4D5874)),
                ))),
            const SizedBox(height: 7),
            Text(_narrate && Run47Audio.instance.voiceAvailable
                ? 'Voice + live captions  ·  tap replay if silent'
                : 'Captioned story  ·  narration optional',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFC2BDCE),
                    fontSize: 10, letterSpacing: .4)),
          ]),
        )),
      ]),
    );
  }
}

/// Thin 2D gilt cornerwork that frames the painted scene without obscuring
/// text or requiring additional image loads, shaders or 3D artwork.
class _StoryFiligreePainter extends CustomPainter {
  const _StoryFiligreePainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 60 || size.height < 80) return;
    final stroke = Paint()
      ..color = accent.withValues(alpha: .30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .85
      ..strokeCap = StrokeCap.round;
    final glint = Paint()
      ..color = accent.withValues(alpha: .48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .75;

    void corner(double x, double y, double dx, double dy) {
      final trace = Path()
        ..moveTo(x + dx * 23, y)
        ..lineTo(x + dx * 6, y)
        ..quadraticBezierTo(x, y, x, y + dy * 6)
        ..lineTo(x, y + dy * 25);
      canvas.drawPath(trace, stroke);
      final diamond = Path()
        ..moveTo(x + dx * 10, y + dy * 11)
        ..lineTo(x + dx * 13, y + dy * 14)
        ..lineTo(x + dx * 10, y + dy * 17)
        ..lineTo(x + dx * 7, y + dy * 14)
        ..close();
      canvas.drawPath(diamond, glint);
    }

    corner(5, 5, 1, 1);
    corner(size.width - 5, 5, -1, 1);
    corner(5, size.height - 5, 1, -1);
    corner(size.width - 5, size.height - 5, -1, -1);
  }

  @override
  bool shouldRepaint(covariant _StoryFiligreePainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _GameScreen extends StatefulWidget {
  const _GameScreen({
    super.key,
    required this.dragon,
    required this.campaignMode,
    required this.onMenu,
    required this.onArcade,
    required this.onCampaign,
    required this.onDragonChanged,
  });
  final DragonProfile dragon;
  final bool campaignMode;
  final VoidCallback onMenu;
  final VoidCallback onArcade;
  final VoidCallback onCampaign;
  final ValueChanged<DragonProfile> onDragonChanged;

  @override
  State<_GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<_GameScreen> with WidgetsBindingObserver {
  late final DragonLunaryvellGame _game;
  bool _adBusy = false;

  Future<void> _watchRelicAd() async {
    if (_adBusy || !_game.canOfferRewardedRelic) return;
    setState(() => _adBusy = true);
    Run47Audio.instance.stop();
    final earned = await RewardedAds.instance.watch();
    if (!mounted) return;
    final granted = earned && _game.grantVerifiedRewardedRelic();
    setState(() => _adBusy = false);
    Run47Audio.instance.start();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No relic awarded. You can continue playing.')));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _game = DragonLunaryvellGame(
      dragon: widget.dragon, campaignMode: widget.campaignMode);
    Run47Audio.instance.start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _game.pauseForInterruption();
      Run47Audio.instance.stop();
    } else if (!_adBusy) {
      Run47Audio.instance.start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Run47Audio.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (e) {
              Run47Audio.instance.start();
              _game.setTouchTarget(e.localPosition);
            },
            onPanUpdate: (e) => _game.setTouchTarget(e.localPosition),
            onPanEnd: (_) => _game.releaseTouch(),
            onPanCancel: _game.releaseTouch,
            child: GameWidget<DragonLunaryvellGame>(
              game: _game,
              loadingBuilder: (context) => const _LoadingScreen(),
              errorBuilder: (context, error) => _NightBackdrop(
                child: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error_outline, size: 44, color: _gold),
                    const SizedBox(height: 10),
                    const Text('FLIGHT COULD NOT LOAD'),
                    const SizedBox(height: 12),
                    Text(error.toString(), textAlign: TextAlign.center,
                        maxLines: 5, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 15),
                    FilledButton(onPressed: widget.onMenu,
                        child: const Text('RETURN TO TITLE')),
                  ]),
                )),
              ),
            ),
          ),
          Positioned(
            left: 8, right: 8, top: 8,
            child: ValueListenableBuilder<DragonHudState>(
              valueListenable: _game.hud,
              builder: (context, state, _) => Row(children: [
                Expanded(child: _HudPill(
                    state.perfectBonus > 0 ? '+${state.perfectBonus}' :
                    state.comboMultiplier > 1 ? '×${state.comboMultiplier}' : 'SCORE',
                    '${state.score}', highlighted: state.perfectBonus > 0 ||
                        state.comboMultiplier > 1)),
                const SizedBox(width: 5),
                Expanded(child: _HudPill(
                    state.campaignMode ? 'STORY' : 'WAVE',
                    state.campaignMode
                        ? '${(state.wave - 1) ~/ 5 + 1} · ${state.wave}'
                        : '${state.wave}')),
                const SizedBox(width: 5),
                Expanded(child: _HudPill('HULL', '${state.health}')),
                const SizedBox(width: 5),
                IconButton(
                  tooltip: 'Select dragon: ${state.dragonName}',
                  icon: const Icon(Icons.auto_awesome, color: _gold, size: 20),
                  constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0x99121E37),
                    side: const BorderSide(color: Color(0x88DCC689)),
                  ),
                  onPressed: () => _chooseDragon(
                    context,
                    selected: _game.dragon,
                    onChoose: (dragon) {
                      widget.onDragonChanged(dragon);
                      unawaited(_game.selectDragon(dragon));
                    },
                  ),
                ),
                IconButton(
                  tooltip: Run47Audio.instance.muted
                      ? 'Unmute music and magic' : 'Mute music and magic',
                  icon: Icon(Run47Audio.instance.muted
                      ? Icons.volume_off_outlined : Icons.volume_up_outlined,
                      color: _gold, size: 19),
                  constraints: const BoxConstraints.tightFor(width: 36, height: 38),
                  padding: EdgeInsets.zero,
                  onPressed: () => setState(Run47Audio.instance.toggleMute),
                ),
              ]),
            ),
          ),
          Positioned(
            bottom: 14, left: 10,
            child: ValueListenableBuilder<DragonHudState>(
              valueListenable: _game.hud,
              builder: (context, state, _) => Row(children: [
                IconButton.filledTonal(
                  tooltip: state.paused ? 'Resume' : 'Pause',
                  icon: Icon(state.paused ? Icons.play_arrow : Icons.pause),
                  onPressed: _adBusy ? null : _game.togglePause,
                ),
                const SizedBox(width: 5),
                IconButton.filledTonal(
                  tooltip: 'Return to title',
                  icon: const Icon(Icons.home_outlined),
                  onPressed: _adBusy ? null : widget.onMenu,
                ),
              ]),
            ),
          ),
          Positioned(
            bottom: 72, left: 10,
            child: ValueListenableBuilder<DragonHudState>(
              valueListenable: _game.hud,
              builder: (context, state, _) => Wrap(spacing: 5, children: [
                if (state.hasteRemaining > 0)
                  const _BoostChip(Icons.speed, 'HASTE', _blue),
                if (state.critRemaining > 0)
                  const _BoostChip(Icons.auto_awesome, 'CRITICAL', _gold),
                if (state.shields > 0)
                  _BoostChip(Icons.shield_outlined,
                      'SHIELD ×${state.shields}', const Color(0xFF93B5FF)),
                if (state.trinityRemaining > 0)
                  const _BoostChip(Icons.call_split, 'TRINITY', Color(0xFFD3A5FF)),
                if (state.phoenixRemaining > 0)
                  const _BoostChip(Icons.local_fire_department, 'PHOENIX', Color(0xFFFFB46B)),
                if (state.arcRemaining > 0)
                  const _BoostChip(Icons.bolt, 'CHAIN', Color(0xFF8EEFFF)),
                if (state.piercerRemaining > 0)
                  const _BoostChip(Icons.auto_fix_high, 'PIERCE', Color(0xFFFFDE9A)),
                if (state.veilRemaining > 0)
                  const _BoostChip(Icons.hourglass_bottom, 'TIME VEIL', Color(0xFFC4B5FF)),
                if (state.magnetRemaining > 0)
                  const _BoostChip(Icons.attractions, 'MAGNET', Color(0xFFFFE4A6)),
              ]),
            ),
          ),
          Positioned(
            bottom: 14, right: 8,
            child: ValueListenableBuilder<DragonHudState>(
              valueListenable: _game.hud,
              builder: (context, state, _) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Boss name and phase are in the top raid ribbon. A second
                  // BOSS INBOUND label during combat was misleading clutter.
                  // The flight tutorial also gets out of the way by wave 5.
                  if (!state.bossActive && state.wave <= 3) ...[
                    Text('DRAG TO FLY  ·  AUTO-FIRE',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: .7), fontSize: 10)),
                    const SizedBox(height: 6),
                  ],
                  _SpecialAbilityButton(
                    dragon: _game.dragon,
                    state: state,
                    onPressed: _game.activateSpecial,
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: ValueListenableBuilder<DragonHudState>(
              valueListenable: _game.hud,
              builder: (context, state, _) => state.health <= 0
                  ? Center(child: FilledButton.icon(
                      onPressed: _game.restartGame,
                      icon: const Icon(Icons.replay),
                      label: const Text('FLY AGAIN')))
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: ValueListenableBuilder<DragonHudState>(
              valueListenable: _game.hud,
              builder: (context, state, _) {
                if (!state.campaignIntermission && !state.campaignComplete) {
                  return const SizedBox.shrink();
                }
                return _CinematicStoryScene(
                  key: ValueKey('run47_${state.wave}_${state.campaignComplete}'),
                  wave: state.wave, completed: state.campaignComplete,
                  beats: Run47Story.forWave(state.wave,
                      completed: state.campaignComplete),
                  onComplete: state.campaignComplete
                      ? widget.onMenu : _game.continueCampaign,
                  onExit: widget.onMenu,
                );
              },
            ),
          ),
          if (RewardedAds.instance.enabled)
            Positioned(
              left: 20, right: 20, top: 118,
              child: ValueListenableBuilder<DragonHudState>(
                valueListenable: _game.hud,
                builder: (context, state, _) =>
                    _game.canOfferRewardedRelic || _adBusy
                    ? Center(child: OutlinedButton.icon(
                        onPressed: _adBusy ? null : _watchRelicAd,
                        icon: const Icon(Icons.play_circle_outline),
                        label: Text(_adBusy ? 'PREPARING VIDEO' :
                            'WATCH AD · 5s WIND DANCE'),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: _gold,
                            backgroundColor: _navy)))
                    : const SizedBox.shrink(),
              ),
            ),
          // Last in the Stack: accessible during pause, defeat, chapter
          // transitions and normal play. Debug-only, never on release builds.
          if (_enableTestTools)
            Positioned(
              right: 8, top: 52,
              child: Tooltip(
                message: 'Developer test controls',
                child: OutlinedButton.icon(
                onPressed: () => _developerPanel(context, _game,
                    onMenu: widget.onMenu,
                    onArcade: widget.onArcade,
                    onCampaign: widget.onCampaign,
                    onChoose: () => _chooseDragon(
                      context,
                      selected: _game.dragon,
                      onChoose: (dragon) {
                        widget.onDragonChanged(dragon);
                        unawaited(_game.selectDragon(dragon));
                      },
                    )),
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('DEV'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _gold,
                  backgroundColor: const Color(0xDD101A34),
                  side: const BorderSide(color: Color(0xFF9DC7D9)),
                  fixedSize: const Size(84, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  textStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800),
                ),
                ),
              ),
            ),
        ],
      );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) => const _NightBackdrop(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Emblem(size: 168),
              SizedBox(height: 12),
              Text('DRAGON LUNARYVELL',
                  style: TextStyle(color: _gold, fontSize: 17,
                      fontWeight: FontWeight.w800, letterSpacing: 1.8)),
              SizedBox(height: 24),
              CircularProgressIndicator(color: _blue),
              SizedBox(height: 16),
              Text('SUMMONING THE SKIES…',
                  style: TextStyle(color: Colors.white70,
                      fontSize: 11, letterSpacing: 1.5)),
            ],
          ),
        ),
      );
}

class _Emblem extends StatelessWidget {
  const _Emblem({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Image.asset(
        _emblem,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) => SizedBox(
          width: size,
          height: size,
          child: const Icon(Icons.auto_awesome, color: _gold, size: 90),
        ),
      );
}

/// Finished art only; the existing live widgets own their original positions
/// and all menu tap targets remain actual Flutter buttons above the picture.
class _PremiumTitleBackdrop extends StatelessWidget {
  const _PremiumTitleBackdrop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_homeArt, fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xFF28335A), _navy],
              )),
            ),
          ),
          const IgnorePointer(child: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0x2404081B), Color(0x66040817),
                       Color(0x50040817)],
              stops: [0, .48, 1],
            )),
          )),
          child,
        ],
      );
}

enum _MenuTone { royal, moon, azure, quiet }

/// Original in-place menu actions with dark celestial-metal trim. The title
/// art remains fully visible; no cartoon-flat solid color panels or extra
/// tap targets have been added to the portrait layout.
class _CelestialMenuButton extends StatefulWidget {
  const _CelestialMenuButton({
    required this.label, required this.icon, required this.tone,
    required this.height, required this.onPressed,
  });

  final String label;
  final IconData icon;
  final _MenuTone tone;
  final double height;
  final VoidCallback onPressed;

  @override
  State<_CelestialMenuButton> createState() => _CelestialMenuButtonState();
}

class _CelestialMenuButtonState extends State<_CelestialMenuButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tint = switch (widget.tone) {
      _MenuTone.royal => const Color(0xFFE7C980),
      _MenuTone.moon => const Color(0xFFD9C1F0),
      _MenuTone.azure => const Color(0xFF93CBDD),
      _MenuTone.quiet => const Color(0xFFADC1D6),
    };
    final topColor = switch (widget.tone) {
      _MenuTone.royal => const Color(0xF02B314D),
      _MenuTone.moon => const Color(0xEF28243D),
      _MenuTone.azure => const Color(0xEE1E2D43),
      _MenuTone.quiet => const Color(0xEA1A2234),
    };
    final shape = BorderRadius.circular(11);
    return Semantics(
      button: true,
      enabled: true,
      label: widget.label,
      child: AnimatedScale(
        scale: _pressed ? .987 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            border: Border.all(color: tint.withValues(alpha: .65), width: 1.05),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, const Color(0xF3101729)],
            ),
            boxShadow: [
              BoxShadow(color: const Color(0xFF030713).withValues(alpha: .72),
                  blurRadius: 11, offset: const Offset(0, 4)),
              BoxShadow(color: tint.withValues(alpha: .12), blurRadius: 7),
            ],
          ),
          child: ClipRRect(
            borderRadius: shape,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onPressed,
                onHighlightChanged: (pressed) {
                  if (mounted) setState(() => _pressed = pressed);
                },
                splashColor: tint.withValues(alpha: .15),
                highlightColor: tint.withValues(alpha: .08),
                child: SizedBox(
                  height: widget.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      IgnorePointer(child: CustomPaint(
                        painter: _CelestialButtonFrame(tint),
                      )),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 29, height: 29,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0x45131931),
                              border: Border.all(
                                  color: tint.withValues(alpha: .52), width: .8),
                            ),
                            child: Icon(widget.icon, size: 17, color: tint),
                          ),
                          const SizedBox(width: 11),
                          Flexible(child: Text(widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFFF0E8D7),
                              fontSize: widget.tone == _MenuTone.quiet ? 13.3 : 14.3,
                              fontWeight: FontWeight.w700,
                              letterSpacing: .85,
                              shadows: const [Shadow(
                                color: Color(0xB9000410), blurRadius: 5,
                                offset: Offset(0, 1),
                              )],
                            ),
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CelestialButtonFrame extends CustomPainter {
  const _CelestialButtonFrame(this.tint);
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 45 || size.height < 30) return;
    final fine = Paint()
      ..color = tint.withValues(alpha: .22)
      ..strokeWidth = .65
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      const Radius.circular(7)), fine);
    final line = Paint()
      ..color = tint.withValues(alpha: .39)
      ..strokeWidth = .8;
    canvas.drawLine(const Offset(20, 2.5),
        Offset(size.width - 20, 2.5), line);
    final ornament = Paint()
      ..color = tint.withValues(alpha: .58)
      ..strokeWidth = .9
      ..style = PaintingStyle.stroke;
    for (final x in [13.0, size.width - 13.0]) {
      final y = size.height / 2;
      final diamond = Path()
        ..moveTo(x, y - 3.6)
        ..lineTo(x + 3, y)
        ..lineTo(x, y + 3.6)
        ..lineTo(x - 3, y)
        ..close();
      canvas.drawPath(diamond, ornament);
    }
  }

  @override
  bool shouldRepaint(covariant _CelestialButtonFrame oldDelegate) =>
      oldDelegate.tint != tint;
}

class _CelestialMenuLink extends StatelessWidget {
  const _CelestialMenuLink({required this.onPressed, required this.label});
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 38,
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFE2CEB0),
        overlayColor: const Color(0x33CBA96B),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('✦', style: TextStyle(color: Color(0xAAE7C980))),
        const SizedBox(width: 11),
        Text(label, style: const TextStyle(
          fontSize: 12.5, letterSpacing: 1.45,
          fontWeight: FontWeight.w600,
        )),
        const SizedBox(width: 11),
        const Text('✦', style: TextStyle(color: Color(0xAAE7C980))),
      ]),
    ),
  );
}

class _NightBackdrop extends StatelessWidget {
  const _NightBackdrop({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -.5),
            radius: 1.3,
            colors: [Color(0xFF243C70), Color(0xFF121A35), _navy],
            stops: [0, .48, 1],
          ),
        ),
        child: Stack(fit: StackFit.expand, children: [
          const IgnorePointer(child: CustomPaint(painter: _Stars())),
          child,
        ]),
      );
}

class _Stars extends CustomPainter {
  const _Stars();
  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(2307);
    for (var i = 0; i < 86; i++) {
      canvas.drawCircle(
          Offset(rand.nextDouble() * size.width,
              rand.nextDouble() * size.height),
          i % 7 == 0 ? 1.25 : .65,
          Paint()..color = Colors.white.withValues(alpha: 
              .15 + rand.nextDouble() * .5));
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BoostChip extends StatelessWidget {
  const _BoostChip(this.icon, this.label, this.color);
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xE9101930),
      border: Border.all(color: color.withValues(alpha: .6)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(color: color,
            fontWeight: FontWeight.bold, fontSize: 9)),
      ]),
    ),
  );
}

class _SpecialAbilityButton extends StatelessWidget {
  const _SpecialAbilityButton({required this.dragon,
      required this.state, required this.onPressed});
  final DragonProfile dragon;
  final DragonHudState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ready = state.specialRemaining <= 0 && !state.paused;
    final color = dragon.palette;
    final icon = switch (dragon.id) {
      'astralis' => Icons.auto_awesome,
      'temperstryx' => Icons.electric_bolt,
      'ignivar' => Icons.local_fire_department,
      'nyxariel' => Icons.nights_stay,
      'solarion' => Icons.sunny,
      'aquaryth' => Icons.water_drop,
      _ => Icons.auto_awesome,
    };
    final progress = state.specialMax <= 0 ? 0.0 :
        (1 - state.specialRemaining / state.specialMax)
            .clamp(0.0, 1.0).toDouble();
    return SizedBox(
      width: 184,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: ready
              ? [const Color(0xFF1F3556), color.withValues(alpha: .75)]
              : [const Color(0xFF101A2C), const Color(0xFF1A2340)]),
          border: Border.all(color: ready ? _gold
              : const Color(0xFF52627B), width: ready ? 1.5 : 1),
          borderRadius: BorderRadius.circular(14),
          boxShadow: ready ? [BoxShadow(
              color: color.withValues(alpha: .25), blurRadius: 10)] : [],
        ),
        child: Material(color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: ready ? onPressed : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 7),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Icon(icon, color: ready ? _gold : Colors.white54,
                      size: 25),
                  const SizedBox(width: 7),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dragon.specialAbility.toUpperCase(),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: ready ? Colors.white
                              : Colors.white70, fontSize: 10,
                              fontWeight: FontWeight.w900)),
                      Text(ready ? 'TAP TO UNLEASH' :
                          '${state.specialRemaining.ceil()}s  ·  RECHARGING',
                          style: TextStyle(color: ready ? _gold : _blue,
                              letterSpacing: .3, fontSize: 9)),
                    ],
                  )),
                ]),
                const SizedBox(height: 7),
                ClipRRect(borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    value: progress,
                    color: ready ? _gold : color,
                    backgroundColor: const Color(0xFF33425A),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill(this.label, this.value, {this.highlighted = false});
  final String label;
  final String value;
  final bool highlighted;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0x9917233F), Color(0x8810182B)]),
          border: Border.all(color: const Color(0x66D2BA85)),
          borderRadius: BorderRadius.circular(9),
        ),
        child: SizedBox(
          height: 36,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(child: Text(label,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _blue, fontSize: 8,
                    fontWeight: FontWeight.w600, letterSpacing: .2))),
              const SizedBox(width: 4),
              Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: highlighted ? _gold : Colors.white,
                      fontSize: 14, fontWeight: FontWeight.bold))),
            ]),
          ),
        ),
      );
}

void _chooseDragon(BuildContext context, {
  required DragonProfile selected,
  required ValueChanged<DragonProfile> onChoose,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101B35),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .77),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Text('CHOOSE YOUR DRAGON', style: TextStyle(
                color: _gold, fontWeight: FontWeight.bold,
                fontSize: 16, letterSpacing: 1.2)),
          ),
          Flexible(child: ListView.builder(
            shrinkWrap: true,
            itemCount: DragonProfile.all.length,
            itemBuilder: (context, i) {
              final profile = DragonProfile.all[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: profile.palette.withValues(alpha: .2),
                  child: Icon(Icons.auto_awesome, color: profile.palette),
                ),
                title: Text(profile.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${profile.title} · ${profile.playStyle}',
                    maxLines: 2),
                trailing: profile.id == selected.id
                    ? const Icon(Icons.check_circle, color: _gold)
                    : const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onChoose(profile);
                },
              );
            },
          )),
        ]),
      ),
    ),
  );
}

void _info(BuildContext context, String title, String message) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('CLOSE'))],
    ),
  );
}

enum _TitleDevAction { opening, flight }

/// A repeatable preview route that does not recreate the DragonShell or its
/// running Flame game. The normal startup reveal uses this same widget.
Future<void> _showOpeningPreview(BuildContext context) {
  if (!_enableTestTools) return Future<void>.value();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xFF050817),
    transitionDuration: Duration.zero,
    pageBuilder: (previewContext, _, __) => CelestialOpeningSequence(
      onFinished: () {
        if (previewContext.mounted) Navigator.of(previewContext).pop();
      },
    ),
  );
}

/// Title-screen entry point for smoke tests without restarting the web app.
/// In-flight controls continue to live in the existing DEV hub.
Future<void> _titleDeveloperPanel(BuildContext context, {
  required VoidCallback onPlay,
}) async {
  if (!_enableTestTools) return;
  final action = await showModalBottomSheet<_TitleDevAction>(
    context: context,
    showDragHandle: true,
    backgroundColor: const Color(0xFF0D1932),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('LUNARYVELL · QUICK TESTS',
              style: TextStyle(color: _gold, fontSize: 17,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('Replay the opening or enter the existing in-flight DEV '
              'hub for waves, bosses, enemies, dragon powers and effects.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.movie_outlined, color: _gold),
            title: const Text('PREVIEW OPENING',
                style: TextStyle(color: Colors.white)),
            subtitle: const Text('Return here without restarting',
                style: TextStyle(color: Colors.white60)),
            onTap: () => Navigator.pop(sheetContext, _TitleDevAction.opening),
          ),
          ListTile(
            leading: const Icon(Icons.tune, color: _blue),
            title: const Text('ENTER FLIGHT TEST HUB',
                style: TextStyle(color: Colors.white)),
            subtitle: const Text('Jump directly to any wave or boss',
                style: TextStyle(color: Colors.white60)),
            onTap: () => Navigator.pop(sheetContext, _TitleDevAction.flight),
          ),
        ]),
      ),
    ),
  );
  if (!context.mounted) return;
  switch (action) {
    case _TitleDevAction.opening:
      await _showOpeningPreview(context);
      return;
    case _TitleDevAction.flight:
      onPlay();
      return;
    case null:
      return;
  }
}

enum _DevDestination { opening, title, arcade, campaign, dragons, howToPlay, about }

/// Developer-only quick navigation and deterministic smoke tests. The sheet
/// freezes combat but never changes the user's saved assets or game rules.
Future<void> _developerPanel(
  BuildContext context,
  DragonLunaryvellGame game, {
  required VoidCallback onMenu,
  required VoidCallback onArcade,
  required VoidCallback onCampaign,
  required VoidCallback onChoose,
}) async {
  if (!_enableTestTools) return;
  var chosenWave = game.hud.value.wave.clamp(1, CampaignChapter.finalWave).toInt();
  game.developerSetPanelOpen(true);
  _DevDestination? destination;
  try {
    destination = await showModalBottomSheet<_DevDestination>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D1932),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          void runTest(VoidCallback test) {
            Navigator.pop(sheetContext);
            test();
          }

          Widget testButton(IconData icon, String label, VoidCallback test) =>
              OutlinedButton.icon(
                icon: Icon(icon, size: 17),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEAF4FF),
                  side: const BorderSide(color: Color(0x887DAACD)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 11),
                ),
                onPressed: () => runTest(test),
              );

          Widget navButton(IconData icon, String label,
                  _DevDestination target) => OutlinedButton.icon(
                icon: Icon(icon, size: 17),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _gold,
                  side: const BorderSide(color: Color(0xAAFFD77A)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 11),
                ),
                onPressed: () => Navigator.pop(sheetContext, target),
              );

          Widget section(String title, String detail) => Padding(
                padding: const EdgeInsets.only(top: 19, bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(
                      color: _gold, fontSize: 14,
                      fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                    const SizedBox(height: 3),
                    Text(detail, style: const TextStyle(
                        color: Colors.white60, fontSize: 11)),
                  ],
                ),
              );

          return SafeArea(
            top: false,
            child: SizedBox(
              height: MediaQuery.sizeOf(sheetContext).height * .82,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                children: [
                  const Row(children: [
                    Icon(Icons.tune, color: _gold),
                    SizedBox(width: 9),
                    Expanded(child: Text('LUNARYVELL  •  DEV HUB',
                        style: TextStyle(color: _gold, fontSize: 17,
                            fontWeight: FontWeight.w900))),
                  ]),
                  const SizedBox(height: 5),
                  Text('$_developerBuildLabel  •  NOT IN PLAYER RELEASES',
                      style: const TextStyle(color: _blue, fontSize: 10,
                          letterSpacing: 1.2)),
                  const SizedBox(height: 10),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xBB22304E),
                      border: Border.all(color: const Color(0x6682AAC8)),
                      borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(game.developerSnapshot,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12, height: 1.5)),
                    ),
                  ),
                  section('GO TO ANY MENU',
                      'Leave this sheet and open the exact screen you need.'),
                  Wrap(spacing: 7, runSpacing: 5, children: [
                    navButton(Icons.movie_outlined, 'REPLAY OPENING',
                        _DevDestination.opening),
                    navButton(Icons.home_outlined, 'TITLE MENU',
                        _DevDestination.title),
                    navButton(Icons.play_arrow, 'ARCADE',
                        _DevDestination.arcade),
                    navButton(Icons.menu_book_outlined, 'CAMPAIGN',
                        _DevDestination.campaign),
                    navButton(Icons.auto_awesome, 'DRAGON SELECT',
                        _DevDestination.dragons),
                    navButton(Icons.help_outline, 'HOW TO PLAY',
                        _DevDestination.howToPlay),
                    navButton(Icons.info_outline, 'ABOUT',
                        _DevDestination.about),
                  ]),
                  section('NEW ART AND ANIMATION',
                      'Isolate enemy sprites, inspect scenery or trigger magic.'),
                  Wrap(spacing: 7, runSpacing: 5, children: [
                    testButton(Icons.groups, 'ALL SIX ENEMIES',
                        game.developerEnemyGallery),
                    testButton(Icons.landscape_outlined, 'CLEAR SCENERY',
                        game.developerClearArena),
                    testButton(Icons.auto_fix_high, 'SPECIAL + TARGETS', () {
                      game.developerEnemyGallery();
                      game.developerForceAbilityReady();
                      game.activateSpecial();
                    }),
                    testButton(Icons.flash_on, 'SPECIAL READY',
                        game.developerForceAbilityReady),
                    testButton(Icons.bolt, 'USE SPECIAL', () {
                      game.developerForceAbilityReady();
                      game.activateSpecial();
                    }),
                  ]),
                  section('ENEMIES AND POWER-UPS',
                      'Spawn one enemy or grant/drop a specific pickup.'),
                  Wrap(spacing: 7, runSpacing: 5, children: [
                    testButton(Icons.add, 'SKY RAIDER',
                        () => game.developerSpawnEnemy(0)),
                    testButton(Icons.add, 'STORM HARPY',
                        () => game.developerSpawnEnemy(1)),
                    testButton(Icons.add, 'SHADOW WYVERN',
                        () => game.developerSpawnEnemy(2)),
                    testButton(Icons.add, 'CRYSTAL GARGOYLE',
                        () => game.developerSpawnEnemy(3)),
                    testButton(Icons.add, 'EMBER MANTICORE',
                        () => game.developerSpawnEnemy(4)),
                    testButton(Icons.add, 'VOID MOTH WRAITH',
                        () => game.developerSpawnEnemy(5)),
                    testButton(Icons.speed, 'GIVE HASTE',
                        () => game.developerGrantBoost('haste')),
                    testButton(Icons.auto_awesome, 'GIVE CRITICAL',
                        () => game.developerGrantBoost('critical')),
                    testButton(Icons.shield_outlined, 'GIVE SHIELD',
                        () => game.developerGrantBoost('shield')),
                    testButton(Icons.arrow_downward, 'DROP HASTE',
                        () => game.developerGrantBoost('haste', drop: true)),
                    testButton(Icons.arrow_downward, 'DROP CRITICAL',
                        () => game.developerGrantBoost('critical', drop: true)),
                    testButton(Icons.arrow_downward, 'DROP SHIELD',
                        () => game.developerGrantBoost('shield', drop: true)),
                    testButton(Icons.call_split, 'GIVE TRINITY',
                        () => game.developerGrantBoost('trinity')),
                    testButton(Icons.local_fire_department, 'GIVE PHOENIX',
                        () => game.developerGrantBoost('phoenix')),
                    testButton(Icons.bolt, 'GIVE CHAIN',
                        () => game.developerGrantBoost('arc')),
                    testButton(Icons.auto_fix_high, 'GIVE PIERCE',
                        () => game.developerGrantBoost('piercer')),
                    testButton(Icons.hourglass_bottom, 'GIVE TIME VEIL',
                        () => game.developerGrantBoost('time_veil')),
                    testButton(Icons.favorite, 'GIVE HEAL',
                        () => game.developerGrantBoost('healing')),
                    testButton(Icons.attractions, 'GIVE MAGNET',
                        () => game.developerGrantBoost('magnet')),
                    testButton(Icons.arrow_downward, 'DROP TRINITY',
                        () => game.developerGrantBoost('trinity', drop: true)),
                    testButton(Icons.arrow_downward, 'DROP CHAIN',
                        () => game.developerGrantBoost('arc', drop: true)),
                    testButton(Icons.arrow_downward, 'DROP PHOENIX',
                        () => game.developerGrantBoost('phoenix', drop: true)),
                  ]),
                  section('EXACT WAVE AND BOSS TEST',
                      'Choose any wave. Boss preview uses that chapter’s boss.'),
                  DropdownButton<int>(
                    value: chosenWave,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1A2947),
                    items: List.generate(CampaignChapter.finalWave, (i) {
                      final wave = i + 1;
                      return DropdownMenuItem<int>(
                        value: wave,
                        child: Text('WAVE $wave${wave % 5 == 0 ? "  •  BOSS" : ""}'),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) setSheetState(() => chosenWave = value);
                    },
                  ),
                  Wrap(spacing: 7, runSpacing: 5, children: [
                    testButton(Icons.flag_outlined, 'JUMP TO WAVE',
                        () => game.developerJumpToWave(chosenWave)),
                    testButton(Icons.local_fire_department, 'TEST BOSS',
                        () => game.developerJumpToWave(chosenWave, boss: true)),
                    testButton(Icons.skip_next, 'NEXT WAVE',
                        game.developerNextWave),
                  ]),
                  section('PLAYER AND COMBAT',
                      'Recover, test damage and shields, or restart this mode.'),
                  Wrap(spacing: 7, runSpacing: 5, children: [
                    testButton(Icons.favorite, 'HEAL FULL', game.developerHeal),
                    testButton(Icons.heart_broken_outlined, 'TAKE ONE HIT',
                        game.developerTestDamage),
                    testButton(Icons.restart_alt, 'RESTART', game.restartGame),
                    testButton(Icons.pause_circle_outline,
                        game.hud.value.paused ? 'RESUME GAME' : 'PAUSE GAME',
                        game.togglePause),
                  ]),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.check),
                    label: const Text('RETURN TO TEST'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  } finally {
    game.developerSetPanelOpen(false);
  }
  if (!context.mounted) return;
  switch (destination) {
    case _DevDestination.opening:
      // Pause Flame only for the repeatable preview, then resume the exact
      // same game session with its wave, health and boosts intact.
      game.developerSetPanelOpen(true);
      try {
        await _showOpeningPreview(context);
      } finally {
        game.developerSetPanelOpen(false);
      }
      return;
    case _DevDestination.title:
      onMenu();
      return;
    case _DevDestination.arcade:
      onArcade();
      return;
    case _DevDestination.campaign:
      onCampaign();
      return;
    case _DevDestination.dragons:
      onChoose();
      return;
    case _DevDestination.howToPlay:
      _info(context, 'HOW TO PLAY',
          'Drag anywhere across the battlefield to fly. Your dragon attacks '
          'automatically. Dodge enemy attacks, survive waves and tap your '
          'special ability to unleash dragon magic. Switch dragons at any time.');
      return;
    case _DevDestination.about:
      _info(context, 'ABOUT THE GAME',
          'DRAGON LUNARYVELL is an original 2D portrait fantasy dragon arcade '
          'adventure with six playable dragon guardians and a five-act campaign.');
      return;
    case null:
      return;
  }
}
