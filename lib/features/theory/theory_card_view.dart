import 'package:material_ui/material_ui.dart';

import 'theory_repository.dart';

/// Turns `**bold**` markup into text spans.
List<InlineSpan> markupSpans(String text, {TextStyle? bold}) {
  final parts = text.split('**');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty)
        TextSpan(
          text: parts[i],
          style: i.isOdd ? (bold ?? const TextStyle(fontWeight: FontWeight.w700)) : null,
        ),
  ];
}

/// One theory card: title, explanation, optional table and examples.
class TheoryCardView extends StatelessWidget {
  const TheoryCardView({super.key, required this.card});

  final TheoryCardData card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(card.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  children: markupSpans(
                    card.body,
                    bold: TextStyle(fontWeight: FontWeight.w700, color: scheme.primary),
                  ),
                ),
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
              if (card.table case final table?) ...[const SizedBox(height: 20), TheoryTableView(table: table)],
              if (card.examples.isNotEmpty) ...[
                const SizedBox(height: 20),
                for (final example in card.examples) _ExampleTile(example: example),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({required this.example});

  final TheoryExample example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: scheme.tertiary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(example.spanish, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          Text(
            example.english,
            style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// A compact grid. Tables of short forms keep their natural column widths and
/// shrink to fit if they are too wide; tables with longer text wrap instead.
class TheoryTableView extends StatelessWidget {
  const TheoryTableView({super.key, required this.table});

  final TheoryTable table;

  static const _longCell = 24;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodyMedium!;
    final wraps = table.rows.any((row) => row.any((cell) => cell.length > _longCell));

    Widget cell(String text, {bool header = false, bool label = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Text(
        text,
        style: header
            ? style.copyWith(fontWeight: FontWeight.w700, color: scheme.primary)
            : label
            ? style.copyWith(color: scheme.onSurfaceVariant)
            : style,
      ),
    );

    final grid = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: wraps
          ? {0: const IntrinsicColumnWidth(), for (var c = 1; c < table.columns; c++) c: const FlexColumnWidth()}
          : null,
      defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
      border: TableBorder(horizontalInside: BorderSide(color: scheme.outlineVariant, width: 0.5)),
      children: [
        if (table.hasHeader)
          TableRow(
            decoration: BoxDecoration(color: scheme.primaryContainer.withValues(alpha: 0.5)),
            children: [for (final h in table.header) cell(h, header: true)],
          ),
        for (final row in table.rows)
          TableRow(
            children: [
              for (var c = 0; c < table.columns; c++)
                cell(c < row.length ? row[c] : '', label: c == 0 && table.columns > 2),
            ],
          ),
      ],
    );

    final framed = DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(8), child: grid),
    );
    if (wraps) return framed;
    // Fill the card; a table that is a little too wide is scaled down to fit.
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: framed,
        ),
      ),
    );
  }
}
