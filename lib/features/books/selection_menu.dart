import 'package:material_ui/material_ui.dart';

import '../../data/content/content_db.dart';
import '../../data/content/lookup.dart';
import '../learning/conj_list_tab.dart';
import '../learning/vocab_list_tab.dart';

/// Looks up the selected text as it changes, so the menu can offer
/// "Add conjugation" when the selection is a verb form.
class SelectionLookup extends ValueNotifier<VerbHit?> {
  SelectionLookup(this.db) : super(null);

  final ContentDb db;
  String _text = '';

  String get text => _text;

  void update(String? text) {
    final t = (text ?? '').trim();
    if (t == _text) return;
    _text = t;
    value = null;
    if (t.isEmpty || t.length > 60) return;
    findVerb(db, t).then((hit) {
      if (_text == t) value = hit;
    });
  }
}

/// The text selection toolbar of the reader: the usual buttons plus
/// "Add as vocab" and, for verb forms, "Add conjugation".
class BookSelectionToolbar extends StatelessWidget {
  const BookSelectionToolbar({
    super.key,
    required this.anchors,
    required this.lookup,
    required this.baseItems,
    required this.onAddVocab,
    required this.onAddConjugation,
    required this.hide,
  });

  final TextSelectionToolbarAnchors anchors;
  final SelectionLookup lookup;
  final List<ContextMenuButtonItem> baseItems;
  final VoidCallback onAddVocab;
  final void Function(VerbHit verb) onAddConjugation;
  final VoidCallback hide;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VerbHit?>(
      valueListenable: lookup,
      builder: (context, verb, _) => AdaptiveTextSelectionToolbar.buttonItems(
        anchors: anchors,
        buttonItems: [
          ContextMenuButtonItem(
            label: 'Add as vocab',
            onPressed: () {
              hide();
              onAddVocab();
            },
          ),
          if (verb != null)
            ContextMenuButtonItem(
              label: 'Add conjugation',
              onPressed: () {
                hide();
                onAddConjugation(verb);
              },
            ),
          ...baseItems,
        ],
      ),
    );
  }
}

/// Opens the "Add vocabulary" dialog for a selection from a book.
Future<void> addSelectionAsVocab(BuildContext context, String text, {String? sentence, required String source}) {
  return showDialog(
    context: context,
    builder: (_) =>
        AddVocabDialog(spanish: cleanSelection(text).isEmpty ? '' : _tidy(text), context: sentence, source: source),
  );
}

/// Opens the "Add a verb" dialog prefilled with the verb and tense found.
Future<void> addSelectionAsConjugation(BuildContext context, VerbHit hit, {required String source}) {
  return showDialog(
    context: context,
    builder: (_) => AddConjDialog(verb: hit.verb, tense: hit.tense, source: source),
  );
}

/// The selection without surrounding punctuation. A leading capital, usually
/// from the start of a sentence ("Llegó"), is lowered; all-capital words keep it.
String _tidy(String text) {
  final s = text
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true), '');
  if (s.length > 1 && s[1] == s[1].toLowerCase()) return s[0].toLowerCase() + s.substring(1);
  return s;
}
