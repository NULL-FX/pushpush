import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/garage/presentation/pages/garage_detail_page.dart';
import '../../features/garage/presentation/pages/garage_list_page.dart';
import '../../features/garage/presentation/pages/import_page.dart';
import '../../features/garage/presentation/pages/session_form_page.dart';
import '../../features/help/presentation/help_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/library/presentation/pages/library_detail_pages.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/telemetry/presentation/pages/telemetry_compare_page.dart';
import '../../features/telemetry/presentation/pages/telemetry_history_page.dart';
import '../../features/telemetry/presentation/pages/telemetry_page.dart';
import '../../features/telemetry/presentation/pages/telemetry_replay_page.dart';
import '../strings/app_strings.dart';
import '../widgets/responsive_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // 登录态变化时通知 GoRouter 重新计算 redirect。
  final authRefresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authProvider, (previous, next) {
    authRefresh.value++;
  });
  ref.onDispose(authRefresh.dispose);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loggingIn = state.matchedLocation == '/login';
      // 未登录也可以直接使用应用（游客态），只有已登录用户访问登录页时才回首页。
      if (auth.status == AuthStatus.signedIn && loggingIn) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      ShellRoute(
        builder: (context, state, child) =>
            ResponsiveScaffold(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomePage()),
          GoRoute(
            path: '/garage',
            builder: (context, state) => const GarageListPage(),
            routes: [
              GoRoute(path: 'new', builder: (context, state) => const SessionFormPage()),
              GoRoute(path: 'import', builder: (context, state) => const ImportPage()),
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return GarageDetailPage(sessionId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/telemetry',
            builder: (context, state) => const TelemetryPage(),
            routes: [
              GoRoute(
                path: 'history',
                builder: (context, state) => const TelemetryHistoryPage(),
              ),
              GoRoute(
                path: 'replay/:name',
                builder: (context, state) => TelemetryReplayPage(
                  name: Uri.decodeComponent(state.pathParameters['name'] ?? ''),
                ),
              ),
              GoRoute(
                path: 'compare/:first/:second',
                builder: (context, state) => TelemetryComparePage(
                  firstName: Uri.decodeComponent(
                    state.pathParameters['first'] ?? '',
                  ),
                  secondName: Uri.decodeComponent(
                    state.pathParameters['second'] ?? '',
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/library',
            builder: (context, state) => const LibraryPage(),
            routes: [
              GoRoute(
                path: 'track/:name',
                builder: (context, state) => TrackDetailPage(trackName: Uri.decodeComponent(state.pathParameters['name'] ?? '')),
              ),
            ],
          ),
          GoRoute(path: '/help', builder: (context, state) => const HelpPage()),
          GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text(AppStrings.loadFailed)),
      body: const Center(child: Text('页面不存在')),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});

