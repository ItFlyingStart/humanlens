import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'case/case_screen.dart';
import 'cases/cases_screen.dart';
import 'city/city_screen.dart';
import 'home/home_screen.dart';
import 'main_shell.dart';
import 'progress/progress_screen.dart';
import 'settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      // The order matches the destinations in MainShell.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          for (final (path, screen) in const [
            ('/', HomeScreen()),
            ('/city', CityScreen()),
            ('/cases', CasesScreen()),
            ('/progress', ProgressScreen()),
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(path: path, builder: (context, state) => screen),
              ],
            ),
        ],
      ),
      GoRoute(
        path: '/case/:id',
        builder: (context, state) =>
            CaseScreen(caseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
