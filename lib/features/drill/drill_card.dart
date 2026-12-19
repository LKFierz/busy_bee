import 'package:material_ui/material_ui.dart';

import '../../core/answer_checker.dart';
import '../../theme.dart';
import 'drill_item.dart';

/// Shows one question, checks the typed answer and gives feedback.
///
/// A typo (1–2 letters off) or a word from a switched-off region gets one
/// more try. [onDone] is called with the final result when the learner moves
/// on; [afterAnswer] can add actions below the feedback (e.g. "Add to My
/// learning?").
class DrillCard extends StatefulWidget {
  const DrillCard({
    super.key,
    required this.item,
    required this.onDone,
    this.afterAnswer,
    this.nextLabel,
    this.autofocus = true,
  });

  final DrillItem item;
  final void Function(bool correct) onDone;
  final Widget Function(BuildContext context, bool correct)? afterAnswer;

  /// The label of the button that moves on, by whether the answer counts as
  /// right; 'Next' when not given.
  final String Function(bool correct)? nextLabel;

  /// Whether the answer field takes focus (and opens the keyboard) at once.
  final bool autofocus;

  @override
  State<DrillCard> createState() => _DrillCardState();
}

class _DrillCardState extends State<DrillCard> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _nextFocus = FocusNode();
  CheckResult? _result;
  bool _retried = false;
  bool _finished = false;
  bool _correct = false;
  bool _overridden = false;

  DrillItem get item => widget.item;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _nextFocus.dispose();
    super.dispose();
  }

  void _check() {
    if (_finished) return _next();
    if (_controller.text.trim().isEmpty) return;
    final r = AnswerChecker.check(
      input: _controller.text,
      accepted: item.accepted,
      language: item.answerLanguage,
      otherRegion: item.otherRegion,
      dropLeading: item.dropLeading,
    );
    setState(() {
      _result = r;
      if (r.canRetry && !_retried) {
        _retried = true;
        _controller.selection = TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
        _focus.requestFocus();
        return;
      }
      _finished = true;
      _correct = r.accepted;
    });
    if (_finished) _focusNext();
  }

  /// After answering, Enter (hardware keyboard) moves on.
  void _focusNext() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _nextFocus.requestFocus();
  });

  void _giveUp() {
    setState(() {
      _result = const CheckResult(Verdict.wrong);
      _finished = true;
      _correct = false;
    });
    _focusNext();
  }

  void _overrule() => setState(() {
    _overridden = true;
    _correct = true;
  });

  void _next() => widget.onDone(_correct);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 0,
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.kindLabel, style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary)),
                  const SizedBox(height: 8),
                  SelectableText(
                    item.prompt,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (item.promptDetail != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      item.promptDetail!,
                      style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                  if (item.context != null) ...[
                    const SizedBox(height: 12),
                    Text('“${item.context}”', style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            readOnly: _finished,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.none,
            onSubmitted: (_) => _check(),
            decoration: InputDecoration(
              labelText: item.instruction,
              prefixText: item.inputPrefix == null ? null : '${item.inputPrefix} ',
              suffixIcon: _finished
                  ? Icon(_correct ? Icons.check_circle : Icons.cancel, color: _correct ? scheme.correct : scheme.error)
                  : null,
            ),
          ),
          if (_result != null) ...[const SizedBox(height: 12), _feedback(context)],
          if (_finished && widget.afterAnswer != null) widget.afterAnswer!(context, _correct),
          if (_finished) ...[const SizedBox(height: 12), _solution(context)],
          const SizedBox(height: 16),
          Row(
            children: [
              if (!_finished) TextButton(onPressed: _giveUp, child: const Text('Show answer')),
              if (_finished && !_correct) TextButton(onPressed: _overrule, child: const Text('I was right')),
              const Spacer(),
              FilledButton.icon(
                focusNode: _nextFocus,
                onPressed: _finished ? _next : _check,
                icon: Icon(_finished ? Icons.arrow_forward : Icons.check),
                label: Text(_finished ? widget.nextLabel?.call(_correct) ?? 'Next' : 'Check'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _feedback(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = _result!;
    final (Color bg, Color fg, IconData icon, String text) = switch (r.verdict) {
      _ when _overridden => (scheme.primaryContainer, scheme.onPrimaryContainer, Icons.check, 'Counted as right.'),
      Verdict.correct => (scheme.primaryContainer, scheme.onPrimaryContainer, Icons.check, 'Correct!'),
      Verdict.accent => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.check,
        'Correct — mind the accent: ${r.closest}',
      ),
      Verdict.typo when !_finished => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        Icons.edit,
        'Almost! Check the spelling and try again.',
      ),
      Verdict.otherRegion when !_finished => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        Icons.public,
        '“${r.closest}” is used in ${item.otherRegionLabel ?? 'another region'}. Try again.',
      ),
      _ => (scheme.errorContainer, scheme.onErrorContainer, Icons.close, 'Not quite.'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: fg, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _solution(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Answer', style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 4),
        SelectableText(item.solution, style: theme.textTheme.titleLarge),
        if (item.tenseRow.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TenseTable(rows: item.tenseRow, highlight: item.accepted.join(' / ')),
        ],
        if (item.meanings.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('All meanings', style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          MeaningList(meanings: item.meanings),
        ],
      ],
    );
  }
}

class _TenseTable extends StatelessWidget {
  const _TenseTable({required this.rows, required this.highlight});

  final List<(String, String)> rows;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Table(
      columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
      children: [
        for (final (person, form) in rows)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 4),
                child: Text(
                  person,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  form,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: form == highlight ? FontWeight.bold : FontWeight.normal,
                    color: form == highlight ? theme.colorScheme.primary : null,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Dictionary meanings, grouped by part of speech. Meanings from a region that
/// is switched off are greyed out.
class MeaningList extends StatelessWidget {
  const MeaningList({super.key, required this.meanings, this.limit = 12});

  final List<Meaning> meanings;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shown = meanings.take(limit).toList();
    final children = <Widget>[];
    String? pos;
    var n = 0;
    for (final m in shown) {
      if (m.pos != pos) {
        pos = m.pos;
        n = 0;
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 2),
            child: Text(m.pos, style: theme.textTheme.labelMedium?.copyWith(color: scheme.tertiary)),
          ),
        );
      }
      n++;
      final dim = !m.inRegion || m.rare;
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$n. '),
                TextSpan(text: m.gloss),
                if (m.labels.isNotEmpty)
                  TextSpan(
                    text: '  (${m.labels})',
                    style: TextStyle(color: scheme.onSurfaceVariant, fontStyle: FontStyle.italic),
                  ),
              ],
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dim ? scheme.onSurfaceVariant.withValues(alpha: 0.7) : null,
            ),
          ),
        ),
      );
    }
    if (meanings.length > limit) {
      children.add(Text('+ ${meanings.length - limit} more', style: theme.textTheme.bodySmall));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
