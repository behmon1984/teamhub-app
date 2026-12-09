import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../media/data/media_models.dart';
import '../../media/ui/voice_note_tile.dart';
import '../../media/ui/voice_record_button.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../../../ui/l10n.dart';
import '../data/notes_models.dart';
import '../data/notes_providers.dart';
import '../data/week_utils.dart';

/// Route of the notes & to-dos screen.
const notesPath = '/notes';

/// Strings of the notes feature.
abstract final class NotesStrings {
  static String get title => l10n.notesTitle;
  static String get actionTooltip => l10n.notesActionTooltip;
  static String get todosTitle => l10n.notesTodosTitle;
  static String get notesTitle => l10n.notesNotesTitle;
  static String get addTodo => l10n.notesAddTodo;
  static String get todoHint => l10n.notesTodoHint;
  static String get noTodos => l10n.notesNoTodos;
  static String get noNotes => l10n.notesNoNotes;
  static String get today => l10n.notesToday;
  static String get prevWeek => l10n.notesPrevWeek;
  static String get nextWeek => l10n.notesNextWeek;
  static String get edit => l10n.notesEdit;
  static String get delete => l10n.notesDelete;
  static String get moveDay => l10n.notesMoveDay;
  static String get save => l10n.notesSave;
  static String get cancel => l10n.notesCancel;
  static String get newNote => l10n.notesNewNote;
  static String get editNote => l10n.notesEditNote;
  static String get noteTitleHint => l10n.notesNoteTitleHint;
  static String get noteBodyHint => l10n.notesNoteBodyHint;
  static String get toTask => l10n.notesToTask;
  static String get chooseProject => l10n.notesChooseProject;
  static String get kind => l10n.notesKind;
  static String get kindTask => l10n.notesKindTask;
  static String get kindBug => l10n.notesKindBug;
  static String get create => l10n.notesCreate;
  static String get created => l10n.notesCreated;
  static String get openWorkItem => l10n.notesOpenWorkItem;
  static String get noProjects => l10n.notesNoProjects;
  static String get failed => l10n.notesFailed;
  static String get loadMore => l10n.notesLoadMore;
  static String get confirmDelete => l10n.notesConfirmDelete;
}

/// Header icon opening `/notes` (add to `shellActions`).
class NotesAction extends StatelessWidget {
  const NotesAction({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('notes-action'),
    tooltip: NotesStrings.actionTooltip,
    onPressed: () => context.push(notesPath),
    icon: const Icon(Symbols.edit_note),
  );
}

/// `/notes`: week planner (Saturday first) + private notes.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key, this.today});

  /// Overrides "today" (tests).
  final DateTime? today;

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  late final DateTime _today = dayOf(widget.today ?? DateTime.now());
  late DateTime _weekStart = weekStart(_today);
  late DateTime _selected = _today;
  final _todoText = TextEditingController();

  @override
  void dispose() {
    _todoText.dispose();
    super.dispose();
  }

  void _toast(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  void _shiftWeek(int weeks) => setState(() {
    _weekStart = DateTime(
      _weekStart.year,
      _weekStart.month,
      _weekStart.day + 7 * weeks,
    );
    _selected = _weekStart;
  });

  String get _weekKey => apiDate(_weekStart);

  Future<void> _addTodo() async {
    final text = _todoText.text.trim();
    if (text.isEmpty) return;
    try {
      await ref
          .read(todosRepositoryProvider)
          .create(TodoWrite(text: text, date: apiDate(_selected), done: false));
      _todoText.clear();
      ref.invalidate(todosWeekProvider);
    } catch (_) {
      _toast(NotesStrings.failed);
    }
  }

  Future<void> _patchTodo(Todo t, TodoWrite w) async {
    try {
      await ref.read(todosRepositoryProvider).update(t.id, w);
      ref.invalidate(todosWeekProvider);
    } catch (_) {
      _toast(NotesStrings.failed);
    }
  }

  Future<void> _deleteTodo(Todo t) async {
    try {
      await ref.read(todosRepositoryProvider).delete(t.id);
      ref.invalidate(todosWeekProvider);
    } catch (_) {
      _toast(NotesStrings.failed);
    }
  }

  Future<void> _editTodo(Todo t) async {
    final c = TextEditingController(text: t.text);
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(NotesStrings.edit),
        content: TextField(key: const Key('todo-edit-field'), controller: c),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(NotesStrings.cancel),
          ),
          FilledButton(
            key: const Key('todo-edit-save'),
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: Text(NotesStrings.save),
          ),
        ],
      ),
    );
    c.dispose();
    if (text != null && text.isNotEmpty && text != t.text) {
      await _patchTodo(t, TodoWrite(text: text));
    }
  }

  Future<void> _moveTodo(Todo t) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: parseApiDate(t.date),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) await _patchTodo(t, TodoWrite(date: apiDate(picked)));
  }

  Future<void> _openEditor([Note? note]) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => NoteEditor(note: note),
    );
  }

  Future<void> _convert(Note note) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ConvertNoteSheet(note: note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final todosAsync = ref.watch(todosWeekProvider(_weekKey));
    final notesAsync = ref.watch(notesProvider);
    final days = weekDays(_weekStart);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: Text(NotesStrings.title)),
      floatingActionButton: FloatingActionButton(
        key: const Key('notes-add'),
        tooltip: NotesStrings.newNote,
        onPressed: () => _openEditor(),
        child: const Icon(Symbols.edit_note),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todosWeekProvider);
          ref.invalidate(notesProvider);
          await ref.read(notesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.base),
          children: [
            _WeekHeader(
              weekStart: _weekStart,
              onPrev: () => _shiftWeek(-1),
              onNext: () => _shiftWeek(1),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (final d in days)
                  Expanded(
                    child: _DayChip(
                      day: d,
                      selected: d == _selected,
                      isToday: d == _today,
                      onTap: () => setState(() => _selected = d),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _sectionTitle(Symbols.checklist, NotesStrings.todosTitle, colors),
            const SizedBox(height: AppSpacing.sm),
            _todoInput(),
            const SizedBox(height: AppSpacing.sm),
            todosAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: LoadingView(),
              ),
              error: (e, _) => SizedBox(
                height: 240,
                child: ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(todosWeekProvider),
                ),
              ),
              data: (all) {
                final key = apiDate(_selected);
                final list = [
                  for (final t in all)
                    if (t.date == key) t,
                ];
                if (list.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Center(
                      child: Text(
                        NotesStrings.noTodos,
                        style: AppText.bodyMd.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final t in list)
                      _TodoTile(
                        todo: t,
                        onToggle: () => _patchTodo(t, TodoWrite(done: !t.done)),
                        onEdit: () => _editTodo(t),
                        onMove: () => _moveTodo(t),
                        onDelete: () => _deleteTodo(t),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            _sectionTitle(
              Symbols.sticky_note_2,
              NotesStrings.notesTitle,
              colors,
            ),
            const SizedBox(height: AppSpacing.sm),
            _notes(notesAsync, colors),
            const SizedBox(height: 72),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String text, AppColors colors) => Row(
    children: [
      Icon(icon, size: 20, color: colors.brand),
      const SizedBox(width: AppSpacing.sm),
      Text(text, style: AppText.headlineSm.copyWith(color: colors.textPrimary)),
    ],
  );

  Widget _todoInput() => Row(
    children: [
      Expanded(
        child: TextField(
          key: const Key('todo-input'),
          controller: _todoText,
          onSubmitted: (_) => _addTodo(),
          decoration: InputDecoration(hintText: NotesStrings.todoHint),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      IconButton.filled(
        key: const Key('todo-add'),
        tooltip: NotesStrings.addTodo,
        onPressed: _addTodo,
        icon: const Icon(Symbols.add),
      ),
    ],
  );

  Widget _notes(AsyncValue<NotesState> async, AppColors colors) {
    if (async.hasError && !async.hasValue) {
      return SizedBox(
        height: 240,
        child: ErrorView(
          error: async.error!,
          onRetry: () => ref.invalidate(notesProvider),
        ),
      );
    }
    if (!async.hasValue) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: LoadingView(),
      );
    }
    final s = async.requireValue;
    if (s.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Text(
            NotesStrings.noNotes,
            style: AppText.bodyMd.copyWith(color: colors.textSecondary),
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final n in s.items)
          _NoteCard(
            note: n,
            onEdit: () => _openEditor(n),
            onConvert: () => _convert(n),
            onDelete: () async {
              try {
                await ref.read(notesProvider.notifier).deleteNote(n.id);
              } catch (_) {
                _toast(NotesStrings.failed);
              }
            },
          ),
        if (s.hasMore)
          TextButton(
            key: const Key('notes-load-more'),
            onPressed: () => ref
                .read(notesProvider.notifier)
                .loadMore()
                .catchError((_) => _toast(NotesStrings.failed)),
            child: Text(NotesStrings.loadMore),
          ),
      ],
    );
  }
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({
    required this.weekStart,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime weekStart;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final end = DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
    final label = weekRangeLabel(weekStart, end);
    return Row(
      children: [
        IconButton(
          key: const Key('week-prev'),
          tooltip: NotesStrings.prevWeek,
          onPressed: onPrev,
          // Chevrons mirror themselves in RTL: previous points to the start.
          icon: const Icon(Symbols.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            key: const Key('week-label'),
            textAlign: TextAlign.center,
            style: AppText.headlineSm.copyWith(color: colors.textPrimary),
          ),
        ),
        IconButton(
          key: const Key('week-next'),
          tooltip: NotesStrings.nextWeek,
          onPressed: onNext,
          icon: const Icon(Symbols.chevron_right),
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fg = selected ? colors.background : colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? colors.brand : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: InkWell(
          key: Key('day-${apiDate(day)}'),
          borderRadius: BorderRadius.circular(AppRadii.xl),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: isToday && !selected
                  ? Border.all(color: colors.borderBrand)
                  : null,
            ),
            child: Column(
              children: [
                Text(
                  weekdayLetters[weekdayIndex(day)],
                  style: AppText.bodySm.copyWith(color: fg),
                ),
                Text(
                  dayOfMonthLabel(day),
                  style: AppText.headlineSm.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    required this.todo,
    required this.onToggle,
    required this.onEdit,
    required this.onMove,
    required this.onDelete,
  });

  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          Checkbox(
            key: Key('todo-check-${todo.id}'),
            value: todo.done,
            onChanged: (_) => onToggle(),
          ),
          Expanded(
            child: Text(
              todo.text,
              style: AppText.bodyMd.copyWith(
                color: todo.done ? colors.textMuted : colors.textPrimary,
                decoration: todo.done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          PopupMenuButton<String>(
            key: Key('todo-menu-${todo.id}'),
            onSelected: (v) => switch (v) {
              'edit' => onEdit(),
              'move' => onMove(),
              _ => onDelete(),
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(NotesStrings.edit)),
              PopupMenuItem(value: 'move', child: Text(NotesStrings.moveDay)),
              PopupMenuItem(value: 'delete', child: Text(NotesStrings.delete)),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.onEdit,
    required this.onConvert,
    required this.onDelete,
  });

  final Note note;
  final VoidCallback onEdit;
  final VoidCallback onConvert;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title = note.title;
    return Container(
      key: Key('note-${note.id}'),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (title != null && title.isNotEmpty)
                Expanded(
                  child: Text(
                    title,
                    style: AppText.labelCode.copyWith(color: colors.brand),
                  ),
                )
              else
                const Spacer(),
              Text(
                formatRelativeTime(note.createdAt),
                style: AppText.bodySm.copyWith(color: colors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (note.body.isNotEmpty)
            Text(
              note.body,
              style: AppText.bodyMd.copyWith(color: colors.textPrimary),
            ),
          if (note.voice != null) ...[
            const SizedBox(height: AppSpacing.sm),
            VoiceNoteTile(voiceId: note.voice!.id, initial: note.voice),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              TextButton.icon(
                key: Key('note-convert-${note.id}'),
                onPressed: onConvert,
                icon: const Icon(Symbols.rocket_launch, size: 16),
                label: Text(NotesStrings.toTask),
              ),
              const Spacer(),
              IconButton(
                key: Key('note-edit-${note.id}'),
                tooltip: NotesStrings.edit,
                onPressed: onEdit,
                icon: const Icon(Symbols.edit, size: 18),
              ),
              IconButton(
                key: Key('note-delete-${note.id}'),
                tooltip: NotesStrings.delete,
                onPressed: onDelete,
                icon: const Icon(Symbols.delete, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Create / edit sheet: title, text and a voice recording (`note` context).
/// NoteWrite has no attachment field, so no file attachments are offered.
class NoteEditor extends ConsumerStatefulWidget {
  const NoteEditor({super.key, this.note});

  final Note? note;

  @override
  ConsumerState<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<NoteEditor> {
  late final _title = TextEditingController(text: widget.note?.title ?? '');
  late final _body = TextEditingController(text: widget.note?.body ?? '');
  String? _voiceId;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (body.isEmpty && _voiceId == null && widget.note?.voice == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final w = NoteWrite(
      title: title.isEmpty ? null : title,
      body: body,
      voiceId: _voiceId,
    );
    try {
      final c = ref.read(notesProvider.notifier);
      final n = widget.note;
      if (n == null) {
        await c.create(w);
      } else {
        await c.updateNote(n.id, w);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = apiErrorMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.base,
        0,
        AppSpacing.base,
        AppSpacing.base + inset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.note == null
                  ? NotesStrings.newNote
                  : NotesStrings.editNote,
              style: AppText.headlineSm,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('note-title'),
              controller: _title,
              decoration: InputDecoration(hintText: NotesStrings.noteTitleHint),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const Key('note-body'),
              controller: _body,
              minLines: 4,
              maxLines: 10,
              maxLength: 50000,
              decoration: InputDecoration(hintText: NotesStrings.noteBodyHint),
            ),
            const SizedBox(height: AppSpacing.sm),
            VoiceRecordButton(
              voiceContext: VoiceContext.note,
              onUploaded: (VoiceNote v) {
                setState(() => _voiceId = v.id);
                final t = v.transcript;
                if (t != null && t.isNotEmpty) {
                  _body.text = _body.text.isEmpty ? t : '${_body.text}\n$t';
                }
              },
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  _error!,
                  key: const Key('note-error'),
                  style: AppText.bodySm.copyWith(
                    color: context.appColors.statusCritical,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const Key('note-save'),
              onPressed: _saving ? null : _save,
              child: Text(NotesStrings.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Convert to task": pick project + kind, create, then show the work item.
class ConvertNoteSheet extends ConsumerStatefulWidget {
  const ConvertNoteSheet({super.key, required this.note});

  final Note note;

  @override
  ConsumerState<ConvertNoteSheet> createState() => _ConvertNoteSheetState();
}

class _ConvertNoteSheetState extends ConsumerState<ConvertNoteSheet> {
  String? _projectId;
  NoteWorkItemKind _kind = NoteWorkItemKind.task;
  bool _busy = false;
  String? _error;
  WorkItemRef? _result;

  Future<void> _submit() async {
    final pid = _projectId;
    if (pid == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ref0 = await ref
          .read(notesRepositoryProvider)
          .toWorkItem(
            widget.note.id,
            NoteToWorkItem(projectId: pid, kind: _kind),
          );
      if (mounted) setState(() => _result = ref0);
    } catch (e) {
      if (mounted) _error = apiErrorMessage(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final space = ref.watch(currentSpaceProvider).value;
    final AsyncValue<List<Project>> projects = space == null
        ? const AsyncData(<Project>[])
        : ref.watch(projectsProvider(space.id));
    final result = _result;

    Widget content;
    if (result != null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${NotesStrings.created} ${result.title}',
            key: const Key('convert-result'),
            style: AppText.bodyMd,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const Key('convert-open'),
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              router.push(result.path);
            },
            child: Text(NotesStrings.openWorkItem),
          ),
        ],
      );
    } else {
      content = projects.when(
        loading: () => const SizedBox(height: 120, child: LoadingView()),
        error: (e, _) => SizedBox(
          height: 160,
          child: ErrorView(
            error: e,
            onRetry: () => ref.invalidate(projectsProvider),
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Text(NotesStrings.noProjects);
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                key: const Key('convert-project'),
                initialValue: _projectId,
                decoration: InputDecoration(
                  labelText: NotesStrings.chooseProject,
                ),
                items: [
                  for (final p in list)
                    DropdownMenuItem<String>(value: p.id, child: Text(p.name)),
                ],
                onChanged: (v) => setState(() => _projectId = v),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<NoteWorkItemKind>(
                key: const Key('convert-kind'),
                segments: [
                  ButtonSegment(
                    value: NoteWorkItemKind.task,
                    label: Text(NotesStrings.kindTask),
                  ),
                  ButtonSegment(
                    value: NoteWorkItemKind.bug,
                    label: Text(NotesStrings.kindBug),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (s) => setState(() => _kind = s.first),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    _error!,
                    key: const Key('convert-error'),
                    style: AppText.bodySm.copyWith(
                      color: colors.statusCritical,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                key: const Key('convert-submit'),
                onPressed: _busy || _projectId == null ? null : _submit,
                child: Text(NotesStrings.create),
              ),
            ],
          );
        },
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.base,
        0,
        AppSpacing.base,
        AppSpacing.base + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(NotesStrings.toTask, style: AppText.headlineSm),
          const SizedBox(height: AppSpacing.md),
          content,
        ],
      ),
    );
  }
}
