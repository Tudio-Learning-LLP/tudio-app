import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Hero headline entrance: each word rises from a clipped baseline in sequence.
///
/// Final layout is identical to a plain [Text]. Exposes only the full string to
/// [Semantics]. For Malayalam (`ml`) locale (or reduced motion), falls back to
/// a simple fade so ligatures/shaping are never broken.
class AppStaggerWords extends StatefulWidget {
  const AppStaggerWords({
    super.key,
    required this.text,
    this.style,
    this.textAlign = TextAlign.start,
    this.isMalayalam = false,
    this.duration = const Duration(milliseconds: 520),
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool isMalayalam;
  final Duration duration;

  @override
  State<AppStaggerWords> createState() => _AppStaggerWordsState();
}

class _AppStaggerWordsState extends State<AppStaggerWords>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _started = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_reduceMotion) {
      _controller = AnimationController(vsync: this, duration: widget.duration)
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion || _controller == null) {
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
      );
    }

    // Never split Malayalam text so complex script shaping stays intact.
    if (widget.isMalayalam) {
      return Semantics(
        label: widget.text,
        excludeSemantics: true,
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: _controller!,
            curve: AppMotion.emphasized,
          ),
          child: Text(
            widget.text,
            style: widget.style,
            textAlign: widget.textAlign,
          ),
        ),
      );
    }

    final words = widget.text
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) {
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
      );
    }

    final wrapAlign = switch (widget.textAlign) {
      TextAlign.center => WrapAlignment.center,
      TextAlign.right || TextAlign.end => WrapAlignment.end,
      _ => WrapAlignment.start,
    };

    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller!,
        builder: (context, _) {
          return Wrap(
            alignment: wrapAlign,
            children: [
              for (var i = 0; i < words.length; i++)
                _AnimatedWord(
                  word: i == words.length - 1 ? words[i] : '${words[i]} ',
                  style: widget.style,
                  progress: _wordProgress(i, words.length),
                ),
            ],
          );
        },
      ),
    );
  }

  double _wordProgress(int index, int total) {
    final c = _controller;
    if (c == null) return 1.0;
    final start = (index / (total + 1)) * 0.55;
    final end = (start + 0.45).clamp(start + 0.05, 1.0);
    return Interval(start, end, curve: AppMotion.emphasized).transform(c.value);
  }
}

class _AnimatedWord extends StatelessWidget {
  const _AnimatedWord({
    required this.word,
    required this.style,
    required this.progress,
  });

  final String word;
  final TextStyle? style;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final rise = (1.0 - progress) * (style?.fontSize ?? 24.0) * 0.9;
    return ClipRect(
      child: Opacity(
        opacity: progress.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, rise),
          child: Text(word, style: style),
        ),
      ),
    );
  }
}
