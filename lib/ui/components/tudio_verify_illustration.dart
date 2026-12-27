import 'package:material_ui/material_ui.dart';

/// Hero illustration for `02 · Verify Number` (`newDesign` variant) with the
/// enlarged centered orbital-grid & shooting-stars backdrop.
class TudioVerifyIllustration extends StatelessWidget {
  const TudioVerifyIllustration({super.key, this.height = 240});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Transform.scale(
              scale: 1.45,
              child: Image.asset(
                'assets/illustrations/auth_backdrop.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Image.asset(
            'assets/illustrations/verify_signal.png',
            height: height * 0.82,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
