import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../typography/tudio_typography.dart';

/// Stitch `audio-player-controls` (`10211027291994324882`):
/// `44x44` pill speed (`1×`), `44x44` previous, `64x64` primary play/pause,
/// `44x44` next, `44x44` download.
class TudioAudioControls extends StatelessWidget {
  const TudioAudioControls({
    super.key,
    required this.speedLabel,
    required this.isPlaying,
    required this.onSpeedTap,
    required this.onPreviousTap,
    required this.onPlayPauseTap,
    required this.onNextTap,
    required this.onDownloadTap,
  });

  final String speedLabel;
  final bool isPlaying;
  final VoidCallback onSpeedTap;
  final VoidCallback onPreviousTap;
  final VoidCallback onPlayPauseTap;
  final VoidCallback onNextTap;
  final VoidCallback onDownloadTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _PillCircle(
          size: 44,
          tooltip: 'Playback speed',
          onTap: onSpeedTap,
          child: Text(speedLabel, style: TudioTypography.labelMd()),
        ),
        _PillCircle(
          size: 44,
          tooltip: 'Previous',
          onTap: onPreviousTap,
          child: const Icon(Icons.skip_previous, size: 20),
        ),
        SizedBox(
          width: 64,
          height: 64,
          child: IconButton(
            onPressed: onPlayPauseTap,
            tooltip: isPlaying ? 'Pause' : 'Play',
            style: IconButton.styleFrom(
              backgroundColor: TudioColors.primary,
              foregroundColor: TudioColors.onPrimary,
              shape: const CircleBorder(),
            ),
            icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, size: 28),
          ),
        ),
        _PillCircle(
          size: 44,
          tooltip: 'Next',
          onTap: onNextTap,
          child: const Icon(Icons.skip_next, size: 20),
        ),
        _PillCircle(
          size: 44,
          tooltip: 'Download',
          onTap: onDownloadTap,
          child: const Icon(Icons.download, size: 20),
        ),
      ],
    );
  }
}

class _PillCircle extends StatelessWidget {
  const _PillCircle({
    required this.size,
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final double size;
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: TudioColors.surfacePill,
          foregroundColor: TudioColors.onSurfacePill,
          shape: const CircleBorder(),
        ),
        icon: child,
      ),
    );
  }
}
