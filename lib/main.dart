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

  static Future<void> restart(BuildContext context, {Future<void> Function(AppServices closed)? whileClosed}) =>
      context.findAncestorStateOfType<_BootstrapState>()!._restart(whileClosed);

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<AppServices> _services = AppServices.open();
  int _generation = 0;

  Future<void> _restart(Future<void> Function(AppServices closed)? whileClosed) async {
    final old = await _services;
    Future<AppServices> reopen() async {
      await old.close();
      if (whileClosed != null) await whileClosed(old);
      return AppServices.open();
    }

    setState(() {
      _services = reopen();
      _generation++;
    });
    await _services;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppServices>(
      future: _services,
      builder: (context, snap) {
        if (snap.hasData) {
          return ProviderScope(
            key: ValueKey(_generation),
            overrides: [servicesProvider.overrideWithValue(snap.data!)],
            child: const BusyBeeApp(),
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
