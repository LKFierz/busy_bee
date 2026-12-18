import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/option_chip.dart';
import '../drill/add_to_learning.dart';
import '../drill/drill_card.dart';
import '../drill/drill_item.dart';
import '../drill/drill_repository.dart';
import '../settings/settings.dart';

/// Explore → Vocabulary: a random word or phrase, in either direction.
class VocabExploreTab extends ConsumerStatefulWidget {
  const VocabExploreTab({super.key});

  @override
  ConsumerState<VocabExploreTab> createState() => _VocabExploreTabState();
}

class _VocabExploreTabState extends ConsumerState<VocabExploreTab> with AutomaticKeepAliveClientMixin {
  late Future<DrillItem> _item;
  int _n = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _item = ref.read(drillRepositoryProvider).randomVocab(ref.read(settingsProvider));
    _n++;
  }

  Future<void> _change(AppSettings Function(AppSettings) f) async {
    await ref.read(settingsProvider.notifier).update(f);
    setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final s = ref.watch(settingsProvider);
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            spacing: 8,
            children: [
              OptionChip<VocabKind>(
                value: s.vocabKind,
                values: VocabKind.values,
                label: (k) => switch (k) {
                  VocabKind.words => 'Words',
                  VocabKind.phrases => 'Phrases',
                  VocabKind.both => 'Words & phrases',
                },
                onSelected: (k) => _change((s) => s.copyWith(vocabKind: k)),
              ),
              OptionChip<Direction>(
                value: s.direction,
                values: Direction.values,
                label: (d) => switch (d) {
                  Direction.esToEn => 'Spanish → English',
                  Direction.enToEs => 'English → Spanish',
                  Direction.mixed => 'Both directions',
                },
                onSelected: (d) => _change((s) => s.copyWith(direction: d)),
              ),
              OptionChip<Commonness>(
                value: s.vocabCommonness,
                values: Commonness.values,
                label: (c) => c.label,
                onSelected: (c) => _change((s) => s.copyWith(vocabCommonness: c)),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<DrillItem>(
            future: _item,
            builder: (context, snap) {
              if (snap.hasError) return Center(child: Text('${snap.error}'));
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final item = snap.data!;
              return DrillCard(
                key: ValueKey(_n),
                item: item,
                // Not on the very first card, so the keyboard doesn't cover the navigation at launch.
                autofocus: _n > 1,
                onDone: (_) => setState(_load),
                afterAnswer: (context, correct) => item.target == null
                    ? const SizedBox.shrink()
                    : AddToLearningPrompt(target: item.target!, wasWrong: !correct),
              );
            },
          ),
        ),
      ],
    );
  }
}
