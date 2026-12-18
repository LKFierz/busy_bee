import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme.dart';

class BusyBeeApp extends StatelessWidget {
  const BusyBeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Busy Bee',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      routerConfig: appRouter,
      // Some packages (pdfrx) still use package:flutter/material.dart; the
      // bridge gives them our theme and localizations.
      // ignore: deprecated_member_use
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
    );
  }
}
