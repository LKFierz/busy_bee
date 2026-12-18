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

  static Future<void> restart(BuildContext context) => context.findAncestorStateOfType<_BootstrapState>()!._restart();

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<AppServices> _services = AppServices.open();
  int _generation = 0;

  Future<void> _restart() async {
    final old = await _services;
    setState(() {
      _services = old.close().then((_) => AppServices.open());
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
