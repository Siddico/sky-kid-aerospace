import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../presentation/state/location_controller.dart';
import '../presentation/state/mount_controller.dart';
import '../presentation/state/theme_controller.dart';
import 'router.dart';

class SkykidApp extends StatelessWidget {
  const SkykidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => LocationController()),
        ChangeNotifierProxyProvider<LocationController, MountController>(
          create: (_) => MountController(),
          update: (_, loc, mount) {
            mount ??= MountController();
            mount.syncObserverLocation(loc.latitudeDeg, loc.longitudeDeg);
            return mount;
          },
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return MaterialApp.router(
            title: 'SKYKID',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(theme.mode),
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
