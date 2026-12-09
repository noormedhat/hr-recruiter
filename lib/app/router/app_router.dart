import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/pipeline/presentation/pages/job_pipeline_page.dart';
import '../../features/dashboard/dashboard_page.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/candidates/presentation/pages/candidate_form_page.dart';
import '../../features/candidates/presentation/pages/candidate_profile_page.dart';
import '../../features/candidates/presentation/pages/candidates_page.dart';
import '../../features/jobs/presentation/pages/job_form_page.dart';
import '../../features/jobs/presentation/pages/jobs_page.dart';
import '../../features/recruitment/archive_page.dart';
import '../../features/recruitment/backup_page.dart';
import '../../features/commissions/commissions_page.dart';
import 'scaffold_with_nav.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  // Tells the router to re-run `redirect` whenever the auth state changes.
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);

  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      if (auth.status == AuthStatus.unknown) {
        return location == '/splash' ? null : '/splash';
      }

      final loggedIn = auth.status == AuthStatus.authenticated;
      if (!loggedIn) return location == '/login' ? null : '/login';
      if (location == '/login' || location == '/splash') return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/archive',
        builder: (context, state) => const ArchivePage(),
      ),
      GoRoute(path: '/backup', builder: (context, state) => const BackupPage()),
      GoRoute(
        path: '/commissions',
        builder: (context, state) => const CommissionsPage(),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) => ScaffoldWithNav(
          navigationShell: navigationShell,
          showNavigation: state.uri.pathSegments.length == 1,
        ),
        navigatorContainerBuilder: (context, shell, children) =>
            BranchNavigatorStack(index: shell.currentIndex, branches: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/jobs',
                builder: (context, state) => const JobsPage(),
                routes: [
                  // 'new' must be declared before ':jobId'.
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const JobFormPage(),
                  ),
                  GoRoute(
                    path: ':jobId',
                    builder: (context, state) => JobPipelinePage(
                      jobId: int.parse(state.pathParameters['jobId']!),
                      stageName: state.uri.queryParameters['stage'],
                      candidateId: int.tryParse(
                        state.uri.queryParameters['candidateId'] ?? '',
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'candidates/new',
                        builder: (context, state) => CandidateFormPage(
                          jobId: int.parse(state.pathParameters['jobId']!),
                        ),
                      ),
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => JobFormPage(
                          jobId: int.parse(state.pathParameters['jobId']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/candidates',
                builder: (context, state) => const CandidatesPage(),
                routes: [
                  // 'new' must be declared before ':candidateId'.
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const CandidateFormPage(),
                  ),
                  GoRoute(
                    path: ':candidateId',
                    builder: (context, state) => CandidateProfilePage(
                      candidateId: int.parse(
                        state.pathParameters['candidateId']!,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => CandidateFormPage(
                          candidateId: int.parse(
                            state.pathParameters['candidateId']!,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
