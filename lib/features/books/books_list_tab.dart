import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/user/user_db.dart';
import '../../platform/file_access.dart';
import '../learning/list_widgets.dart';
import 'book_repository.dart';
import 'epub.dart';

/// My learning → Books: imported files and starter classics.
class BooksListTab extends ConsumerStatefulWidget {
  const BooksListTab({super.key});

  @override
  ConsumerState<BooksListTab> createState() => _BooksListTabState();
}

class _BooksListTabState extends ConsumerState<BooksListTab> {
  bool _importing = false;

  /// Swiped away and waiting for the database stream to catch up.
  final _removed = <int>{};

  Future<void> _import() async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await FileAccess.pickBook();
    if (picked == null) return;
    setState(() => _importing = true);
    try {
      final repo = ref.read(bookRepositoryProvider);
      final id = await repo.importFile(name: picked.name, copyTo: picked.copyTo);
      await _readEpubDetails(repo, id);
      final title = (await repo.book(id))?.title ?? picked.name;
      messenger.showSnackBar(SnackBar(content: Text('Added “$title”')));
    } on FormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not import the book: $e')));
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  /// EPUB files carry their title and author: use them instead of the file name.
  Future<void> _readEpubDetails(BookRepository repo, int id) async {
    final book = await repo.book(id);
    if (book == null || book.format != 'epub') return;
    try {
      final epub = EpubFile.parse(await repo.fileOf(book).readAsBytes());
      await repo.updateDetails(id, title: epub.title, author: epub.author);
    } catch (_) {
      // Unreadable metadata: keep the file name. The reader reports real problems.
    }
  }

  Future<bool> _confirmRemove(Book book) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove book?'),
        content: Text(
          '“${book.title}” and its reading position are removed from Busy Bee. '
          '${book.starterId == null ? 'The original file on your phone stays.' : 'You can add it again from Explore → Books.'}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _edit(Book book) async {
    final title = TextEditingController(text: book.title);
    final author = TextEditingController(text: book.author ?? '');
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Book details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: author,
              decoration: const InputDecoration(labelText: 'Author'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (save == true && title.text.trim().isNotEmpty) {
      await ref
          .read(bookRepositoryProvider)
          .updateDetails(book.id, title: title.text.trim(), author: author.text.trim());
    }
    title.dispose();
    author.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(booksProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importing ? null : _import,
        icon: _importing
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.file_open_outlined),
        label: const Text('Import'),
      ),
      body: books.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (all) =>
            [
              for (final b in all)
                if (!_removed.contains(b.id)) b,
            ].isEmpty
            ? const EmptyMessage(
                'No books yet.\nImport an EPUB, TXT or PDF file, or add a classic from Explore → Books.',
              )
            : _list([
                for (final b in all)
                  if (!_removed.contains(b.id)) b,
              ]),
      ),
    );
  }

  Widget _list(List<Book> list) => ListView.builder(
    padding: const EdgeInsets.only(top: 8, bottom: 88),
    itemCount: list.length,
    itemBuilder: (context, i) {
      final b = list[i];
      return Dismissible(
        key: ValueKey(b.id),
        direction: DismissDirection.endToStart,
        background: const DeleteBackground(),
        confirmDismiss: (_) => _confirmRemove(b),
        onDismissed: (_) {
          setState(() => _removed.add(b.id));
          ref.read(bookRepositoryProvider).delete(b);
        },
        child: _BookTile(book: b, onTap: () => context.push('/reader/${b.id}'), onEdit: () => _edit(b)),
      );
    },
  );
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book, required this.onTap, required this.onEdit});

  final Book book;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Started books show at least 1 %.
    final percent = book.progress > 0 ? (book.progress * 100).round().clamp(1, 100) : 0;
    final details = [
      if (book.author != null && book.author!.isNotEmpty) book.author!,
      book.format.toUpperCase(),
      if (book.lastOpenedAt == null) 'not started' else '$percent% read',
    ].join(' · ');
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: book.format == 'pdf' ? scheme.tertiaryContainer : scheme.primaryContainer,
        foregroundColor: book.format == 'pdf' ? scheme.onTertiaryContainer : scheme.onPrimaryContainer,
        child: Icon(book.format == 'pdf' ? Icons.picture_as_pdf_outlined : Icons.menu_book_outlined),
      ),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: book.progress, borderRadius: BorderRadius.circular(2)),
        ],
      ),
      trailing: IconButton(tooltip: 'Edit details', onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
      onTap: onTap,
    );
  }
}
