import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../data/content/lookup.dart';
import '../../data/services.dart';
import '../../data/user/user_db.dart';
import 'book_repository.dart';
import 'selection_menu.dart';

/// Reader for PDF books: the original pages with their page numbers. The
/// position is the page number.
class PdfBookView extends ConsumerStatefulWidget {
  const PdfBookView({super.key, required this.book});

  final Book book;

  @override
  ConsumerState<PdfBookView> createState() => _PdfBookViewState();
}

class _PdfBookViewState extends ConsumerState<PdfBookView> {
  late final BookRepository _repo = ref.read(bookRepositoryProvider);
  late final SelectionLookup _lookup = SelectionLookup(ref.read(contentDbProvider));
  final _controller = PdfViewerController();
  late int _page = widget.book.position < 1 ? 1 : widget.book.position;
  int? _pageCount;

  /// Text of the selected page part, to find the sentence of a selection.
  String _pageText = '';

  @override
  void dispose() {
    _lookup.dispose();
    super.dispose();
  }

  void _onPageChanged(int? page) {
    if (page == null || page == _page) return;
    setState(() => _page = page);
    _save();
  }

  void _save() {
    final count = _pageCount ?? 0;
    _repo.savePosition(widget.book.id, _page, count == 0 ? 0 : _page / count);
  }

  Future<void> _onSelection(PdfTextSelection selection) async {
    if (!selection.hasSelectedText) {
      _lookup.update(null);
      return;
    }
    final ranges = await selection.getSelectedTextRanges();
    if (ranges.isEmpty) return;
    _pageText = ranges.first.pageText.fullText.replaceAll(RegExp(r'-\r?\n'), '').replaceAll(RegExp(r'\s+'), ' ');
    _lookup.update(ranges.map((r) => r.text).join(' ').replaceAll(RegExp(r'\s+'), ' '));
  }

  Widget? _buildMenu(BuildContext menuContext, PdfViewerContextMenuBuilderParams params) {
    final delegate = params.textSelectionDelegate;
    if (!params.isTextSelectionEnabled || !delegate.hasSelectedText) return null;
    return Align(
      alignment: Alignment.topLeft,
      child: BookSelectionToolbar(
        anchors: TextSelectionToolbarAnchors(primaryAnchor: params.anchorA, secondaryAnchor: params.anchorB),
        lookup: _lookup,
        hide: params.dismissContextMenu,
        baseItems: [
          if (delegate.isCopyAllowed)
            ContextMenuButtonItem(
              type: ContextMenuButtonType.copy,
              onPressed: () {
                delegate.copyTextSelection();
                params.dismissContextMenu();
              },
            ),
          if (!delegate.isSelectingAllText)
            ContextMenuButtonItem(type: ContextMenuButtonType.selectAll, onPressed: delegate.selectAllText),
        ],
        onAddVocab: () async {
          final text = _lookup.text;
          final sentence = sentenceAround(_pageText, text);
          await delegate.clearTextSelection();
          if (mounted) await addSelectionAsVocab(context, text, sentence: sentence, source: widget.book.title);
        },
        onAddConjugation: (verb) async {
          await delegate.clearTextSelection();
          if (mounted) await addSelectionAsConjugation(context, verb, source: widget.book.title);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: PdfViewer.file(
            _repo.fileOf(widget.book).path,
            controller: _controller,
            initialPageNumber: _page,
            params: PdfViewerParams(
              backgroundColor: theme.colorScheme.surfaceContainerHigh,
              onViewerReady: (document, controller) {
                setState(() => _pageCount = document.pages.length);
                _save();
              },
              onPageChanged: _onPageChanged,
              textSelectionParams: PdfTextSelectionParams(onTextSelectionChange: _onSelection),
              buildContextMenu: _buildMenu,
              viewerOverlayBuilder: (context, size, handleLinkTap) => [
                PdfViewerScrollThumb(
                  controller: _controller,
                  orientation: ScrollbarOrientation.right,
                  thumbSize: const Size(44, 28),
                  thumbBuilder: (context, thumbSize, pageNumber, controller) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                    ),
                    child: Center(
                      child: Text(
                        '${pageNumber ?? ''}',
                        style: TextStyle(color: theme.colorScheme.onPrimary, fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ],
              errorBannerBuilder: (context, error, stackTrace, documentRef) => Center(
                child: Padding(padding: const EdgeInsets.all(32), child: Text('This PDF could not be opened.\n$error')),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _pageCount == null ? '' : 'Page $_page of $_pageCount',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      ],
    );
  }
}
