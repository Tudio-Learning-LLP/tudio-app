import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Vector illustration for `05 · Home` Continue Learning card (`newDesign`).
class TudioHomeHeroIllustration extends StatelessWidget {
  const TudioHomeHeroIllustration({
    super.key,
    this.width = 123,
    this.height = 140,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/illustrations/home_resume.svg',
      width: width,
      height: height,
    );
  }
}
