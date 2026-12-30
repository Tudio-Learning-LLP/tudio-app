import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/theme/app_theme.dart';
import 'package:tudio_app/l10n/app_localizations.dart';

/// Descriptor for a device in the responsive test matrix.
class TestDevice {
  const TestDevice({
    required this.name,
    required this.size,
    required this.paddingTop,
    required this.paddingBottom,
  });

  final String name;
  final Size size;
  final double paddingTop;
  final double paddingBottom;

  EdgeInsets get padding =>
      EdgeInsets.only(top: paddingTop, bottom: paddingBottom);
}

/// Complete 10-device responsive verification matrix.
const List<TestDevice> kDeviceMatrix = [
  TestDevice(
    name: 'SE1 320x568',
    size: Size(320, 568),
    paddingTop: 20,
    paddingBottom: 0,
  ),
  TestDevice(
    name: 'SE2/3 375x667',
    size: Size(375, 667),
    paddingTop: 20,
    paddingBottom: 0,
  ),
  TestDevice(
    name: '13 mini 375x812',
    size: Size(375, 812),
    paddingTop: 50,
    paddingBottom: 34,
  ),
  TestDevice(
    name: 'iPhone 15 390x844',
    size: Size(390, 844),
    paddingTop: 47,
    paddingBottom: 34,
  ),
  TestDevice(
    name: 'Pixel 7 412x915',
    size: Size(412, 915),
    paddingTop: 24,
    paddingBottom: 48,
  ),
  TestDevice(
    name: 'Galaxy S23 360x780',
    size: Size(360, 780),
    paddingTop: 32,
    paddingBottom: 24,
  ),
  TestDevice(
    name: 'Small Android 360x640',
    size: Size(360, 640),
    paddingTop: 24,
    paddingBottom: 48,
  ),
  TestDevice(
    name: '15 Pro Max 430x932',
    size: Size(430, 932),
    paddingTop: 59,
    paddingBottom: 34,
  ),
  TestDevice(
    name: 'Z Fold inner 673x841',
    size: Size(673, 841),
    paddingTop: 24,
    paddingBottom: 0,
  ),
  TestDevice(
    name: 'iPad mini 744x1133',
    size: Size(744, 1133),
    paddingTop: 24,
    paddingBottom: 20,
  ),
];

/// Pumps [child] inside a [ProviderScope] + [MaterialApp] configured with the
/// exact logical [device] size, safe-area padding, optional keyboard inset, and
/// [textScale].
Future<void> pumpAtDevice(
  WidgetTester tester,
  TestDevice device,
  Widget child, {
  double textScale = 1.0,
  double viewInsetBottom = 0.0,
  List<dynamic> overrides = const [],
}) async {
  tester.view.physicalSize = device.size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.padding = FakeViewPadding(
    top: device.paddingTop,
    bottom: device.paddingBottom,
  );
  tester.view.viewPadding = FakeViewPadding(
    top: device.paddingTop,
    bottom: device.paddingBottom,
  );
  tester.view.viewInsets = FakeViewPadding(bottom: viewInsetBottom);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides.cast(),
      child: MaterialApp(
        theme: AppTheme.light,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: MediaQuery(
          data: MediaQueryData(
            size: device.size,
            padding: device.padding,
            viewPadding: device.padding,
            viewInsets: EdgeInsets.only(bottom: viewInsetBottom),
            textScaler: TextScaler.linear(textScale),
          ),
          child: child,
        ),
      ),
    ),
  );
  await tester.pump();
}
