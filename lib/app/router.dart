import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/glass_widgets.dart';
import '../presentation/screens/mount_screen.dart';
import '../presentation/screens/targets_screen.dart';
import '../presentation/widgets/glass_bottom_nav.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/mount',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _SkykidShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/targets',
              builder: (context, state) => const TargetsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/mount',
              builder: (context, state) => const MountScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class _SkykidShell extends StatelessWidget {
  const _SkykidShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return CosmicBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: GlassBottomNav(
          currentIndex: navigationShell.currentIndex,
          onTap: (idx) {
            navigationShell.goBranch(
              idx,
              initialLocation: idx == navigationShell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}
