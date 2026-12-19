import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../settings/settings.dart';
import 'learning_repository.dart';

/// "Today: 4 due · 6 new · 0 done" with the button that starts practice.
class TodayHeader extends ConsumerWidget {
  const TodayHeader({super.key, required this.type});

  final CardType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(todayCountsProvider(type)).value;
    final s = ref.watch(settingsProvider);
    final (amount, newAmount) = type == CardType.vocab
        ? (s.dailyVocab, s.dailyNewVocab)
        : (s.dailyConj, s.dailyNewConj);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (counts == null) return const SizedBox(height: 96);
    final done = counts.done.cards;
    final available = DailyLimits(
      perDay: amount,
      newPerDay: newAmount,
      done: counts.done,
    ).take(fresh: counts.fresh, due: counts.due);
    final message = available > 0
        ? '${counts.due} due · ${counts.fresh} new · $done done today'
        : done > 0
        ? 'Done for today: $done practised'
        : counts.fresh > 0
        ? 'New cards are set to 0 per day in Settings.'
        : 'Nothing due. Add cards from Explore or your books.';
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      elevation: 0,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Today', style: theme.textTheme.titleMedium?.copyWith(color: scheme.onPrimaryContainer)),
                  const SizedBox(height: 2),
                  Text(message, style: TextStyle(color: scheme.onPrimaryContainer)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: amount == 0 ? 0 : (done / amount).clamp(0, 1),
                      minHeight: 6,
                      color: scheme.tertiary,
                      backgroundColor: scheme.surface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: available == 0 ? null : () => context.push('/practice/${type.name}'),
              child: Text(available == 0 ? 'Practise' : 'Practise $available'),
            ),
          ],
        ),
      ),
    );
  }
}

/// "new", "due" or "in 3 days" for a card. A new ([fresh]) card that was
/// missed before is "new" again once it is due.
String dueLabel(int? dueDay, int today, {required bool fresh}) {
  if (dueDay == null || (fresh && dueDay <= today)) return 'new';
  final d = dueDay - today;
  if (d <= 0) return 'due';
  if (d == 1) return 'tomorrow';
  return 'in $d days';
}
