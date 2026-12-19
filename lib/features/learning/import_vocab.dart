import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/csv.dart';
import '../../platform/file_access.dart';
import 'learning_repository.dart';
import 'vocab_csv.dart';

/// Picks a CSV file, shows what it holds and adds its cards to My learning.
Future<void> importVocabFile(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  final picked = await FileAccess.pickVocabList();
  if (picked == null) return;
  final VocabCsv csv;
  try {
    csv = VocabCsv.parse(decodeCsvBytes(await picked.readAsBytes()));
  } catch (e) {
    say('Could not read “${picked.name}”: $e');
    return;
  }
  if (csv.cards.isEmpty) {
    say('No cards in “${picked.name}”. Each row needs a Spanish and an English column.');
    return;
  }
  if (!context.mounted) return;
  final chosen = await showDialog<VocabCsv>(
    context: context,
    builder: (_) => ImportVocabDialog(fileName: picked.name, csv: csv),
  );
  if (chosen == null || !context.mounted) return;
  final result = await ref
      .read(learningRepositoryProvider)
      .importVocab(chosen.cards, source: p.basenameWithoutExtension(picked.name));
  say(importMessage(result));
}

/// "Added 12 cards · 3 were already in My learning".
String importMessage(({int added, int existing}) result) {
  final (:added, :existing) = result;
  if (added == 0) {
    return existing == 1 ? 'The card is already in My learning' : 'All $existing cards are already in My learning';
  }
  return [
    added == 1 ? 'Added 1 card' : 'Added $added cards',
    if (existing > 0) existing == 1 ? '1 was already in My learning' : '$existing were already in My learning',
  ].join(' · ');
}

/// Shows the first cards of a file, so Spanish and English can be swapped
/// before importing. Pops with the file as it should be imported.
class ImportVocabDialog extends StatefulWidget {
  const ImportVocabDialog({super.key, required this.fileName, required this.csv});

  final String fileName;
  final VocabCsv csv;

  @override
  State<ImportVocabDialog> createState() => _ImportVocabDialogState();
}

class _ImportVocabDialogState extends State<ImportVocabDialog> {
  late var _csv = widget.csv;

  static const _preview = 3;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = _csv.cards;
    final count = cards.length == 1 ? '1 card' : '${cards.length} cards';
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return AlertDialog(
      title: const Text('Import vocabulary'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count from “${widget.fileName}”'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Spanish', style: theme.textTheme.labelLarge)),
                const SizedBox(width: 12),
                Expanded(child: Text('English', style: theme.textTheme.labelLarge)),
              ],
            ),
            const Divider(),
            for (final card in cards.take(_preview))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(card.spanish)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(card.english)),
                  ],
                ),
              ),
            if (cards.length > _preview) Text('… and ${cards.length - _preview} more', style: muted),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () => setState(() => _csv = _csv.swapped()),
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Swap Spanish and English'),
              ),
            ),
            if (_csv.incomplete > 0)
              Text(
                _csv.incomplete == 1
                    ? '1 row without Spanish or English is left out.'
                    : '${_csv.incomplete} rows without Spanish or English are left out.',
                style: muted,
              ),
            const SizedBox(height: 8),
            Text('Cards you already have are left out. The new ones come up in your daily practice.', style: muted),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _csv), child: Text('Import $count')),
      ],
    );
  }
}
