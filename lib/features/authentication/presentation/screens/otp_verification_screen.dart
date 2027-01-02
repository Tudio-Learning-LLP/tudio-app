import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/config/app_bootstrap_repository.dart';
import '../../../../ui/components/animated_verify_illustration_b.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_otp_digit_boxes.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../../../ui/tokens/tudio_colors.dart';
import '../../../../ui/typography/tudio_typography.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../data/repositories/remote_auth_repository.dart';
import '../../domain/entities/auth_entities.dart';
import '../controllers/auth_controller.dart';

/// MagicPath `VerifyNumber.tsx` / Stitch `02 · Verify Number` screen for
/// the `newDesign` variant.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _onVerify() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .verifyOtp(_otpController.text);
    if (ok && mounted) {
      final config = ref.read(appConfigProvider);
      final repo = ref.read(authRepositoryProvider);
      if (config.enableLoginTermsConsent &&
          repo is RemoteAuthRepository &&
          repo.lastVerifyIsNewUser) {
        final policyVersion = ref
            .read(appBootstrapConfigProvider)
            .policyVersion;
        await ref
            .read(profileControllerProvider.notifier)
            .recordTermsConsent(
              displayedScope:
                  'I agree to Tudio Terms of Service and Privacy Policy $policyVersion',
            );
      }
      if (!mounted) return;
      final status = ref.read(authControllerProvider).status;
      if (status == AuthLifecycleStatus.ready) {
        context.go(RoutePaths.home);
      } else {
        context.go(RoutePaths.onboardingGender);
      }
    }
  }

  Future<void> _onResend() async {
    final phone = ref
        .read(authControllerProvider)
        .pendingChallenge
        ?.normalizedPhone;
    if (phone != null && phone.isNotEmpty) {
      await ref.read(authControllerProvider.notifier).requestOtp(phone);
    }
  }

  void _onChangeNumber() {
    ref.read(authControllerProvider.notifier).clearPendingChallenge();
    context.go(RoutePaths.login);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final otpFlow = authState.otpFlow;
    final phone = authState.pendingChallenge?.normalizedPhone.trim();
    final displayPhone = (phone != null && phone.isNotEmpty)
        ? phone
        : '+91 98470 12345';
    final resendLabel = otpFlow.resendCountdownSeconds > 0
        ? 'Resend OTP (${otpFlow.resendCountdownSeconds}s)'
        : 'Resend OTP';

    return Scaffold(
      key: const ValueKey('v2-otp-screen'),
      backgroundColor: TudioColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: TudioBackTopBar(
                title: 'Verify number',
                onBack: _onChangeNumber,
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 8, 26, 12),
                  child: Column(
                    children: [
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _otpController,
                        builder: (context, value, _) =>
                            AnimatedVerifyIllustrationB(
                              key: const ValueKey('v2-otp-illustration'),
                              celebrate: value.text.length == 6,
                            ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'VERIFY YOUR',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          height: 1.08,
                          letterSpacing: -1.8,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const Text(
                        'NUMBER.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          height: 1.08,
                          letterSpacing: -2.0,
                          color: Color(0xFF073DD0),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter the 6-digit code sent to $displayPhone.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.45,
                          color: Color(0xFF4E576E),
                        ),
                      ),
                      const SizedBox(height: 36),
                      const Text(
                        'Verification code',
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
                      const SizedBox(height: 18),
                      TudioOtpDigitBoxes(
                        controller: _otpController,
                        onSubmitted: (_) => _onVerify(),
                      ),
                      if (authState.errorMessage != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          authState.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TudioTypography.bodySm().copyWith(
                            color: TudioColors.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed:
                            (authState.isSubmitting || !otpFlow.canResend)
                            ? null
                            : _onResend,
                        child: Text(
                          resendLabel,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF073DD0),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _onChangeNumber,
                        child: const Text(
                          'Change number',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF073DD0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: Material(
                          color: const Color(0xFFCEFA46),
                          borderRadius: BorderRadius.circular(26),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(26),
                            onTap: authState.isSubmitting ? null : _onVerify,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    authState.isSubmitting
                                        ? 'Verifying...'
                                        : 'Verify',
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
                    ],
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
