import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../books/book_repository.dart';

/// Explore → Books: the free starter classics, easiest first.
class BooksExploreTab extends ConsumerWidget {
  const BooksExploreTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final starters = ref.watch(starterBooksProvider);
    final mine = ref.watch(booksProvider).value ?? const [];
    final added = {
      for (final b in mine)
        if (b.starterId != null) b.starterId!: b.id,
    };
    final theme = Theme.of(context);
    return starters.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (books) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            'Free Spanish classics from Project Gutenberg, from easier to harder. '
            'Add one to My learning to read it; long-press any word to save it as a card.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (final b in books)
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.title, style: theme.textTheme.titleMedium),
                              Text(
                                '${b.author} · ${b.year} · ${(b.chars / 1000).round()}k characters',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(b.level),
                          visualDensity: VisualDensity.compact,
                          backgroundColor: theme.colorScheme.tertiaryContainer,
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(b.description),
                    Align(
                      alignment: Alignment.centerRight,
                      child: added.containsKey(b.id)
                          ? TextButton.icon(
                              onPressed: () => context.push('/reader/${added[b.id]}'),
                              icon: const Icon(Icons.menu_book),
                              label: const Text('Read'),
                            )
                          : FilledButton.tonalIcon(
                              onPressed: () async {
                                await ref.read(bookRepositoryProvider).addStarter(b.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(content: Text('“${b.title}” added to My learning')));
                                }
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Add to My learning'),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Texts: Project Gutenberg (public domain).',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
