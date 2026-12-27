import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../ui/components/tudio_get_started_illustration.dart';
import '../../../../ui/tokens/tudio_colors.dart';
import '../../../../ui/typography/tudio_typography.dart';
import '../controllers/auth_controller.dart';

/// MagicPath `GetStarted.tsx` / Stitch `01 · Get Started` login screen
/// for the `newDesign` variant.
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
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

    return Scaffold(
      key: const ValueKey('v2-login-screen'),
      backgroundColor: TudioColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
          child: Column(
            children: [
              const TudioGetStartedIllustration(
                key: ValueKey('v2-login-illustration'),
                height: 270,
              ),
              const SizedBox(height: 4),
              const Text(
                'LISTEN. LEARN.',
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
              const Text(
                'REPEAT.',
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
              const SizedBox(height: 8),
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
              const SizedBox(height: 36),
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
              const SizedBox(height: 16),
              Container(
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 56),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: Material(
                  color: const Color(0xFFCEFA46),
                  borderRadius: BorderRadius.circular(26),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(26),
                    onTap: authState.isSubmitting ? null : _onSendOtp,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            authState.isSubmitting ? 'Sending...' : 'Continue',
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
              const SizedBox(height: 20),
              const Text(
                'By continuing, you agree to the Terms of Service\nand Privacy Policy.',
                textAlign: TextAlign.center,
                style: TextStyle(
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
      ),
    );
  }
}
