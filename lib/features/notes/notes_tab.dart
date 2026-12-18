import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/user/user_db.dart';
import '../learning/list_widgets.dart';
import 'notes_repository.dart';

/// My learning → Notes: tabs of free text that save themselves.
class NotesTab extends ConsumerStatefulWidget {
  const NotesTab({super.key});

  @override
  ConsumerState<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends ConsumerState<NotesTab> {
  late final NotesRepository _repo = ref.read(notesRepositoryProvider);
  final _body = TextEditingController();
  final _focus = FocusNode();
  late final AppLifecycleListener _lifecycle;
  Timer? _saveTimer;
  int? _selected;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _flush, onPause: _flush, onDetach: _flush);
  }

  @override
  void dispose() {
    _flush();
    _lifecycle.dispose();
    _body.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _dirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _flush);
  }

  /// Saves the open tab if it changed.
  void _flush() {
    _saveTimer?.cancel();
    final id = _selected;
    if (!_dirty || id == null) return;
    _dirty = false;
    _repo.saveBody(id, _body.text);
  }

  void _select(NoteTab tab) {
    if (tab.id == _selected) return;
    _flush();
    setState(() {
      _selected = tab.id;
      _body.text = tab.body;
    });
  }

  Future<String?> _askTitle({required String title, String initial = ''}) async {
    final controller = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    final name = result?.trim();
    return name == null || name.isEmpty ? null : name;
  }

  Future<void> _add(int count) async {
    final name = await _askTitle(title: 'New tab', initial: count == 0 ? 'Notes' : 'Notes ${count + 1}');
    if (name == null) return;
    _flush();
    final id = await _repo.add(name);
    final tab = await _repo.tab(id);
    if (tab == null || !mounted) return;
    _select(tab);
    // Start writing in the new tab straight away.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  Future<void> _rename(NoteTab tab) async {
    final name = await _askTitle(title: 'Rename tab', initial: tab.title);
    if (name != null) await _repo.rename(tab.id, name);
  }

  Future<void> _delete(NoteTab tab) async {
    _flush();
    final saved = (await _repo.tab(tab.id)) ?? tab;
    await _repo.delete(tab.id);
    setState(() => _selected = null);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted “${tab.title}”'),
        // Undo is only offered briefly; the snack bar must not stay until tapped.
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: () => _repo.restore(saved)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = ref.watch(noteTabsProvider);
    return tabs.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (list) {
        if (list.isEmpty) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const EmptyMessage('No notes yet.\nKeep grammar notes, phrases or questions here.'),
              FilledButton.icon(onPressed: () => _add(0), icon: const Icon(Icons.add), label: const Text('Add a tab')),
            ],
          );
        }
        final current = list.where((t) => t.id == _selected).firstOrNull;
        if (current == null) {
          // First build, or the open tab was deleted: open the first one.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !list.any((t) => t.id == _selected)) _select(list.first);
          });
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tab in list)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(tab.title),
                                selected: tab.id == _selected,
                                onSelected: (_) => _select(tab),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(tooltip: 'New tab', onPressed: () => _add(list.length), icon: const Icon(Icons.add)),
                  if (current != null)
                    PopupMenuButton<String>(
                      tooltip: 'Tab options',
                      onSelected: (action) => action == 'rename' ? _rename(current) : _delete(current),
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'rename', child: Text('Rename tab')),
                        PopupMenuItem(value: 'delete', child: Text('Delete tab')),
                      ],
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: TextField(
                key: ValueKey(_selected),
                controller: _body,
                focusNode: _focus,
                onChanged: _onChanged,
                expands: true,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  hintText: 'Write anything: rules to remember, phrases, questions for your teacher…',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
