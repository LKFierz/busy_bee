import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/srs.dart';
import '../settings/settings.dart';
import 'learning_repository.dart';

/// "Today: 1 to retry · 4 due · 6 new · 3 done" with the button that starts
/// practice and says how many cards are left for today.
class TodayHeader extends ConsumerWidget {
  const TodayHeader({super.key, required this.type});

  final CardType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todayProvider(type)).value;
    final s = ref.watch(settingsProvider);
    final amount = type == CardType.vocab ? s.dailyVocab : s.dailyConj;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (plan == null) return const SizedBox(height: 96);
    final done = plan.done;
    final left = plan.left;
    final message = left > 0
        ? [
            if (plan.missed.isNotEmpty) '${plan.missed.length} to retry',
            if (plan.due.isNotEmpty) '${plan.due.length} due',
            if (plan.fresh.isNotEmpty) '${plan.fresh.length} new',
            '$done done',
          ].join(' · ')
        : done > 0
        ? 'Done for today: $done practised'
        : plan.freshReady > 0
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
              onPressed: left == 0 ? null : () => context.push('/practice/${type.name}'),
              child: Text(left == 0 ? 'Practise' : 'Practise · $left left'),
            ),
          ],
        ),
      ),
    );
  }
}

/// "new", "due", "today" or "in 3 days" for a card. A card answered today
/// ([lastReviewed]) that is still due was missed: it comes back "today". A
/// new ([fresh]) card missed on an earlier day is "new" again.
String dueLabel(int? dueDay, int today, {required bool fresh, required DateTime? lastReviewed}) {
  if (dueDay != null && dueDay <= today && lastReviewed != null && dayNumber(lastReviewed) == today) return 'today';
  if (dueDay == null || (fresh && dueDay <= today)) return 'new';
  final d = dueDay - today;
  if (d <= 0) return 'due';
  if (d == 1) return 'tomorrow';
  return 'in $d days';
}
