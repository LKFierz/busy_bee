import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/option_chip.dart';
import '../drill/add_to_learning.dart';
import '../drill/drill_card.dart';
import '../drill/drill_item.dart';
import '../drill/drill_repository.dart';
import '../settings/settings.dart';

/// Explore → Conjugation: a random verb, tense and person.
class ConjExploreTab extends ConsumerStatefulWidget {
  const ConjExploreTab({super.key});

  @override
  ConsumerState<ConjExploreTab> createState() => _ConjExploreTabState();
}

class _ConjExploreTabState extends ConsumerState<ConjExploreTab> with AutomaticKeepAliveClientMixin {
  late Future<DrillItem?> _item;
  int _n = 0;
  AppSettings? _seen;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _sameTenses(AppSettings a, AppSettings b) =>
      a.tenses.length == b.tenses.length && a.tenses.containsAll(b.tenses);

  void _load() {
    _seen = ref.read(settingsProvider);
    _item = ref.read(drillRepositoryProvider).randomConjugation(_seen!);
    _n++;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final s = ref.watch(settingsProvider);
    // Tenses or regions changed in Settings: the current question may no longer fit.
    ref.listen(settingsProvider, (prev, next) {
      if (_seen != null && (!_sameTenses(_seen!, next) || _seen!.spain != next.spain)) setState(_load);
    });
    final tenseCount = s.tenses.length;
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            spacing: 8,
            children: [
              OptionChip<Commonness>(
                value: s.conjCommonness,
                values: Commonness.values,
                label: (c) => switch (c) {
                  Commonness.top1k => 'Most common verbs',
                  Commonness.top5k => 'Common verbs',
                  Commonness.all => 'All verbs',
                },
                onSelected: (c) async {
                  await ref.read(settingsProvider.notifier).update((s) => s.copyWith(conjCommonness: c));
                  setState(_load);
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.tune, size: 18),
                label: Text('$tenseCount ${tenseCount == 1 ? 'tense' : 'tenses'}'),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<DrillItem?>(
            future: _item,
            builder: (context, snap) {
              if (snap.hasError) return Center(child: Text('${snap.error}'));
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final item = snap.data;
              if (item == null) {
                return const Center(child: Text('No verb found for these settings.'));
              }
              return DrillCard(
                key: ValueKey(_n),
                item: item,
                // Not on the very first card, so the keyboard doesn't cover the navigation at launch.
                autofocus: _n > 1,
                onDone: (_) => setState(_load),
                afterAnswer: (context, correct) => AddToLearningPrompt(target: item.target!, wasWrong: !correct),
              );
            },
          ),
        ),
      ],
    );
  }
}
