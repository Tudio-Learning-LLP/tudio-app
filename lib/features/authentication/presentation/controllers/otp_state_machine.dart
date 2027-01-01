import 'package:flutter/foundation.dart';

/// Explicit OTP verification state machine.
enum OtpFlowStatus {
  idle,
  sending,
  codeSent,
  verifying,
  wrongCode,
  expired,
  locked,
  rateLimited,
  offline,
  failure,
}

@immutable
class OtpFlowState {
  const OtpFlowState({
    this.status = OtpFlowStatus.idle,
    this.resendCountdownSeconds = 0,
    this.errorMessage,
  });

  final OtpFlowStatus status;
  final int resendCountdownSeconds;
  final String? errorMessage;

  bool get canResend =>
      resendCountdownSeconds <= 0 &&
      status != OtpFlowStatus.sending &&
      status != OtpFlowStatus.verifying &&
      status != OtpFlowStatus.locked &&
      status != OtpFlowStatus.rateLimited;

  OtpFlowState copyWith({
    OtpFlowStatus? status,
    int? resendCountdownSeconds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OtpFlowState(
      status: status ?? this.status,
      resendCountdownSeconds:
          resendCountdownSeconds ?? this.resendCountdownSeconds,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
