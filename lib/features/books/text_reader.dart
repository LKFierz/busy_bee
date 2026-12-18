import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/content/lookup.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import '../settings/settings.dart';
import 'book_repository.dart';
import 'book_text.dart';
import 'paginator.dart';
import 'selection_menu.dart';

/// Reader for EPUB and TXT books: the text is reflowed into pages that fit
/// the screen and the chosen text size. The position is a character offset,
/// so it survives a change of text size or screen.
class TextBookView extends ConsumerStatefulWidget {
  const TextBookView({super.key, required this.book});

  final Book book;

  @override
  ConsumerState<TextBookView> createState() => _TextBookViewState();
}

class _TextBookViewState extends ConsumerState<TextBookView> {
  static const _padding = EdgeInsets.fromLTRB(24, 16, 24, 8);

  late final BookRepository _repo = ref.read(bookRepositoryProvider);
  late final SelectionLookup _lookup = SelectionLookup(ref.read(contentDbProvider));
  BookText? _text;
  Object? _error;

  PageLayout? _layout;
  int _run = 0;
  List<BookPage> _pages = const [];
  bool _complete = false;
  double _progress = 0;
  PageController? _controller;
  int _page = 0;
  late int _anchor = widget.book.position;

  @override
  void initState() {
    super.initState();
    BookText.load(_repo.fileOf(widget.book).path, widget.book.format).then(
      (text) {
        if (!mounted) return;
        setState(() => _text = text);
        _repaginate();
      },
      onError: (Object e) {
        if (mounted) setState(() => _error = e);
      },
    );
  }

  @override
  void dispose() {
    _run++;
    _controller?.dispose();
    _lookup.dispose();
    super.dispose();
  }

  int _pageStart(BookPage page) {
    final first = page.slices.first;
    return _text!.paragraphs[first.paragraph].start + first.from;
  }

  int _pageFor(int offset) {
    var lo = 0, hi = _pages.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (_pageStart(_pages[mid]) <= offset) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// Lays the book out again (new text size or screen), keeping the place.
  Future<void> _repaginate() async {
    final text = _text, layout = _layout;
    if (text == null || layout == null) return;
    final run = ++_run;
    setState(() {
      _pages = const [];
      _complete = false;
      _progress = 0;
      _controller?.dispose();
      _controller = null;
    });
    await paginate(
      text,
      layout,
      cancelled: () => run != _run || !mounted,
      onProgress: (pages, fraction) {
        if (run != _run || !mounted) return;
        setState(() {
          _progress = fraction;
          _pages = pages;
          _complete = fraction >= 1;
          // Show the book as soon as the current page is laid out.
          if (_controller == null && pages.isNotEmpty && (_complete || _pageStart(pages.last) > _anchor)) {
            _page = _pageFor(_anchor);
            _controller = PageController(initialPage: _page);
            _save();
          }
        });
      },
    );
  }

  void _onPageChanged(int page) {
    setState(() => _page = page);
    _anchor = _pageStart(_pages[page]);
    _save();
  }

  void _save() {
    final length = _text?.length ?? 0;
    final start = _pages.isEmpty ? _anchor : _pageStart(_pages[_page]);
    final progress = length == 0 ? 0.0 : ((start + 1) / length).clamp(0.0, 1.0);
    _repo.savePosition(widget.book.id, start, _page == _pages.length - 1 && _complete ? 1 : progress);
  }

  PageLayout _layoutFor(BuildContext context, BoxConstraints constraints, double fontSize) {
    final theme = Theme.of(context);
    final body = DefaultTextStyle.of(context).style
        .merge(theme.textTheme.bodyLarge)
        .copyWith(fontSize: fontSize, height: 1.5, color: theme.colorScheme.onSurface);
    return PageLayout(
      size: Size(constraints.maxWidth - _padding.horizontal, constraints.maxHeight - _padding.vertical),
      body: body,
      heading: body.copyWith(fontSize: fontSize * 1.2, fontWeight: FontWeight.w700, height: 1.35),
      textScaler: MediaQuery.textScalerOf(context),
      paragraphGap: (fontSize * 0.6).roundToDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = ref.watch(settingsProvider.select((s) => s.readerFontSize));
    if (_error != null) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(32), child: Text('This book could not be opened.\n$_error')),
      );
    }
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layout = _layoutFor(context, constraints, fontSize);
              if (layout != _layout) {
                _layout = layout;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _repaginate();
                });
              }
              final controller = _controller;
              if (_text == null || controller == null) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(_text == null ? 'Opening the book…' : 'Laying out pages… ${(_progress * 100).round()}%'),
                    ],
                  ),
                );
              }
              return PageView.builder(
                controller: controller,
                itemCount: _pages.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, i) => Padding(
                  padding: _padding,
                  child: _PageText(
                    text: _text!,
                    page: _pages[i],
                    layout: layout,
                    lookup: _lookup,
                    source: widget.book.title,
                  ),
                ),
              );
            },
          ),
        ),
        _Footer(
          page: _page,
          pages: _pages.length,
          complete: _complete,
          onPrevious: _controller == null || _page == 0
              ? null
              : () => _controller!.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
          onNext: _controller == null || _page >= _pages.length - 1
              ? null
              : () => _controller!.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
        ),
      ],
    );
  }
}

/// One page: its paragraph slices in a selectable area with the book menu.
class _PageText extends StatelessWidget {
  const _PageText({
    required this.text,
    required this.page,
    required this.layout,
    required this.lookup,
    required this.source,
  });

  final BookText text;
  final BookPage page;
  final PageLayout layout;
  final SelectionLookup lookup;
  final String source;

  /// The sentence a selection comes from: searched in the visible text of
  /// the page, then completed from the whole paragraph.
  String? _sentenceOf(String selected) {
    for (final s in page.slices) {
      final paragraph = text.paragraphs[s.paragraph].text;
      final at = findWhole(paragraph.substring(0, s.to), selected, s.from);
      if (at >= 0) return sentenceAt(paragraph, at, selected.length);
    }
    return sentenceAround(_pageParagraphs, selected);
  }

  /// The whole paragraphs on this page (for a selection across paragraphs).
  String get _pageParagraphs =>
      {for (final s in page.slices) s.paragraph}.map((p) => text.paragraphs[p].text).join('\n');

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      onSelectionChanged: (content) => lookup.update(content?.plainText),
      // The menu's own context is gone once it hides: open dialogs from the page's.
      contextMenuBuilder: (menuContext, state) {
        return BookSelectionToolbar(
          anchors: state.contextMenuAnchors,
          lookup: lookup,
          baseItems: state.contextMenuButtonItems,
          hide: state.hideToolbar,
          onAddVocab: () {
            final selected = lookup.text;
            state.clearSelection();
            addSelectionAsVocab(context, selected, sentence: _sentenceOf(selected), source: source);
          },
          onAddConjugation: (verb) {
            state.clearSelection();
            addSelectionAsConjugation(context, verb, source: source);
          },
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, slice) in page.slices.indexed) ...[
            if (i > 0) SizedBox(height: layout.gapBefore(text.paragraphs[slice.paragraph])),
            Text(
              text.paragraphs[slice.paragraph].text.substring(slice.from, slice.to),
              style: text.paragraphs[slice.paragraph].heading ? layout.heading : layout.body,
              textScaler: layout.textScaler,
            ),
          ],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.page,
    required this.pages,
    required this.complete,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int pages;
  final bool complete;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = pages == 0 ? '' : 'Page ${page + 1} of ${complete ? pages : '…'}';
    return SafeArea(
      top: false,
      child: Row(
        children: [
          IconButton(tooltip: 'Previous page', onPressed: onPrevious, icon: const Icon(Icons.chevron_left)),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          IconButton(tooltip: 'Next page', onPressed: onNext, icon: const Icon(Icons.chevron_right)),
        ],
      ),
    );
  }
}
