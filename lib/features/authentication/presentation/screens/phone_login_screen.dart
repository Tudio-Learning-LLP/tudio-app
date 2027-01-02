import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/config/app_bootstrap_repository.dart';
import '../../../../design_system/responsive/responsive.dart';
import '../../../../ui/tokens/tudio_colors.dart';
import '../../../../ui/typography/tudio_typography.dart';
import '../controllers/auth_controller.dart';
import '../widgets/login_hero.dart';

/// Pure layout constants & math for the rebalanced Login screen (`01 · Get Started`).
abstract final class LoginLayout {
  static const double horizontalPadding = 26.0;
  static const double designHeroHeight = 270.0;
  static const double minHeroFactor = 0.80;
  static const double maxHeroFactor = 1.10;
  static const double keyboardHeroFactor = 0.78;

  // DERIVED: 50/50 split of vertical free space above/below the login flow.
  static const double topShare = 0.50;
  static const double minTopGap = 12.0;
  static const double maxTopGap = 96.0;
  static const double tallFreeThreshold = 120.0;
  static const double sectionExtraShare = 0.15;
  static const double maxExtraPerGap = 8.0;

  // Base vertical gaps at reference 390x844.
  static const double gapHeroToHeadline = 4.0;
  static const double gapHeadlineToSubtitle = 8.0;
  static const double gapSubtitleToLabel = 36.0;
  static const double gapLabelToField = 16.0;
  static const double gapFieldToHelper = 12.0;
  static const double gapHelperToCta = 56.0;
  static const double gapCtaToTerms = 20.0;

  /// Inter design height of fixed text/controls (excluding hero & section gaps).
  // DERIVED: sum of rendered Inter line boxes + field (54) + CTA (52) at scale 1.0.
  static const double fixedContentHeight = 284.6;

  /// Full design content height at scale `1.0` (`~706.6 px`).
  static const double designContentHeight =
      designHeroHeight +
      fixedContentHeight +
      gapHeroToHeadline +
      gapHeadlineToSubtitle +
      gapSubtitleToLabel +
      gapLabelToField +
      gapFieldToHelper +
      gapHelperToCta +
      gapCtaToTerms;

  /// Computes balanced vertical gaps, hero height, and density level for the
  /// given [availableHeight] (viewport minus safe areas & keyboard inset).
  static LoginLayoutPlan compute({
    required double availableHeight,
    required bool isKeyboardOpen,
  }) {
    final isShort = availableHeight <= 700;
    final isVeryShort = availableHeight <= 640;

    // Hero scaling: shrink on short screens / keyboard, gently grow on tall.
    final rawHeroFactor = isKeyboardOpen
        ? keyboardHeroFactor
        : isVeryShort
        ? minHeroFactor
        : (availableHeight / 763.0).clamp(minHeroFactor, maxHeroFactor);
    final heroHeight = designHeroHeight * rawHeroFactor;

    // Density L1: compress section gaps by 25% on short screens (<= 700 px).
    final gapFactor = (isShort || isKeyboardOpen) ? 0.75 : 1.0;

    var gHeroToHead = gapHeroToHeadline * gapFactor;
    final gHeadToSub = gapHeadlineToSubtitle * gapFactor;
    var gSubToLabel = gapSubtitleToLabel * gapFactor;
    final gLabelToField = gapLabelToField * gapFactor;
    final gFieldToHelper = gapFieldToHelper * gapFactor;
    var gHelperToCta = gapHelperToCta * gapFactor;
    final gCtaToTerms = gapCtaToTerms * gapFactor;

    final baseGaps =
        gHeroToHead +
        gHeadToSub +
        gSubToLabel +
        gLabelToField +
        gFieldToHelper +
        gHelperToCta +
        gCtaToTerms;
    final contentHeight = heroHeight + fixedContentHeight + baseGaps;
    var free = availableHeight - contentHeight;

    // On tall screens (free > 120), give 15% of free (max +8 px/gap) to the
    // three major section gaps so the page doesn't feel stretched only at top.
    if (free > tallFreeThreshold && !isKeyboardOpen) {
      final extraEach = math.min(
        maxExtraPerGap,
        (free * sectionExtraShare) / 3.0,
      );
      gHeroToHead += extraEach;
      gSubToLabel += extraEach;
      gHelperToCta += extraEach;
      free -= extraEach * 3.0;
    }

    final topGap = free <= 0
        ? minTopGap
        : (free * topShare).clamp(minTopGap, maxTopGap);
    final bottomGap = free <= 0
        ? minTopGap
        : math.max(minTopGap, free - topGap);

    final densityLevel = isVeryShort
        ? 2
        : isShort
        ? 1
        : 0;

    return LoginLayoutPlan(
      heroHeight: heroHeight,
      topGap: topGap,
      bottomGap: bottomGap,
      gapHeroToHeadline: gHeroToHead,
      gapHeadlineToSubtitle: gHeadToSub,
      gapSubtitleToLabel: gSubToLabel,
      gapLabelToField: gLabelToField,
      gapFieldToHelper: gFieldToHelper,
      gapHelperToCta: gHelperToCta,
      gapCtaToTerms: gCtaToTerms,
      densityLevel: densityLevel,
    );
  }
}

@immutable
class LoginLayoutPlan {
  const LoginLayoutPlan({
    required this.heroHeight,
    required this.topGap,
    required this.bottomGap,
    required this.gapHeroToHeadline,
    required this.gapHeadlineToSubtitle,
    required this.gapSubtitleToLabel,
    required this.gapLabelToField,
    required this.gapFieldToHelper,
    required this.gapHelperToCta,
    required this.gapCtaToTerms,
    required this.densityLevel,
  });

  final double heroHeight;
  final double topGap;
  final double bottomGap;
  final double gapHeroToHeadline;
  final double gapHeadlineToSubtitle;
  final double gapSubtitleToLabel;
  final double gapLabelToField;
  final double gapFieldToHelper;
  final double gapHelperToCta;
  final double gapCtaToTerms;
  final int densityLevel;
}

/// MagicPath `GetStarted.tsx` / Stitch `01 · Get Started` login screen
/// with balanced vertical spacing and responsive multi-device layout.
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = _openTerms;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _openPrivacy;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  Future<void> _openLegalUrl(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _openTerms() {
    final legal = ref.read(appBootstrapConfigProvider).legal;
    _openLegalUrl(legal.termsUrl);
  }

  void _openPrivacy() {
    final legal = ref.read(appBootstrapConfigProvider).legal;
    _openLegalUrl(legal.privacyPolicyUrl);
  }

  Future<void> _onSendOtp() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(_phoneController.text);
    if (ok && mounted) {
      context.go(RoutePaths.otpVerification);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final metrics = ResponsiveMetrics.of(context);

    return Scaffold(
      key: const ValueKey('v2-login-screen'),
      backgroundColor: TudioColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ResponsiveMetrics.maxContentWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final plan = LoginLayout.compute(
                  availableHeight: constraints.maxHeight,
                  isKeyboardOpen: metrics.isKeyboardOpen,
                );

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    horizontal: LoginLayout.horizontalPadding,
                    vertical: LoginLayout.minTopGap,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(
                        0.0,
                        constraints.maxHeight - LoginLayout.minTopGap * 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LoginHero(
                          key: const ValueKey('v2-login-illustration'),
                          height: plan.heroHeight,
                        ),
                        SizedBox(height: plan.gapHeroToHeadline),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'LISTEN. LEARN.',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              height: 1.08,
                              letterSpacing: -1.8,
                              color: Color(0xFF101323),
                            ),
                          ),
                        ),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'REPEAT.',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              height: 1.08,
                              letterSpacing: -1.8,
                              color: Color(0xFF073DD0),
                            ),
                          ),
                        ),
                        SizedBox(height: plan.gapHeadlineToSubtitle),
                        const Text(
                          'The study app for Kerala school students.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            height: 1.45,
                            color: Color(0xFF4E576E),
                          ),
                        ),
                        SizedBox(height: plan.gapSubtitleToLabel),
                        const Text(
                          'Mobile number',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            height: 1.26,
                            letterSpacing: -0.7,
                            color: Color(0xFF101323),
                          ),
                        ),
                        SizedBox(height: plan.gapLabelToField),
                        Container(
                          key: const ValueKey('v2-login-phone-field'),
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 17),
                          decoration: BoxDecoration(
                            color: TudioColors.surface,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: const Color(0xFFB4BCD3)),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                'IN +91',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF073DD0),
                                ),
                              ),
                              const SizedBox(width: 13),
                              Container(
                                width: 1,
                                height: 24,
                                color: const Color(0xFFDADDCF),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: TextField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF101323),
                                  ),
                                  decoration: const InputDecoration(
                                    isCollapsed: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    hintText: '98470 12345',
                                    hintStyle: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: plan.gapFieldToHelper),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'I’ll send a verification code to this number.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                              color: Color(0xFF4E576E),
                            ),
                          ),
                        ),
                        if (authState.errorMessage != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              authState.errorMessage!,
                              style: TudioTypography.bodySm().copyWith(
                                color: TudioColors.error,
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: plan.gapHelperToCta),
                        SizedBox(
                          key: const ValueKey('v2-login-continue'),
                          width: double.infinity,
                          height: 52,
                          child: Material(
                            color: const Color(0xFFCEFA46),
                            borderRadius: BorderRadius.circular(26),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(26),
                              onTap: authState.isSubmitting ? null : _onSendOtp,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(
                                      authState.isSubmitting
                                          ? 'Sending...'
                                          : 'Continue',
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF101323),
                                      ),
                                    ),
                                    const Align(
                                      alignment: Alignment.centerRight,
                                      child: Icon(
                                        Icons.arrow_forward,
                                        size: 18,
                                        color: Color(0xFF101323),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: plan.gapCtaToTerms),
                        Text.rich(
                          TextSpan(
                            text: 'By continuing, you agree to the ',
                            children: [
                              TextSpan(
                                text: 'Terms of Service',
                                recognizer: _termsRecognizer,
                              ),
                              const TextSpan(text: '\nand '),
                              TextSpan(
                                text: 'Privacy Policy',
                                recognizer: _privacyRecognizer,
                              ),
                              const TextSpan(text: '.'),
                            ],
                          ),
                          key: const ValueKey('v2-login-terms'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            height: 1.45,
                            color: Color(0xFF4E576E),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
