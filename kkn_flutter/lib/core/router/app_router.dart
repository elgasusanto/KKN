import 'package:go_router/go_router.dart';

import '../../features/akun/presentation/akun_screen.dart';
import '../../features/anorganik/presentation/anorganik_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/organik/presentation/organik_detail_screen.dart';
import '../../features/organik/presentation/organik_screen.dart';
import '../../features/peta/presentation/peta_screen.dart';
import '../../features/tren/presentation/tren_screen.dart';
import '../../shell/main_shell.dart';
import 'routes.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: R.organik,
  routes: [
    GoRoute(
      path: R.login,
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: R.organik,
            name: 'organik',
            builder: (context, state) => const OrganikScreen(),
            routes: [
              GoRoute(
                path: ':deviceCode',
                name: 'organik-detail',
                builder: (context, state) {
                  final extra = state.extra;
                  final code = state.pathParameters['deviceCode'];
                  final Map<String, dynamic> data =
                      extra is Map<String, dynamic>
                          ? {...extra, if (code != null) 'code': code}
                          : {if (code != null) 'code': code};
                  return OrganikDetailScreen(pointData: data);
                },
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: R.anorganik,
            name: 'anorganik',
            builder: (context, state) => const AnorganikScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: R.peta,
            name: 'peta',
            builder: (context, state) => const PetaScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: R.tren,
            name: 'tren',
            builder: (context, state) => const TrenScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: R.akun,
            name: 'akun',
            builder: (context, state) => const AkunScreen(),
          ),
        ]),
      ],
    ),
  ],
);
