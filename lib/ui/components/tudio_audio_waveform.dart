import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `audio-player-waveform` (`10211027291994324882`):
/// `48px` bar waveform with `#163CCB` played bars, playhead indicator, and
/// tabular time labels.
class TudioAudioWaveform extends StatelessWidget {
  const TudioAudioWaveform({
    super.key,
    required this.progress,
    required this.elapsedLabel,
    required this.totalLabel,
    this.bars = const [
      8,
      16,
      24,
      12,
      32,
      20,
      28,
      16,
      36,
      24,
      12,
      20,
      32,
      40,
      20,
      32,
      16,
      24,
      36,
      20,
      28,
      12,
      24,
      32,
      16,
      20,
      12,
    ],
  });

  final double progress;
  final String elapsedLabel;
  final String totalLabel;
  final List<double> bars;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final activeIndex = (clamped * bars.length).round();

    return Semantics(
      label: 'Audio progress $elapsedLabel of $totalLabel',
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < bars.length; i++)
                  if (i == activeIndex)
                    SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 2,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: TudioColors.primary,
                              borderRadius: TudioRadius.fullAll,
                            ),
                          ),
                          Positioned(
                            top: -2,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: TudioColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      width: 4,
                      height: bars[i],
                      decoration: BoxDecoration(
                        color: i < activeIndex
                            ? TudioColors.primary
                            : TudioColors.outline,
                        borderRadius: TudioRadius.fullAll,
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                elapsedLabel,
                style: TudioTypography.labelMd().copyWith(
                  color: TudioColors.primary,
                ),
              ),
              Text(totalLabel, style: TudioTypography.labelSm()),
            ],
          ),
        ],
      ),
    );
  }
}
