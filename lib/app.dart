import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme.dart';

class BusyBeeApp extends ConsumerStatefulWidget {
  const BusyBeeApp({super.key, this.notice});

  /// A message to show once, e.g. "Backup restored" after a restart.
  final String? notice;

  @override
  ConsumerState<BusyBeeApp> createState() => _BusyBeeAppState();
}

class _BusyBeeAppState extends ConsumerState<BusyBeeApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  String? _shown;

  @override
  Widget build(BuildContext context) {
    final notice = widget.notice;
    if (notice != null && notice != _shown) {
      _shown = notice;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _messenger.currentState?.showSnackBar(SnackBar(content: Text(notice))),
      );
    }
    return MaterialApp.router(
      title: 'Busy Bee',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      routerConfig: ref.watch(routerProvider),
      // Some packages (pdfrx) still use package:flutter/material.dart; the
      // bridge gives them our theme and localizations.
      // ignore: deprecated_member_use
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
    );
  }
}
