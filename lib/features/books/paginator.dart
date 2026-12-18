import 'package:material_ui/material_ui.dart';

import 'book_text.dart';

/// Part of a paragraph shown on a page: characters [from]–[to] of
/// paragraph [paragraph].
class PageSlice {
  const PageSlice(this.paragraph, this.from, this.to);

  final int paragraph;
  final int from;
  final int to;
}

class BookPage {
  const BookPage(this.slices);

  final List<PageSlice> slices;
}

/// The text styles and size a book is laid out with. Pages must be painted
/// with exactly these values, or lines would move between pages.
class PageLayout {
  const PageLayout({
    required this.size,
    required this.body,
    required this.heading,
    required this.textScaler,
    required this.paragraphGap,
  });

  final Size size;
  final TextStyle body;
  final TextStyle heading;
  final TextScaler textScaler;
  final double paragraphGap;

  double gapBefore(BookParagraph p) => p.heading ? paragraphGap * 2 : paragraphGap;

  @override
  bool operator ==(Object other) =>
      other is PageLayout &&
      other.size == size &&
      other.body == body &&
      other.heading == heading &&
      other.textScaler == textScaler &&
      other.paragraphGap == paragraphGap;

  @override
  int get hashCode => Object.hash(size, body, heading, textScaler, paragraphGap);
}

/// Splits [text] into pages that fit [layout]. Works in small steps so the
/// UI stays responsive; [onProgress] gets the pages so far. Returns null if
/// [cancelled] turns true.
Future<List<BookPage>?> paginate(
  BookText text,
  PageLayout layout, {
  void Function(List<BookPage> pages, double fraction)? onProgress,
  bool Function()? cancelled,
}) async {
  final width = layout.size.width;
  // A little slack against rounding differences between painter and widget.
  final height = layout.size.height - 2;
  final painter = TextPainter(textDirection: TextDirection.ltr, textScaler: layout.textScaler);
  final pages = <BookPage>[];
  var current = <PageSlice>[];
  var used = 0.0;
  final watch = Stopwatch()..start();

  void newPage() {
    if (current.isNotEmpty) pages.add(BookPage(current));
    current = [];
    used = 0;
  }

  for (var pi = 0; pi < text.paragraphs.length; pi++) {
    if (watch.elapsedMilliseconds > 12) {
      onProgress?.call(pages, pi / text.paragraphs.length);
      await Future<void>.delayed(Duration.zero);
      if (cancelled?.call() ?? false) return null;
      watch.reset();
    }
    final para = text.paragraphs[pi];
    final style = para.heading ? layout.heading : layout.body;
    // Keep a heading with the start of the next paragraph.
    if (para.heading && current.isNotEmpty && used > height * 0.75) newPage();
    var from = 0;
    while (from < para.text.length) {
      final gap = current.isEmpty ? 0.0 : layout.gapBefore(para);
      final available = height - used - gap;
      painter.text = TextSpan(text: para.text.substring(from), style: style);
      painter.layout(maxWidth: width);
      if (painter.height <= available) {
        current.add(PageSlice(pi, from, para.text.length));
        used += gap + painter.height;
        break;
      }
      final lines = painter.computeLineMetrics();
      var fit = 0;
      var h = 0.0;
      while (fit < lines.length && h + lines[fit].height <= available) {
        h += lines[fit].height;
        fit++;
      }
      // Avoid a lone first line at the bottom of a page, and never split headings.
      if ((fit < 2 && lines.length > 1 || para.heading) && current.isNotEmpty) {
        newPage();
        continue;
      }
      if (fit == 0) fit = 1;
      if (fit == lines.length) {
        current.add(PageSlice(pi, from, para.text.length));
        newPage();
        break;
      }
      final lastLine = lines[fit - 1];
      final probe = painter.getPositionForOffset(Offset(0, lastLine.baseline - lastLine.ascent / 2));
      var end = painter.getLineBoundary(probe).end;
      if (end <= 0) end = 1;
      final to = from + end;
      current.add(PageSlice(pi, from, to));
      newPage();
      from = to;
      while (from < para.text.length && para.text[from] == ' ') {
        from++;
      }
    }
  }
  newPage();
  painter.dispose();
  onProgress?.call(pages, 1);
  return pages;
}
