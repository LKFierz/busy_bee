import 'package:material_ui/material_ui.dart';

import '../../core/normalize.dart';
import '../../core/srs.dart';
import 'today_header.dart';

/// "new", "due", "in 3 days".
class DueChip extends StatelessWidget {
  const DueChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (label) {
      'new' => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      'due' => (scheme.primaryContainer, scheme.onPrimaryContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 12)),
    );
  }
}

/// Red background behind a swipe-to-delete row.
class DeleteBackground extends StatelessWidget {
  const DeleteBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }
}

/// Centered hint for an empty list.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );
}

/// The ⋮ button on a card row: Edit or Remove.
class CardMenuButton extends StatelessWidget {
  const CardMenuButton({super.key, required this.onEdit, required this.onRemove});

  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: 'Edit or remove',
    onSelected: (action) => action(),
    itemBuilder: (context) => [
      PopupMenuItem(
        value: onEdit,
        child: const Row(children: [Icon(Icons.edit_outlined), SizedBox(width: 12), Text('Edit')]),
      ),
      PopupMenuItem(
        value: onRemove,
        child: const Row(children: [Icon(Icons.delete_outline), SizedBox(width: 12), Text('Remove')]),
      ),
    ],
  );
}

/// A + button that opens a menu of [items] above it, lined up with its right
/// edge.
class FabMenu extends StatelessWidget {
  const FabMenu({super.key, required this.tooltip, required this.items});

  final String tooltip;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    // A menu that doesn't fit beside its button is pushed against the screen
    // edge. Laid out right to left, it starts at the button's right edge and
    // grows to the left instead; its items keep the app's direction.
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MenuAnchor(
        menuChildren: [for (final item in items) Directionality(textDirection: direction, child: item)],
        builder: (context, menu, _) => FloatingActionButton(
          tooltip: tooltip,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

/// Opens a card's details with Edit and Remove buttons. The chosen action
/// runs after the sheet has closed, with the caller's context.
Future<void> showCardSheet(
  BuildContext context, {
  required WidgetBuilder builder,
  required VoidCallback onEdit,
  required VoidCallback onRemove,
}) async {
  final action = await showModalBottomSheet<VoidCallback>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) {
      final scheme = Theme.of(sheet).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              builder(sheet),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                      onPressed: () => Navigator.pop(sheet, onRemove),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Remove'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(sheet, onEdit),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  action?.call();
}

/// "From Cuentos · Practised 4× · missed 1× · next: in 7 days". A new card
/// that was practised says "still new": it counts as new until answered right.
String cardFacts({
  String? source,
  required int reviews,
  required int lapses,
  required int? dueDay,
  required bool fresh,
  required DateTime? lastReviewed,
}) => [
  if (source != null) 'From $source',
  reviews == 0 ? 'Not practised yet' : 'Practised $reviews×',
  if (lapses > 0) 'missed $lapses×',
  if (fresh && reviews > 0) 'still new',
  'next: ${dueLabel(dueDay, dayNumber(), fresh: fresh, lastReviewed: lastReviewed)}',
].join(' · ');

/// Whether [text] contains [query], ignoring case and accents.
bool matchesQuery(String text, String query) =>
    stripAccents(text.toLowerCase()).contains(stripAccents(query.trim().toLowerCase()));

/// Above a card list: "12 words" and a search button that opens a search field.
class ListToolbar extends StatefulWidget {
  const ListToolbar({super.key, required this.label, required this.hint, required this.onQuery});

  /// "12 words", or "3 of 12 words" while searching.
  final String label;
  final String hint;
  final ValueChanged<String> onQuery;

  @override
  State<ListToolbar> createState() => _ListToolbarState();
}

class _ListToolbarState extends State<ListToolbar> {
  final _controller = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() {
    _controller.clear();
    widget.onQuery('');
    setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_searching) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: widget.onQuery,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            isDense: true,
            hintText: widget.hint,
            helperText: widget.label,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(tooltip: 'Close search', onPressed: _close, icon: const Icon(Icons.close)),
            border: const OutlineInputBorder(),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.label,
              style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: () => setState(() => _searching = true),
            icon: const Icon(Icons.search),
          ),
        ],
      ),
    );
  }
}
