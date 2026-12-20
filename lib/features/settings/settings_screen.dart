import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/tenses.dart';
import '../../data/services.dart';
import '../../main.dart';
import '../../platform/file_access.dart';
import '../../widgets/bee_logo.dart';
import 'backup.dart';
import 'settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(text, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );

    const newCardsHint = 'Cards not answered right yet. Reviews make up the rest.';

    void needOne(String what) =>
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('At least one $what stays on.')));

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          header('Daily practice'),
          _AmountTile(
            title: 'Vocabulary per day',
            value: s.dailyVocab,
            onChanged: (v) => notifier.update((s) => s.copyWith(dailyVocab: v)),
          ),
          _AmountTile(
            title: 'New vocabulary per day',
            subtitle: newCardsHint,
            value: s.dailyNewVocab,
            min: 0,
            max: s.dailyVocab,
            onChanged: (v) => notifier.update((s) => s.copyWith(dailyNewVocab: v)),
          ),
          _AmountTile(
            title: 'Conjugations per day',
            value: s.dailyConj,
            min: 1,
            step: 1,
            onChanged: (v) => notifier.update((s) => s.copyWith(dailyConj: v)),
          ),
          _AmountTile(
            title: 'New conjugations per day',
            subtitle: newCardsHint,
            value: s.dailyNewConj,
            min: 0,
            max: s.dailyConj,
            step: 1,
            onChanged: (v) => notifier.update((s) => s.copyWith(dailyNewConj: v)),
          ),
          header('Spanish of'),
          CheckboxListTile(
            title: const Text('Spain'),
            subtitle: const Text('vosotros forms are drilled; Spain-only words are asked'),
            value: s.spain,
            onChanged: (v) => v == false && !s.latam ? needOne('region') : notifier.update((s) => s.copyWith(spain: v)),
          ),
          CheckboxListTile(
            title: const Text('Latin America'),
            subtitle: const Text('Latin American words count as answers and are asked'),
            value: s.latam,
            onChanged: (v) => v == false && !s.spain ? needOne('region') : notifier.update((s) => s.copyWith(latam: v)),
          ),
          header('Tenses to drill'),
          for (final t in Tense.values)
            SwitchListTile(
              title: Text(t.english),
              subtitle: Text(t.spanish),
              value: s.tenses.contains(t),
              onChanged: (on) {
                final next = {...s.tenses};
                on ? next.add(t) : next.remove(t);
                if (next.isEmpty) return needOne('tense');
                notifier.update((s) => s.copyWith(tenses: next));
              },
            ),
          header('Reading'),
          ListTile(
            title: const Text('Text size in books'),
            subtitle: Slider(
              value: s.readerFontSize,
              min: 14,
              max: 28,
              divisions: 7,
              label: s.readerFontSize.round().toString(),
              onChanged: (v) => notifier.update((s) => s.copyWith(readerFontSize: v)),
            ),
          ),
          header('Backup'),
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text('Export progress'),
            subtitle: const Text('Save cards, progress, notes, settings and books to a file'),
            onTap: () => _export(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore),
            title: const Text('Import progress'),
            subtitle: const Text('Replace everything with a backup file'),
            onTap: () => _import(context, ref),
          ),
          header('About'),
          ListTile(
            leading: const BeeLogo(size: 32),
            title: const Text('Busy Bee'),
            subtitle: const Text('Data sources and licenses'),
            onTap: () => _about(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await Backup.create(ref.read(servicesProvider));
      final saved = await FileAccess.save(Backup.suggestedFileName(), bytes);
      if (saved) messenger.showSnackBar(const SnackBar(content: Text('Backup saved')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await FileAccess.pickBackup();
    if (picked == null || !context.mounted) return;
    try {
      final archive = Backup.open(await picked.readAsBytes());
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replace your progress?'),
          content: const Text(
            'Your current cards, progress, notes, settings and books will be replaced by the backup.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Replace')),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      await Bootstrap.restart(
        context,
        whileClosed: (closed) => Backup.restore(archive, closed.paths),
        notice: 'Backup restored',
      );
    } on FormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Import failed: $e')));
    }
  }

  void _about(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'Busy Bee',
      applicationIcon: const Padding(padding: EdgeInsets.all(12), child: BeeLogo(size: 64)),
      applicationLegalese:
          'Offline Spanish practice.\n\n'
          'Words: Wiktionary (CC BY-SA 4.0), via kaikki.org.\n'
          'Word frequencies: OpenSubtitles 2018 list by Hermit Dave (CC BY-SA 4.0).\n'
          'Phrases: Tatoeba (CC BY 2.0 FR).\n'
          'Verb conjugations: Fred Jehle’s Spanish verb database (CC BY-NC-SA 3.0), plus Wiktionary.\n'
          'Grammar cards: condensed from the free Spanish Grammar cheat sheets (spanishgrammar.co.uk).\n'
          'Starter books: Project Gutenberg (public domain).',
    );
  }
}

/// A number picker for daily amounts: [min] and up in steps of [step], no
/// higher than [max] if one is given.
class _AmountTile extends StatelessWidget {
  const _AmountTile({
    required this.title,
    this.subtitle,
    required this.value,
    this.min = 5,
    this.max,
    this.step = 5,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final int value;
  final int min;
  final int? max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cap = max;
    int fit(int v) => v < min ? min : (cap != null && v > cap ? cap : v);
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: value > min ? () => onChanged(fit(value - step)) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 36),
            child: Text('$value', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          ),
          IconButton(
            onPressed: cap == null || value < cap ? () => onChanged(fit(value + step)) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
