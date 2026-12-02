import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_state.dart';
import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/minigames/collect_waste_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_party_panel.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_failure.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class QuestDetailsPage extends StatefulWidget {
  const new({super.key, required this.viewModel});
  final QuestDetailsViewModel viewModel;
  @override
  State<QuestDetailsPage> createState() => _QuestDetailsPageState();
}

class _QuestDetailsPageState extends State<QuestDetailsPage> {
  late final viewModel = widget.viewModel;
  QuestStage get _stage => viewModel.state.stage;
  QuestDetails? get _details => viewModel.state.details;
  FamilyPlanExecution? get _familyExecution => viewModel.familyExecution;
  bool get _busy => viewModel.state.isBusy;
  bool get _error => viewModel.state.error != null;
  Object? get _failure => viewModel.failure;
  bool get _finishAttempted => viewModel.state.finishAttempted;
  ({int activityId, bool checked})? get _pendingCheck =>
      viewModel.state.pendingCheck;
  bool get _canWrite => viewModel.canWrite;
  bool get _supportsActivities => viewModel.supportsActivities;
  String _answer(QuestActivity activity) => viewModel.answer(activity);
  bool _validAnswer(QuestActivity activity) => viewModel.validAnswer(activity);
  Future<void> _start() => viewModel.start();
  Future<void> _retry() => viewModel.retry();
  Future<void> _submit(int id, Map<String, Object> value) =>
      viewModel.submit(id, value);
  bool _partyBusy = false;
  int _partyRefreshVersion = 0;
  @override
  void initState() {
    super.initState();
    viewModel.addListener(_changed);
    viewModel.initialize();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    viewModel.removeListener(_changed);
    viewModel.dispose();
    super.dispose();
  }

  void _back() {
    if (!viewModel.backToDetails()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    if (_stage == QuestStage.finished) {
      return _Celebration(
        quest: viewModel.quest,
        ecopoints: _details?.assignment?.confirmedEcopoints,
        gems: _details?.assignment?.confirmedGems,
      );
    }
    final showActivities = _stage == QuestStage.activities;
    final loadingActivities = showActivities && _details == null;
    final canGoBack =
        !_partyBusy && (!_busy || !showActivities || loadingActivities);
    return PopScope(
      canPop:
          canGoBack &&
          (!showActivities ||
              viewModel.initialAssignmentId != null ||
              viewModel.familyPlanId != null),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop &&
            canGoBack &&
            showActivities &&
            viewModel.initialAssignmentId == null) {
          _back();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: canGoBack ? _back : null,
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    icon: const Icon(Icons.chevron_left, size: 32),
                  ),
                ),
                if (_error)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          questFailureText(_failure!, l10n),
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                      if (viewModel.quest.type != 'COLLABORATIVE')
                        TextButton(
                          onPressed:
                              !showActivities &&
                                  _details == null &&
                                  viewModel.familyPlanId == null
                              ? _start
                              : _retry,
                          child: Text(l10n.questsRetry),
                        ),
                    ],
                  ),
                if (_details?.assignment?.syncStatus case final status?
                    when status == 'EDITED' ||
                        status == 'PENDING' ||
                        status == 'REJECTED')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      status == 'REJECTED'
                          ? l10n.questsOfflineRejected
                          : status == 'PENDING'
                          ? l10n.questsOfflinePending
                          : l10n.questsOfflineEdited,
                    ),
                  ),
                Expanded(
                  child: viewModel.quest.type == 'COLLABORATIVE'
                      ? QuestPartyPanel(
                          layoutBuilder: (content, actions) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _scrollContent(
                                  context,
                                  partyContent: content,
                                ),
                              ),
                              actions,
                            ],
                          ),
                          key: const ValueKey('quest-party'),
                          questId: viewModel.quest.id,
                          repository: viewModel.feature!.collaborative,
                          details: _details,
                          onReload: viewModel.reloadParty,
                          onStart: _start,
                          showActions: !showActivities,
                          enabled: !_busy && !_error,
                          refreshVersion: _partyRefreshVersion,
                          loadingDetails: _busy,
                          suppressError: _error,
                          onBusyChanged: (busy) {
                            if (mounted) setState(() => _partyBusy = busy);
                          },
                        )
                      : _scrollContent(context),
                ),
                ..._actions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scrollContent(BuildContext context, {Widget? partyContent}) {
    final showActivities = _stage == QuestStage.activities;
    return RefreshIndicator(
      notificationPredicate: (notification) =>
          (viewModel.quest.type == 'COLLABORATIVE' ||
              showActivities ||
              _details != null) &&
          defaultScrollNotificationPredicate(notification),
      onRefresh: () async {
        if (_partyBusy) return;
        await viewModel.refresh(force: true);
        if (mounted) setState(() => _partyRefreshVersion++);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _QuestHeading(quest: viewModel.quest),
          if (showActivities) ...[
            if (_details == null && _busy)
              Center(
                child: CircularProgressIndicator(
                  semanticsLabel: AppLocalizations.of(context).loading,
                ),
              ),
            ..._activityContent(context),
          ] else
            ..._detailContent(context),
          ?partyContent,
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  List<Widget> _detailContent(BuildContext context) {
    final quest = viewModel.quest;
    final l10n = AppLocalizations.of(context);
    final image = quest.imageUrl?.trim();
    return [
      Text(quest.description, style: Theme.of(context).textTheme.bodyLarge),
      if (quest.type != 'MINIGAME' &&
          (_details != null &&
              (!_supportsActivities ||
                  (!quest.canStart &&
                      _details?.assignment?.isPending != true))))
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(l10n.questsActivitiesUnavailable),
        ),
      if (image != null && image.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 32),
          child: Image.network(
            image,
            height: 200,
            fit: BoxFit.contain,
            semanticLabel: quest.title,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
    ];
  }

  List<Widget> _activityContent(BuildContext context) {
    final details = _details;
    if (details == null) return [];
    final l10n = AppLocalizations.of(context);
    final active = viewModel.quest.type == 'FAMILY'
        ? _familyExecution?.canCheck == true
        : details.assignment?.isPending ?? false;
    final pendingCheck = _pendingCheck;
    final progress = (details.assignment?.progress ?? 0).clamp(0.0, 100.0);
    return [
      for (final activity in details.activities)
        if (activity.type == 'CHECKBOX')
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(activity.description),
            value:
                pendingCheck != null &&
                    pendingCheck.activityId == activity.assignmentId
                ? pendingCheck.checked
                : activity.isComplete,
            onChanged:
                !active ||
                    details.assignment?.syncStatus == 'PENDING' ||
                    details.assignment?.syncStatus == 'REJECTED' ||
                    _busy ||
                    _partyBusy ||
                    _error ||
                    activity.assignmentId == null
                ? null
                : (value) => _submit(activity.assignmentId!, {
                    'checked': value == true,
                  }),
          )
        else if (activity.type == 'WRITE')
          _WrittenActivity(
            key: ValueKey(activity.assignmentId),
            activity: activity,
            answer: _answer(activity),
            editable: _canWrite && activity.assignmentId != null,
            showError: _finishAttempted && !_validAnswer(activity),
            onChanged: (value) {
              viewModel.editAnswer(activity, value);
            },
          ),
      const SizedBox(height: 20),
      TweenAnimationBuilder<double>(
        tween: Tween(end: progress / 100),
        duration: const Duration(milliseconds: 200),
        builder: (context, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 16,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: const Color(0xffe5e5e5),
        ),
      ),
      const SizedBox(height: 6),
      Text(
        l10n.questsPercentCompleted(progress.toInt()),
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _actions(BuildContext context) {
    final details = _details;
    final l10n = AppLocalizations.of(context);
    if (viewModel.quest.type == 'MINIGAME') {
      return [
        _QuestButton(
          label: l10n.minigamePlay,
          enabled: viewModel.quest.minigameId != null,
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => CollectWastePage(
                viewModel: getIt<CollectWasteViewModel>(
                  param1: viewModel.quest,
                ),
              ),
            ),
          ),
        ),
      ];
    }
    final assignment = details?.assignment;
    if (viewModel.familyPlanId != null) {
      return [
        _QuestButton(
          label: l10n.familyPlanReturn,
          enabled: !_busy && !_error,
          green: true,
          onPressed: _back,
        ),
      ];
    }
    final completed = assignment?.status == 'COMPLETED';
    final active = assignment?.isPending == true;
    if (_stage == QuestStage.detail) {
      if (viewModel.quest.type == 'COLLABORATIVE') return [];
      if (!active && !viewModel.quest.canStart) return [];
      return [
        if (!_busy &&
            completed &&
            (_details?.activities.any((a) => a.type == 'WRITE') ?? false))
          TextButton(
            onPressed: viewModel.showSavedActivities,
            child: Text(l10n.questsViewSaved),
          ),
        _QuestButton(
          label: active
              ? l10n.questsContinue
              : completed
              ? l10n.questsRestart
              : l10n.questsStart,
          enabled: !_error && (details == null || _supportsActivities),
          isLoading: _busy,
          onPressed: _start,
        ),
      ];
    }
    if (details == null) return [];
    if (completed) {
      return [
        _QuestButton(
          label: l10n.questsRestart,
          enabled:
              !_busy &&
              !_error &&
              viewModel.quest.canStart &&
              _supportsActivities,
          onPressed: _start,
        ),
      ];
    }
    final incomplete = viewModel.hasIncompleteAnswers;
    final canFinish = viewModel.canFinish;
    return [
      _QuestButton(
        label: l10n.questsFinish,
        enabled: !_busy && !_partyBusy && !_error && (incomplete || canFinish),
        green: true,
        onPressed: () async {
          if (await viewModel.finish() && mounted) _back();
        },
      ),
    ];
  }
}

class _QuestHeading extends StatelessWidget {
  const _QuestHeading({required this.quest});

  final Quest quest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (category, categoryColor) = switch (quest.category) {
      'ENERGY' => (l10n.questsEnergy, const Color(0xffffc943)),
      'WATER' => (l10n.questsWater, const Color(0xff3dadff)),
      'RECYCLE' => (l10n.questsRecycle, const Color(0xff66d575)),
      _ => (null, Colors.transparent),
    };
    return Column(
      children: [
        const SizedBox(height: 20),
        Text(l10n.questsDetailLabel, style: theme.textTheme.bodySmall),
        Semantics(
          header: true,
          child: Text(
            quest.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(height: 1.2),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            if (category != null) _QuestChip(category, categoryColor),
            if (quest.minutes case final minutes?)
              _QuestChip(l10n.questsMinutes(minutes), const Color(0xffb7b7b7)),
            _QuestChip(
              l10n.questsRewardPoints(quest.ecopoints),
              const Color(0xff7eb962),
            ),
            if (quest.gems > 0)
              _QuestChip(
                l10n.questsRewardGems(quest.gems),
                const Color(0xff3dadff),
              ),
            if (quest.type == 'COLLABORATIVE' || quest.theme == 'COLLABORATIVE')
              _QuestChip(l10n.questsCollaborative, const Color(0xffb580fa)),
          ],
        ),
        const SizedBox(height: 36),
      ],
    );
  }
}

class _QuestChip extends StatelessWidget {
  const _QuestChip(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Inter',
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _WrittenActivity extends StatelessWidget {
  const _WrittenActivity({
    super.key,
    required this.activity,
    required this.answer,
    required this.editable,
    required this.showError,
    required this.onChanged,
  });

  final QuestActivity activity;
  final String answer;
  final bool editable;
  final bool showError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final length = answer.trim().runes.length;
    final helper = l10n.questsAnswerCount(length, activity.minCharacters);
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(activity.description),
          Semantics(
            label: activity.description,
            child: TextFormField(
              initialValue: answer,
              readOnly: !editable,
              onChanged: onChanged,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHigh,
                border: border,
                enabledBorder: length >= activity.minCharacters
                    ? border.copyWith(
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                        ),
                      )
                    : border,
                errorText: showError ? helper : null,
              ),
            ),
          ),
          if (activity.assignmentId != null && !showError)
            Row(
              children: [
                Expanded(child: Text(helper, style: theme.textTheme.bodySmall)),
                if (answer.trim() == activity.response)
                  Text(
                    l10n.questsAnswerSaved,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _QuestButton extends StatelessWidget {
  const _QuestButton({
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.green = false,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final bool green;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => PillButton(
    text: label,
    onPressed: onPressed,
    enabled: enabled,
    isLoading: isLoading,
    buttonHeight: 58,
    faceColor: Color(green ? 0xff66d575 : 0xff3dadff),
    shadowColor: Color(green ? 0xff159e67 : 0xff496be7),
  );
}

class _Celebration extends StatelessWidget {
  const _Celebration({required this.quest, this.ecopoints, this.gems});

  final Quest quest;
  final int? ecopoints, gems;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.fromLTRB(28, 0, 28, 28),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Text(
                        l10n.questsCelebration,
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: .82, end: 1),
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.easeOutBack,
                        builder: (context, value, child) =>
                            Transform.scale(scale: value, child: child),
                        child: Image.asset(
                          'assets/quests/img_quest_completed.png',
                          width: 240,
                          height: 240,
                          excludeFromSemantics: true,
                        ),
                      ),
                      Text(
                        '+${l10n.questsRewardPoints(ecopoints ?? quest.ecopoints)}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if ((gems ?? quest.gems) > 0)
                        Text('+${l10n.questsRewardGems(gems ?? quest.gems)}'),
                    ],
                  ),
                ),
              ),
            ),
            _QuestButton(
              label: l10n.questsNice,
              green: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
