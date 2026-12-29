import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/motion/motion.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../domain/entities/chapter_audio.dart';
import '../controllers/playback_controller.dart';

/// MagicPath `Frame10AudioPlayer` / Stitch `10 · Audio Player` screen for
/// the `newDesign` variant.
class AudioPlayerChapterScreen extends StatefulWidget {
  const AudioPlayerChapterScreen({
    required this.audio,
    this.subjectName = 'Physics',
    this.initialPosition = Duration.zero,
    this.autoPlay = false,
    this.playbackController,
    this.onPreviousChapter,
    this.onNextChapter,
    this.onDownloadTap,
    this.onNotesTap,
    this.onMockTestTap,
    super.key,
  });

  final ChapterAudio audio;
  final String subjectName;
  final Duration initialPosition;
  final bool autoPlay;
  final PlaybackController? playbackController;
  final VoidCallback? onPreviousChapter;
  final VoidCallback? onNextChapter;
  final VoidCallback? onDownloadTap;
  final VoidCallback? onNotesTap;
  final VoidCallback? onMockTestTap;

  @override
  State<AudioPlayerChapterScreen> createState() =>
      _AudioPlayerChapterScreenState();
}

class _AudioPlayerChapterScreenState extends State<AudioPlayerChapterScreen> {
  late final PlaybackController _controller;
  late final bool _ownsController;

  static const List<double> _defaultBars = [
    5,
    15,
    18,
    29,
    32,
    27,
    33,
    15,
    19,
    8,
    9,
    17,
    21,
    33,
    20,
    35,
    22,
    22,
    13,
    6,
    14,
    14,
    31,
    24,
    34,
    29,
    22,
    20,
    8,
    9,
    13,
    26,
    29,
    30,
    34,
    19,
    24,
    11,
    6,
    12,
    20,
    29,
    22,
    36,
    22,
    28,
    18,
    10,
    9,
    13,
    27,
    20,
    35,
    29,
    27,
    24,
    11,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.playbackController != null) {
      _controller = widget.playbackController!;
      _ownsController = false;
    } else {
      _ownsController = true;
      _controller = TimerPlaybackController(
        duration: Duration(seconds: widget.audio.durationSeconds),
        initialPosition: widget.initialPosition == Duration.zero
            ? const Duration(minutes: 5, seconds: 18)
            : widget.initialPosition,
        autoPlay: widget.autoPlay,
      );
    }
    _controller.addListener(_onPlaybackChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onPlaybackChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onPlaybackChanged() {
    if (mounted) setState(() {});
  }

  String _formatTime(Duration d) {
    final total = d.inSeconds.clamp(0, 359999);
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  (String, String) _splitTitle(String title) {
    final words = title.trim().split(RegExp(r'\s+'));
    if (words.length <= 2) return (title, '');
    final splitAt = (words.length / 2).ceil();
    return (words.take(splitAt).join(' '), words.skip(splitAt).join(' '));
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/subjects/${widget.audio.subjectId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final playback = _controller.state;
    final (line1, line2) = _splitTitle(widget.audio.title);

    return Scaffold(
      key: const ValueKey('v2-audio-player-screen'),
      backgroundColor: const Color(0xFFFFFDF4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: TudioBackTopBar(
                title: 'Now playing',
                trailingBadge: widget.audio.language.toUpperCase(),
                badgeTextColor: const Color(0xFF073DD0),
                onBack: _onBack,
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 245,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: SvgPicture.asset(
                                'assets/illustrations/auth_backdrop.svg',
                                fit: BoxFit.cover,
                              ),
                            ),
                            AppReveal(
                              riseOffset: 10,
                              child: Image.asset(
                                'assets/illustrations/audio_player_hero.png',
                                key: const ValueKey(
                                  'v2-audio-hero-illustration',
                                ),
                                width: 224,
                                height: 224,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.subjectName.toUpperCase()} · ${widget.audio.classLabel}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF073DD0),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: line1,
                              style: const TextStyle(color: Color(0xFF101323)),
                            ),
                            if (line2.isNotEmpty) ...[
                              const TextSpan(text: '\n'),
                              TextSpan(
                                text: line2,
                                style: const TextStyle(
                                  color: Color(0xFF073DD0),
                                ),
                              ),
                            ],
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: widget.audio.isMalayalamTitle
                              ? 'NotoSansMalayalam'
                              : 'Inter',
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                          letterSpacing: widget.audio.isMalayalamTitle
                              ? 0
                              : -1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.audio.teacherName} · Voice ${widget.audio.voiceNumber}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4D566A),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _WaveformScrubber(
                        bars: _defaultBars,
                        progress: playback.progress,
                        onSeekRatio: (ratio) {
                          final targetMs =
                              (playback.duration.inMilliseconds * ratio)
                                  .round();
                          _controller.seekTo(Duration(milliseconds: targetMs));
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatTime(playback.position),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF073DD0),
                            ),
                          ),
                          Text(
                            _formatTime(playback.duration),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4D566A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Material(
                            color: const Color(0xFFEEEFF9),
                            borderRadius: BorderRadius.circular(19),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(19),
                              onTap: _controller.cycleSpeed,
                              child: SizedBox(
                                width: 46,
                                height: 38,
                                child: Center(
                                  child: Text(
                                    formatPlaybackSpeed(playback.speed),
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF101323),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _CircleTransportButton(
                            icon: Icons.skip_previous_outlined,
                            onTap:
                                widget.onPreviousChapter ??
                                () => _controller.seekTo(
                                  playback.position -
                                      const Duration(seconds: 15),
                                ),
                          ),
                          Material(
                            color: const Color(0xFF153DCB),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _controller.toggle,
                              child: SizedBox(
                                width: 62,
                                height: 62,
                                child: AppPop(
                                  trigger: playback.isPlaying,
                                  child: Icon(
                                    playback.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 32,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _CircleTransportButton(
                            icon: Icons.skip_next_outlined,
                            onTap:
                                widget.onNextChapter ??
                                () => _controller.seekTo(
                                  playback.position +
                                      const Duration(seconds: 15),
                                ),
                          ),
                          _CircleTransportButton(
                            icon: Icons.download_outlined,
                            onTap: widget.onDownloadTap,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFDEDFD8)),
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap:
                            widget.onNotesTap ??
                            () => context.push(
                              '/subjects/${widget.audio.subjectId}/notes',
                            ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8EEFF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.description_outlined,
                                  size: 20,
                                  color: Color(0xFF203DB7),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Chapter notes',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF101323),
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Read or download for offline study',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF4D566A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: Color(0xFF101323),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: Color(0xFFDEDFD8)),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
              child: AppMagnetic(
                maxDriftPx: 4.0,
                child: AppShine(
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: Material(
                      color: const Color(0xFFCDFA46),
                      borderRadius: BorderRadius.circular(27),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(27),
                        onTap: widget.onMockTestTap,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Mock Test',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF101323),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Icon(
                                  Icons.arrow_forward,
                                  size: 20,
                                  color: Color(0xFF101323),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleTransportButton extends StatelessWidget {
  const _CircleTransportButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEEFF9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, size: 20, color: const Color(0xFF101323)),
        ),
      ),
    );
  }
}

class _WaveformScrubber extends StatelessWidget {
  const _WaveformScrubber({
    required this.bars,
    required this.progress,
    required this.onSeekRatio,
  });

  final List<double> bars;
  final double progress;
  final ValueChanged<double> onSeekRatio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final clamped = progress.clamp(0.0, 1.0);
        final headX = (width * clamped).clamp(3.0, width - 3.0);

        void handleTouch(Offset localPos) {
          if (width <= 0) return;
          onSeekRatio((localPos.dx / width).clamp(0.0, 1.0));
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => handleTouch(d.localPosition),
          onHorizontalDragUpdate: (d) => handleTouch(d.localPosition),
          child: SizedBox(
            height: 48,
            width: width,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(bars.length, (i) {
                    final ratio = i / (bars.length - 1);
                    final played = ratio <= clamped;
                    return Container(
                      width: 2.5,
                      height: bars[i],
                      decoration: BoxDecoration(
                        color: played
                            ? const Color(0xFF153DCB)
                            : const Color(0xFF899AC8),
                        borderRadius: BorderRadius.circular(1.25),
                      ),
                    );
                  }),
                ),
                Positioned(
                  left: headX - 2.75,
                  top: 0,
                  bottom: 0,
                  child: Column(
                    children: [
                      Container(
                        width: 5.5,
                        height: 5.5,
                        decoration: const BoxDecoration(
                          color: Color(0xFF153DCB),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 1.5,
                          color: const Color(0xFF153DCB),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
