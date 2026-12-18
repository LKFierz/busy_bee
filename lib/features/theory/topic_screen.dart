import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'theory_card_view.dart';
import 'theory_repository.dart';

/// The cards of one topic, one per page.
class TopicScreen extends ConsumerStatefulWidget {
  const TopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  ConsumerState<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends ConsumerState<TopicScreen> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _pages.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final topics = ref.watch(theoryTopicsProvider).value ?? const [];
    final index = topics.indexWhere((t) => t.id == widget.topicId);
    final topic = index < 0 ? null : topics[index];
    final next = index >= 0 && index + 1 < topics.length ? topics[index + 1] : null;
    final cards = ref.watch(theoryCardsProvider(widget.topicId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          topic?.title ?? 'Theory',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20, height: 1.2),
        ),
      ),
      body: switch (cards) {
        AsyncData(:final value) when value.isEmpty => const Center(child: Text('No cards in this topic.')),
        AsyncData(:final value) => Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: value.length,
                onPageChanged: (p) => setState(() => _page = p),
                itemBuilder: (context, i) => TheoryCardView(card: value[i]),
              ),
            ),
            _PagerBar(
              page: _page,
              count: value.length,
              next: next,
              onPrevious: () => _goTo(_page - 1),
              onNext: () => _goTo(_page + 1),
            ),
          ],
        ),
        AsyncError(:final error) => Center(child: Text('Could not load the cards: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _PagerBar extends StatelessWidget {
  const _PagerBar({
    required this.page,
    required this.count,
    required this.next,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int count;
  final TheoryTopicInfo? next;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = page == count - 1;
    final nextTopic = next;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Previous card',
              onPressed: page > 0 ? onPrevious : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == page ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == page ? scheme.primary : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
            if (!last)
              FilledButton.tonalIcon(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right),
                iconAlignment: IconAlignment.end,
                label: const Text('Next'),
              )
            else if (nextTopic != null)
              FilledButton.icon(
                onPressed: () => context.go('/theory/${nextTopic.id}'),
                icon: const Icon(Icons.arrow_forward),
                iconAlignment: IconAlignment.end,
                label: const Text('Next topic'),
              )
            else
              FilledButton(onPressed: () => context.go('/theory'), child: const Text('Done')),
          ],
        ),
      ),
    );
  }
}
