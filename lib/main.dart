import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/services.dart';
import 'theme.dart';
import 'widgets/bee_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Bootstrap());
}

/// Opens the databases (unpacking the content on first launch), then starts
/// the app. [restart] reopens everything, e.g. after restoring a backup.
class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  /// Closes the databases, runs [whileClosed] (e.g. restoring a backup) and
  /// starts the app again; [notice] is shown once it is back.
  static Future<void> restart(
    BuildContext context, {
    Future<void> Function(AppServices closed)? whileClosed,
    String? notice,
  }) => context.findAncestorStateOfType<_BootstrapState>()!._restart(whileClosed, notice);

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<AppServices> _services = AppServices.open();
  int _generation = 0;
  String? _notice;

  Future<void> _restart(Future<void> Function(AppServices closed)? whileClosed, String? notice) async {
    final old = await _services;
    final reopened = Completer<AppServices>();
    // Take the app down first, so nothing queries the databases while they close.
    setState(() {
      _services = reopened.future;
      _generation++;
      _notice = null;
    });
    await WidgetsBinding.instance.endOfFrame;
    var message = notice;
    try {
      await old.close();
      if (whileClosed != null) await whileClosed(old);
    } catch (e) {
      message = 'Something went wrong: $e';
    }
    try {
      reopened.complete(await AppServices.open());
    } catch (e, stack) {
      reopened.completeError(e, stack);
    }
    if (mounted) setState(() => _notice = message);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppServices>(
      future: _services,
      builder: (context, snap) {
        // While a restart is pending the snapshot still holds the old (closed)
        // services: wait for the new ones.
        if (snap.connectionState == ConnectionState.done && snap.hasData) {
          return ProviderScope(
            key: ValueKey(_generation),
            overrides: [servicesProvider.overrideWithValue(snap.data!)],
            child: BusyBeeApp(notice: _notice),
          );
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          home: Scaffold(
            body: Center(
              child: snap.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Busy Bee could not start:\n${snap.error}', textAlign: TextAlign.center),
                    )
                  : const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BeeLogo(size: 96),
                        SizedBox(height: 24),
                        SizedBox(width: 160, child: LinearProgressIndicator()),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
