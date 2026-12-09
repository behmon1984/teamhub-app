import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/theme.dart';
import '../../spaces/ui/state_views.dart';
import '../data/progress_models.dart';
import '../data/progress_providers.dart';
import 'progress_strings.dart';
import 'progress_widgets.dart';

/// Bottom sheet that adds a blocked_by / blocks relation, picking from the
/// project's other work items.
Future<void> showRelationPicker(BuildContext context, WorkItem item) {
  final messenger = ScaffoldMessenger.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => RelationPicker(item: item, messenger: messenger),
  );
}

class RelationPicker extends ConsumerStatefulWidget {
  const RelationPicker({super.key, required this.item, this.messenger});

  final WorkItem item;

  /// Shows the failure message after the sheet is closed.
  final ScaffoldMessengerState? messenger;

  @override
  ConsumerState<RelationPicker> createState() => _RelationPickerState();
}

class _RelationPickerState extends ConsumerState<RelationPicker> {
  RelationType _type = RelationType.blockedBy;
  String _query = '';

  Future<void> _pick(WorkItem other) async {
    final notifier = ref.read(workItemProvider(widget.item.id).notifier);
    final messenger = widget.messenger;
    Navigator.of(context).pop();
    try {
      await notifier.addRelation(
        _type,
        WorkItemRef(
          id: other.id,
          title: other.title,
          stateGroup: other.stateGroup,
        ),
      );
    } catch (e) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            '${ProgressStrings.relationFailed}: ${apiErrorMessage(e)}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final all = ref.watch(allWorkItemsProvider(widget.item.projectId));
    final related = {
      widget.item.id,
      for (final r in widget.item.blockedBy) r.id,
      for (final r in widget.item.blocks) r.id,
    };
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ProgressStrings.pickWorkItem,
                    style: AppText.headlineSm.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SegmentedButton<RelationType>(
                    segments: [
                      ButtonSegment(
                        value: RelationType.blockedBy,
                        label: Text(ProgressStrings.blockedBy),
                      ),
                      ButtonSegment(
                        value: RelationType.blocks,
                        label: Text(ProgressStrings.blocks),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: ProgressStrings.searchWorkItems,
                    ),
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                ],
              ),
            ),
            Expanded(
              child: all.when(
                loading: () => const LoadingView(),
                error: (e, _) => ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(
                    allWorkItemsProvider(widget.item.projectId),
                  ),
                ),
                data: (items) {
                  final choices = [
                    for (final i in items)
                      if (!related.contains(i.id) &&
                          (_query.isEmpty || i.title.contains(_query)))
                        i,
                  ];
                  if (choices.isEmpty) {
                    return Center(
                      child: Text(
                        ProgressStrings.noPickable,
                        style: AppText.bodyMd.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: choices.length,
                    itemBuilder: (context, i) {
                      final c = choices[i];
                      return ListTile(
                        title: Text(c.title),
                        subtitle: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: StateChip(
                            group: c.stateGroup,
                            name: c.stateName,
                          ),
                        ),
                        onTap: () => _pick(c),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
