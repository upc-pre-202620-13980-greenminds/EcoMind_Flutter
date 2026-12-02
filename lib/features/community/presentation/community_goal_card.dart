import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/community_goal_repository.dart';
import 'community_goal_view_model.dart';
import 'community_widgets.dart';

String _topicLabel(AppLocalizations l10n, String topic) => switch (topic) {
  'water' => l10n.goalFlowWater,
  'energy' => l10n.goalFlowEnergy,
  'recycle' => l10n.goalFlowRecycle,
  _ => topic,
};

String _goalError(AppLocalizations l10n, Object error) =>
    error is ApiException || error is FormatException
    ? communityError(error)
    : l10n.goalFlowError;

class CommunityGoalCard extends StatelessWidget {
  const CommunityGoalCard({super.key, required this.viewModel});

  final CommunityGoalViewModel viewModel;

  Future<void> _openCreate(BuildContext context) async {
    if (!viewModel.canCreate || viewModel.busy) return;
    viewModel.clearError();
    await showDialog<void>(
      context: context,
      builder: (_) => _CreateGoalDialog(viewModel: viewModel),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      final panel = viewModel.panel;
      final goal = panel?.goal;
      final busy = viewModel.busy;
      const green = Color(0xFF278449);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 26),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE4F5DA),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x30000000),
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Material(
                    color: Colors.white,
                    child: InkWell(
                      onTap: viewModel.toggleExpanded,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                viewModel.loading && panel == null
                                    ? l10n.goalFlowLoading
                                    : goal == null
                                    ? l10n.communityNoGoal
                                    : l10n.goalFlowTitle(
                                        goal.target,
                                        _topicLabel(l10n, goal.topic),
                                      ),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: green,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              viewModel.expanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              semanticLabel: viewModel.expanded
                                  ? l10n.goalFlowCollapse
                                  : l10n.goalFlowExpand,
                              color: green,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (viewModel.expanded)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          if (busy) const LinearProgressIndicator(),
                          if (goal != null) ...[
                            Text(
                              l10n.goalFlowProgress,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: goal.fraction,
                                minHeight: 16,
                                color: const Color(0xFF76AD4C),
                                backgroundColor: const Color(0xFFE6E6E6),
                              ),
                            ),
                            Row(
                              children: [
                                for (final percent in [25, 50, 75, 100])
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                goal.fraction * 100 >= percent
                                                ? communityPrimary
                                                : Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$percent%',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color:
                                                goal.fraction * 100 >= percent
                                                ? communityPrimary
                                                : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.goalFlowCount(
                                      goal.progress,
                                      goal.target,
                                    ),
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w700,
                                      color: green,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    l10n.goalFlowParticipants(
                                      goal.participants,
                                    ),
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (panel!.joined)
                              Text(
                                l10n.goalFlowJoined,
                                style: const TextStyle(color: green),
                              )
                            else if (panel.otherGoalActive)
                              Text(l10n.goalFlowOtherActive)
                            else if (viewModel.canJoin)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: FilledButton(
                                  onPressed: busy ? null : viewModel.join,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: green,
                                  ),
                                  child: Text(l10n.goalFlowJoin),
                                ),
                              ),
                          ] else if (panel != null) ...[
                            if (panel.otherGoalActive)
                              Text(l10n.goalFlowOtherActive),
                            if (viewModel.isTopicCommunity && panel.canCreate)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: FilledButton(
                                  onPressed: busy || !viewModel.canCreate
                                      ? null
                                      : () => _openCreate(context),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: green,
                                  ),
                                  child: Text(l10n.goalFlowCreate),
                                ),
                              ),
                          ],
                          if (viewModel.error != null)
                            Text(
                              _goalError(l10n, viewModel.error!),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: busy ? null : viewModel.refresh,
                              child: Text(l10n.goalFlowRefresh),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 38,
            child: Image.asset(
              'assets/images/world_peeking.png',
              width: 85,
              height: 30,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ],
      );
    },
  );
}

class _CreateGoalDialog extends StatefulWidget {
  const _CreateGoalDialog({required this.viewModel});
  final CommunityGoalViewModel viewModel;
  @override
  State<_CreateGoalDialog> createState() => _CreateGoalDialogState();
}

class _CreateGoalDialogState extends State<_CreateGoalDialog> {
  Future<void> _submit() async {
    final committed = await widget.viewModel.create();
    if (mounted && committed) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.viewModel,
    builder: (context, _) {
      final vm = widget.viewModel;
      final l10n = AppLocalizations.of(context);
      final panel = vm.panel;
      return PopScope(
        canPop: !vm.saving,
        child: AlertDialog(
          title: Text(l10n.goalFlowCreateTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(l10n.goalFlowChooseTopic),
                RadioGroup<CommunityGoalTopic>(
                  groupValue: vm.topic,
                  onChanged: (topic) {
                    if (topic != null && !vm.busy) vm.selectTopic(topic);
                  },
                  child: Column(
                    children: [
                      for (final topic in CommunityGoalTopic.values)
                        RadioListTile<CommunityGoalTopic>(
                          value: topic,
                          enabled: !vm.busy,
                          contentPadding: EdgeInsets.zero,
                          title: Text(_topicLabel(l10n, topic.name)),
                        ),
                    ],
                  ),
                ),
                if (panel != null)
                  Text(
                    l10n.goalFlowTargetPreview(
                      panel.memberCount,
                      panel.targetPreview,
                    ),
                  ),
                Text(l10n.goalFlowAutoJoin),
                if (vm.error != null)
                  Text(
                    _goalError(l10n, vm.error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (vm.busy) const LinearProgressIndicator(),
                if (panel == null && !vm.busy)
                  TextButton(
                    onPressed: vm.refresh,
                    child: Text(l10n.goalFlowRefresh),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: vm.saving ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.goalFlowCancel),
            ),
            FilledButton(
              onPressed: vm.busy || !vm.canCreate ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: communityGoalGreen,
              ),
              child: Text(l10n.goalFlowCreate),
            ),
          ],
        ),
      );
    },
  );
}
