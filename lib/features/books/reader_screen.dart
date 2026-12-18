import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/user/user_db.dart';
import '../settings/settings.dart';
import 'book_repository.dart';
import 'pdf_reader.dart';
import 'text_reader.dart';

/// Full-screen reader for a book in My learning.
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.bookId});

  final int bookId;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  static const _minFont = 14.0, _maxFont = 28.0;

  late final Future<Book?> _book = ref.read(bookRepositoryProvider).book(widget.bookId);

  void _changeFont(double delta) {
    ref
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(readerFontSize: (s.readerFontSize + delta).clamp(_minFont, _maxFont)));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Book?>(
      future: _book,
      builder: (context, snapshot) {
        final book = snapshot.data;
        final reflowed = book != null && book.format != 'pdf';
        final fontSize = ref.watch(settingsProvider.select((s) => s.readerFontSize));
        return Scaffold(
          // The keyboard of a dialog must not shrink the page (and re-paginate the book).
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            title: Text(book?.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              if (reflowed) ...[
                IconButton(
                  tooltip: 'Smaller text',
                  onPressed: fontSize > _minFont ? () => _changeFont(-2) : null,
                  icon: const Icon(Icons.text_decrease),
                ),
                IconButton(
                  tooltip: 'Larger text',
                  onPressed: fontSize < _maxFont ? () => _changeFont(2) : null,
                  icon: const Icon(Icons.text_increase),
                ),
              ],
            ],
          ),
          body: switch (snapshot) {
            AsyncSnapshot(connectionState: ConnectionState.done, data: null) => const Center(
              child: Text('This book is no longer in My learning.'),
            ),
            _ when book == null => const Center(child: CircularProgressIndicator()),
            _ when book.format == 'pdf' => PdfBookView(book: book),
            _ => TextBookView(book: book),
          },
        );
      },
    );
  }
}
