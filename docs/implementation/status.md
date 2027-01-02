# Implementation Status — `tudio-app`

**Last Updated**: 2026-12-31  
**Current Phase**: Staging Backend Integration — Phase 1 (Foundation + Bootstrap + Auth + Profile) Code & Tests Written (Pending Local Run & Staging Verification)

## Phase Progress
- **Phase 0 (Audit & Baseline)**: **Completed**
- **Phase 1 (Foundation, Config, L10n & Outbox/Session Core)**: **Core Completed**
- **Phase 2 (Identity, Profile, Consent, Device Revocation & Deletion)**: **Completed (Fixture/Unit/Widget Level)**
- **Phase 3 (Home, Normal/Revision Catalog, Language & Teacher Voice)**: **Completed (Fixture/Unit/Widget Level)**
- **Phase 4 (Online Audio & Listening Progress)**: **Completed (Controller/Tracker/UI Level)**
- **Phase 5 (Personalized PDFs & Reading Progress)**: **Completed (Controller/Tracker/UI Level)**
- **Phase 6 (Encrypted Offline Downloads, Local Storage & Synchronization)**: **Completed (Domain/Sync/Controller/UI Level)**
- **Phase 7 (Assessments, Autosave Coordination, Submission & Results)**: **Completed (Fixture/Unit/Widget Level)**
- **Phase 8 (Optional P1 Engagement)**: **Completed (Fixture/Unit/UI Level)**
- **Phase 9 (February Hardening & Release Evidence)**: **Documentation & Local Hardening Tests Completed; External Backend/Device/Signing Gates Open**
  - Created `docs/security-verification.md`, `docs/performance-baseline.md`, `docs/device-test-matrix.md`, `docs/offline-and-sync.md`, `docs/release-runbook.md`.
  - Added `test/security/february_hardening_test.dart` verifying February flag defaults and production rejection across all 9 fixture repositories.
- **UI Refresh, Component & Asset Normalization, Launcher Icons & Web Support (2026-12-27)**: **Completed**
  - Promoted the refreshed UI theme (`TudioTheme`, `lib/ui/`, 3-tab `AppShell` with `ShellSliderBody`, and updated screens) to primary and removed replaced legacy screens/variants.
  - Normalized screen, UI component, and `assets/illustrations/` names, updated Android/iOS launcher icons, and added `web/` platform configuration (`flutter create --platforms=web .`).
- **Phases 10–11**: **Pending**

- **Staging Backend Integration — Phase 1 (2026-12-31)**: **Code & Tests Written (Pending User Run)**
  - Added approved packages (`uuid`, `device_info_plus`, `package_info_plus`, `url_launcher`).
  - Wired `ApiMode`, `stagingBaseUrl`, fail-fast production `API_BASE_URL`, `connectTimeout=10s`, `receiveTimeout=30s`, `TokenStore`, `DeviceIdentityService`, `AppFailure`, `AuthInterceptor`, bare `refreshDioProvider`, `coreSessionCoordinatorProvider`, `sessionExpiredProvider`, `AppBootstrapRepository`, and `BootstrapController`.
  - Added `RemoteAuthRepository`, `OtpErrorMapper`, `OtpFlowState`, `RemoteReferenceRepository`, `OnboardingPayloadMapper` (Option A `DERIVED` `dateOfBirthFromAge` + `TODO(backend-q4)`), and `RemoteProfileRepository`.
  - Bound V2 screens (`SplashScreen`, `PhoneLoginScreen`, `OtpVerificationScreen`, `PersonalSetupScreen`, `AcademicSetupScreen`, `ProfileScreen`) with `API_MODE=fake` preserving existing test behavior.
  - Added 10 verbatim JSON fixtures under `test/fixtures/api/` and 5 Phase 1 test suites.

## Next Executable Step
1. Run `flutter pub get`, `dart format .`, `flutter analyze`, and `flutter test` locally.
2. Execute manual staging smoke test against `https://api-stg.tudiolearning.com` (OTP login, refresh, onboarding `PATCH /me`, profile `GET /me`, logout).
3. Proceed to **Phase 2 (Catalog + Progress)** once approved.
