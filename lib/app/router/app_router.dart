import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/dio_client.dart';
import '../../design_system/components/placeholder_screen.dart';
import '../../design_system/motion/motion.dart';
import '../../features/assessments/presentation/screens/test_attempt_screen.dart';
import '../../features/assessments/presentation/screens/test_result_screen.dart';
import '../../features/audio_lessons/presentation/screens/audio_player_screen.dart';
import '../../features/audio_lessons/presentation/screens/choose_voice_screen.dart';
import '../../features/audio_player/data/chapter_audio_catalog.dart';
import '../../features/audio_player/domain/entities/chapter_audio.dart';
import '../../features/audio_player/presentation/screens/audio_player_screen.dart';
import '../../features/authentication/presentation/screens/otp_verification_screen.dart';
import '../../features/authentication/presentation/screens/phone_login_screen.dart';
import '../../features/authentication/presentation/screens/splash_screen.dart';
import '../../features/curriculum/presentation/screens/chapter_list_screen.dart';
import '../../features/curriculum/presentation/screens/subject_list_screen.dart';
import '../../features/daily_gk/presentation/screens/daily_gk_screen.dart';
import '../../features/downloads/presentation/screens/downloads_screen.dart';
import '../../features/home/presentation/screens/global_search_screen.dart';
import '../../features/home/presentation/screens/home_dashboard_screen.dart';
import '../../features/mock_test/data/mock_test_catalog.dart';
import '../../features/mock_test/domain/entities/mock_test.dart';
import '../../features/mock_test/presentation/controllers/mock_test_controller.dart';
import '../../features/mock_test/presentation/screens/mock_test_screen.dart';
import '../../features/mock_test/presentation/screens/review_answers_screen.dart';
import '../../features/mock_test/presentation/screens/test_results_screen.dart';
import '../../features/notes/presentation/screens/notes_viewer_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/academic_setup_screen.dart';
import '../../features/profile/presentation/screens/account_deletion_screen.dart';
import '../../features/profile/presentation/screens/personal_setup_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/revise/presentation/screens/revise_screen.dart';
import '../../features/subjects/data/subject_catalog.dart';
import '../../features/subjects/presentation/screens/subject_detail_screen.dart';
import '../../features/subjects/presentation/screens/subjects_screen.dart';
import '../config/app_config.dart';
import '../config/feature_flags.dart';
import 'app_shell.dart';
import 'route_guards.dart';
import 'route_names.dart';

const Set<String> _shellTabPaths = {
  RoutePaths.home,
  RoutePaths.learn,
  RoutePaths.profile,
};

Widget _buildGuardedPlaceholder(
  RouteMetadata meta,
  FeatureFlags flags,
  RouteGuardState guardState,
) {
  if (!meta.isEnabledFor(flags)) {
    return PlaceholderScreen(
      title: '${meta.title} (Unavailable in February 2027)',
    );
  }

  if (meta.requiresEntitlement &&
      guardState.entitlementStatus != EntitlementStatus.granted) {
    return PlaceholderScreen(
      title: '${meta.title} (Access Verification Required)',
    );
  }

  switch (meta.path) {
    case RoutePaths.splash:
      return const SplashScreen();
    case RoutePaths.login:
      return const PhoneLoginScreen();
    case RoutePaths.otpVerification:
      return const OtpVerificationScreen();
    case RoutePaths.onboardingGender:
      return const PersonalSetupScreen();
    case RoutePaths.onboardingSyllabus:
      return const AcademicSetupScreen();
    case RoutePaths.accountDeletion:
      return const AccountDeletionScreen();
    case RoutePaths.home:
      return const HomeDashboardScreen();
    case RoutePaths.globalSearch:
    case RoutePaths.searchResults:
      return const GlobalSearchScreen();
    case RoutePaths.notifications:
      return const NotificationsScreen();
    case RoutePaths.learn:
      return const SubjectsScreen();
    case RoutePaths.tests:
      return const ReviseScreen();
    case RoutePaths.subjectList:
      return const SubjectListScreen();
    case RoutePaths.chapterList:
      return const ChapterListScreen();
    case RoutePaths.teacherVoiceSelection:
      return const ChooseVoiceScreen();
    case RoutePaths.audioPlayer:
      return const AudioPlayerScreen();
    case RoutePaths.notesViewer:
      return const NotesViewerScreen();
    case RoutePaths.downloads:
      return const DownloadsScreen();
    case RoutePaths.testAttempt:
      return const TestAttemptScreen();
    case RoutePaths.testResult:
      return const TestResultScreen();
    case RoutePaths.explore:
    case RoutePaths.gkDetail:
      return const DailyGkScreen(showBackBar: true);
    case RoutePaths.profile:
      return const ProfileScreen();
    default:
      return PlaceholderScreen(title: meta.title);
  }
}

Page<void> _smoothSlidePage(LocalKey key, Widget child) {
  return AppPageTransitions.pushed(key: key, child: child);
}

GoRoute _routeFromMetadata(RouteMetadata meta, Ref ref) {
  Widget buildChild(BuildContext context) {
    return Consumer(
      builder: (context, widgetRef, _) => _buildGuardedPlaceholder(
        meta,
        widgetRef.watch(featureFlagsProvider),
        widgetRef.watch(routeGuardStateProvider),
      ),
    );
  }

  if (meta.path == RoutePaths.onboardingGender ||
      meta.path == RoutePaths.onboardingSyllabus) {
    return GoRoute(
      name: meta.name,
      path: meta.path,
      pageBuilder: (context, state) => NoTransitionPage<void>(
        key: state.pageKey,
        child: buildChild(context),
      ),
    );
  }

  if (_shellTabPaths.contains(meta.path)) {
    return GoRoute(
      name: meta.name,
      path: meta.path,
      builder: (context, state) => buildChild(context),
    );
  }

  if (meta.path == RoutePaths.globalSearch ||
      meta.path == RoutePaths.searchResults) {
    return GoRoute(
      name: meta.name,
      path: meta.path,
      pageBuilder: (context, state) => _smoothSlidePage(
        state.pageKey,
        GlobalSearchScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
      ),
    );
  }

  return GoRoute(
    name: meta.name,
    path: meta.path,
    pageBuilder: (context, state) =>
        _smoothSlidePage(state.pageKey, buildChild(context)),
  );
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<RouteGuardState>(
    routeGuardStateProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.listen<FeatureFlags>(
    featureFlagsProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.listen<int>(sessionExpiredProvider, (prev, next) {
    if (next > (prev ?? 0)) {
      ref
          .read(routeGuardStateProvider.notifier)
          .setState(const RouteGuardState.initial());
      refreshNotifier.refresh();
    }
  });

  RouteMetadata metaFor(String path) => AppRouteRegistry.findByPath(path)!;

  final standaloneRoutes = AppRouteRegistry.all
      .where((meta) => !_shellTabPaths.contains(meta.path))
      .map((meta) => _routeFromMetadata(meta, ref))
      .toList();

  final router = GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      return evaluateRouteRedirect(
        targetLocation: state.uri.path,
        guardState: ref.read(routeGuardStateProvider),
        flags: ref.read(featureFlagsProvider),
      );
    },
    routes: [
      StatefulShellRoute(
        navigatorContainerBuilder: (context, navigationShell, children) {
          return ShellSliderBody(
            currentIndex: navigationShell.currentIndex,
            branchOrder: const [0, 1, 2],
            children: children,
          );
        },
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [_routeFromMetadata(metaFor(RoutePaths.home), ref)],
          ),
          StatefulShellBranch(
            routes: [_routeFromMetadata(metaFor(RoutePaths.learn), ref)],
          ),
          StatefulShellBranch(
            routes: [_routeFromMetadata(metaFor(RoutePaths.profile), ref)],
          ),
        ],
      ),
      ...standaloneRoutes,
      GoRoute(
        path: '/subjects/:subjectId',
        redirect: (context, state) {
          final slug = state.pathParameters['subjectId'];
          return findSubjectBySlug(slug) == null ? RoutePaths.learn : null;
        },
        pageBuilder: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId'])!;
          final tab = state.uri.queryParameters['tab'];
          final initialTabIndex = tab == 'revision' ? 1 : 0;
          final cacheKey = '${subject.slug}:$initialTabIndex';
          final warmed = SheetRiseWarmupCache.instance.take(cacheKey);
          return appSheetRisePage(
            context: context,
            key: state.pageKey,
            sourceId: subject.slug,
            child:
                warmed ??
                SubjectDetailScreen(
                  subject: subject,
                  initialTabIndex: initialTabIndex,
                  onMockTestsTap: () => context.push(
                    '/subjects/${subject.slug}/chapters/1/mock-test',
                  ),
                  onRevisionMockTestsTap: () => context.push(
                    '/subjects/${subject.slug}/chapters/1/mock-test',
                  ),
                ),
          );
        },
      ),
      GoRoute(
        path: '/subjects/:subjectId/chapters/:chapterNumber/play',
        redirect: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId']);
          if (subject == null) return RoutePaths.learn;
          final number = int.tryParse(
            state.pathParameters['chapterNumber'] ?? '',
          );
          if (findChapterByNumber(subject, number) == null) {
            return '/subjects/${subject.slug}';
          }
          return null;
        },
        pageBuilder: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId'])!;
          final number = int.parse(state.pathParameters['chapterNumber']!);
          final chapter = findChapterByNumber(subject, number)!;
          final subjectName = subject.slug == 'malayalam'
              ? 'മലയാളം'
              : '${subject.slug[0].toUpperCase()}${subject.slug.substring(1)}';
          final query = state.uri.queryParameters;
          final base = findChapterAudio(subject.slug, number);
          final teacherName =
              query['teacher'] ?? base?.teacherName ?? 'Meera Teacher';
          final voiceNumber =
              int.tryParse(query['voice'] ?? '') ?? base?.voiceNumber ?? 1;
          final language = query['lang'] ?? base?.language ?? 'Malayalam';
          final durationSeconds =
              int.tryParse(query['duration'] ?? '') ??
              base?.durationSeconds ??
              765;
          final coverAsset =
              base?.coverAsset ??
              switch (subject.slug) {
                'physics' => 'assets/images/chapters/physics_ch2_cover.png',
                'mathematics' =>
                  'assets/images/chapters/default_mathematics.png',
                'chemistry' => 'assets/images/chapters/default_chemistry.png',
                'biology' => 'assets/images/chapters/default_biology.png',
                'english' => 'assets/images/chapters/default_english.png',
                'malayalam' => 'assets/images/chapters/default_malayalam.png',
                _ => null,
              };
          final audio = ChapterAudio(
            subjectId: subject.slug,
            chapterNumber: chapter.number,
            title: chapter.title,
            language: language,
            classLabel: base?.classLabel ?? 'CLASS 10',
            teacherName: teacherName,
            voiceNumber: voiceNumber,
            durationSeconds: durationSeconds,
            coverAsset: coverAsset,
            audioSource: base?.audioSource,
            waveform: base?.waveform,
            isMalayalamTitle: subject.isMalayalamScript,
          );
          return _smoothSlidePage(
            state.pageKey,
            AudioPlayerChapterScreen(
              audio: audio,
              subjectName: subjectName,
              onMockTestTap: () => context.push(
                '/subjects/${subject.slug}/chapters/${chapter.number}/mock-test',
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: '/subjects/:subjectId/chapters/:chapterNumber/mock-test',
        redirect: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId']);
          if (subject == null) return RoutePaths.learn;
          final number = int.tryParse(
            state.pathParameters['chapterNumber'] ?? '',
          );
          if (findChapterByNumber(subject, number) == null) {
            return '/subjects/${subject.slug}';
          }
          return null;
        },
        pageBuilder: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId'])!;
          final number = int.parse(state.pathParameters['chapterNumber']!);
          final chapter = findChapterByNumber(subject, number)!;
          final test =
              findMockTest(subject.slug, number) ??
              buildFallbackMockTest(
                subjectId: subject.slug,
                chapterNumber: number,
                chapterTitle: chapter.title,
              );
          return _smoothSlidePage(
            state.pageKey,
            Consumer(
              builder: (context, ref, _) {
                return MockTestScreen(
                  test: test,
                  onAttemptFinished: (MockAttempt attempt) {
                    ref.read(lastMockAttemptProvider.notifier).save(attempt);
                    context.pushReplacement(
                      '/subjects/${subject.slug}/chapters/$number/mock-test/results',
                    );
                  },
                );
              },
            ),
          );
        },
      ),
      GoRoute(
        path: '/subjects/:subjectId/chapters/:chapterNumber/mock-test/results',
        redirect: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId']);
          if (subject == null) return RoutePaths.learn;
          final number = int.tryParse(
            state.pathParameters['chapterNumber'] ?? '',
          );
          if (findChapterByNumber(subject, number) == null) {
            return '/subjects/${subject.slug}';
          }
          return null;
        },
        pageBuilder: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId'])!;
          final number = int.parse(state.pathParameters['chapterNumber']!);
          final chapter = findChapterByNumber(subject, number)!;
          final test =
              findMockTest(subject.slug, number) ??
              buildFallbackMockTest(
                subjectId: subject.slug,
                chapterNumber: number,
                chapterTitle: chapter.title,
              );
          final saved = ref.read(lastMockAttemptProvider);
          final attempt = (saved != null && saved.mockTestId == test.id)
              ? saved
              : MockAttempt(
                  mockTestId: test.id,
                  answers: List<int?>.filled(test.questions.length, null),
                  correctCount: 0,
                  total: test.questions.length,
                );
          void returnToSubject() => context.go('/subjects/${subject.slug}');
          return _smoothSlidePage(
            state.pageKey,
            Consumer(
              builder: (context, ref, _) {
                void handleReview() => context.push(
                  '/subjects/${subject.slug}/chapters/$number/mock-test/review',
                );
                void handleTryAgain() {
                  ref.read(lastMockAttemptProvider.notifier).clear();
                  context.pushReplacement(
                    '/subjects/${subject.slug}/chapters/$number/mock-test',
                  );
                }

                void handleSummary() {
                  final hasAudio =
                      findChapterAudio(subject.slug, number) != null;
                  if (hasAudio) {
                    context.push(
                      '/subjects/${subject.slug}/chapters/$number/play',
                    );
                  } else {
                    context.push('/subjects/${subject.slug}/chapters/$number');
                  }
                }

                return TestResultsScreen(
                  test: test,
                  attempt: attempt,
                  onReviewAnswers: handleReview,
                  onTryAgain: handleTryAgain,
                  onContinueLearning: returnToSubject,
                  onSummaryTap: handleSummary,
                );
              },
            ),
          );
        },
      ),
      GoRoute(
        path: '/subjects/:subjectId/chapters/:chapterNumber/mock-test/review',
        redirect: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId']);
          if (subject == null) return RoutePaths.learn;
          final number = int.tryParse(
            state.pathParameters['chapterNumber'] ?? '',
          );
          if (findChapterByNumber(subject, number) == null) {
            return '/subjects/${subject.slug}';
          }
          return null;
        },
        pageBuilder: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId'])!;
          final number = int.parse(state.pathParameters['chapterNumber']!);
          final chapter = findChapterByNumber(subject, number)!;
          final test =
              findMockTest(subject.slug, number) ??
              buildFallbackMockTest(
                subjectId: subject.slug,
                chapterNumber: number,
                chapterTitle: chapter.title,
              );
          final saved = ref.read(lastMockAttemptProvider);
          final attempt = (saved != null && saved.mockTestId == test.id)
              ? saved
              : MockAttempt(
                  mockTestId: test.id,
                  answers: List<int?>.filled(test.questions.length, null),
                  correctCount: 0,
                  total: test.questions.length,
                );
          return _smoothSlidePage(
            state.pageKey,
            ReviewAnswersScreen(
              test: test,
              attempt: attempt,
              onBackToResults: () {
                if (context.canPop()) context.pop();
              },
            ),
          );
        },
      ),
      GoRoute(
        path: '/subjects/:subjectId/chapters/:chapterNumber',
        redirect: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId']);
          if (subject == null) return RoutePaths.learn;
          final number = int.tryParse(
            state.pathParameters['chapterNumber'] ?? '',
          );
          if (findChapterByNumber(subject, number) == null) {
            return '/subjects/${subject.slug}';
          }
          return null;
        },
        pageBuilder: (context, state) {
          final subject = findSubjectBySlug(state.pathParameters['subjectId'])!;
          final number = int.parse(state.pathParameters['chapterNumber']!);
          final chapter = findChapterByNumber(subject, number)!;
          final subjectTitle = subject.slug == 'malayalam'
              ? 'മലയാളം'
              : '${subject.slug[0].toUpperCase()}${subject.slug.substring(1)}';
          void openPlayer(
            String displayName,
            String shortName,
            int durationSeconds,
            String languageCode,
          ) {
            final langLabel = languageCode == 'en' ? 'English' : 'Malayalam';
            final voiceNumber =
                const [
                  'Meera',
                  'Arun',
                  'Lakshmi',
                  'Raghavan',
                  'Divya',
                ].indexOf(shortName) +
                1;
            final uri = Uri(
              path: '/subjects/${subject.slug}/chapters/${chapter.number}/play',
              queryParameters: {
                'teacher': displayName,
                'voice': '${voiceNumber > 0 ? voiceNumber : 1}',
                'lang': langLabel,
                'duration': '$durationSeconds',
              },
            );
            context.push(uri.toString());
          }

          return _smoothSlidePage(
            state.pageKey,
            ChooseVoiceScreen(
              subjectTitle: subjectTitle,
              chapterNumber: chapter.number,
              chapterTitle: chapter.title,
              onPreview: (voice) {
                final langCode = voice.languageCode == 'en' ? 'en' : 'ml';
                openPlayer(
                  voice.displayName,
                  voice.shortName,
                  voice.durationSeconds,
                  langCode,
                );
              },
              onContinue: (voice, languageCode) => openPlayer(
                voice.displayName,
                voice.shortName,
                voice.durationSeconds,
                languageCode,
              ),
            ),
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
