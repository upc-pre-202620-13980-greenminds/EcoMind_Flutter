import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_tile.dart';
import 'package:ecomind_parents/core/widgets/pill_button.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/infrastructure/family_plan_repository.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_failure.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

String familyPlanStatus(FamilyPlan plan, AppLocalizations l) =>
    switch (plan.status) {
      'DRAFT' => l.familyPlanDraft,
      'ACTIVE' => l.familyPlanActive,
      'COMPLETED' => l.familyPlanCompleted,
      _ => l.familyPlanCancelled,
    };

String familyPlanError(Object error, AppLocalizations l) {
  final cause = questFailureCause(error);
  if (cause is FamilyPlanRule) {
    return switch (cause.reason) {
      'membership' => l.familyPlanNoFamily,
      'parent' => l.familyPlanParentOnly,
      'owner' => l.familyPlanOwnerOnly,
      'selection' => l.familyPlanEmptySelection,
      'inactive' => l.familyPlanInactive,
      'unsupported' => l.questsActivitiesUnavailable,
      _ => l.familyPlanUnavailable,
    };
  }
  final message = questFailureText(error, l, collaborative: true);
  return message == l.partyError ? l.familyPlanError : message;
}

abstract final class FamilyPlanColors {
  static const green = Color(0xff69a44e);
  static const forest = Color(0xff3f662d);
  static const border = Color(0xffe8ece4);
  static const field = Color(0xffefefef);
  static const muted = Color(0xffa3a1a1);
  static const text = Color(0xff262626);
  static const secondaryText = Color(0xff616161);
}

class FamilyPlanButton extends StatelessWidget {
  const FamilyPlanButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.blue = false,
    this.secondary = false,
    this.compact = false,
    this.loading = false,
  });
  final String text;
  final VoidCallback? onPressed;
  final bool blue;
  final bool secondary;
  final bool compact;
  final bool loading;
  @override
  Widget build(BuildContext context) => PillButton(
    text: text,
    onPressed: onPressed ?? () {},
    enabled: onPressed != null,
    isLoading: loading,
    buttonHeight: compact ? 48 : 58,
    textStyle: TextStyle(
      fontSize: compact ? 15 : 20,
      fontWeight: FontWeight.w600,
    ),
    faceColor: secondary
        ? FamilyPlanColors.muted
        : blue
        ? const Color(0xff3dadff)
        : FamilyPlanColors.green,
    shadowColor: secondary
        ? FamilyPlanColors.secondaryText
        : blue
        ? const Color(0xff496be7)
        : const Color(0xff2b824b),
  );
}

class FamilyPlanSurface extends StatelessWidget {
  const FamilyPlanSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 2,
    shadowColor: Colors.black.withValues(alpha: .12),
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: FamilyPlanColors.border),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class FamilyPlanProgress extends StatelessWidget {
  const FamilyPlanProgress({super.key, required this.progress});
  final double progress;
  @override
  Widget build(BuildContext context) {
    final value = progress.isFinite ? progress.clamp(0, 100).toDouble() : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: value / 100,
          minHeight: 12,
          borderRadius: BorderRadius.circular(8),
          color: FamilyPlanColors.green,
          backgroundColor: FamilyPlanColors.field,
        ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context).questsPercentCompleted(value.round()),
          textAlign: TextAlign.end,
          style: const TextStyle(
            fontSize: 12,
            color: FamilyPlanColors.secondaryText,
          ),
        ),
      ],
    );
  }
}

class FamilyPlanLayout extends StatelessWidget {
  const FamilyPlanLayout({
    super.key,
    required this.title,
    required this.busy,
    required this.onRefresh,
    required this.children,
    this.error,
    this.actions = const [],
    this.header,
    this.headerActions,
    this.showTitle = true,
    this.headerFullWidth = false,
    this.showLoading = true,
  });
  final String title;
  final bool busy;
  final Object? error;
  final Future<void> Function() onRefresh;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? header;
  final List<Widget>? headerActions;
  final bool showTitle;
  final bool headerFullWidth;
  final bool showLoading;
  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      textTheme: Theme.of(context).textTheme.apply(
        fontFamily: 'Inter',
        bodyColor: FamilyPlanColors.text,
        displayColor: FamilyPlanColors.text,
      ),
    ),
    child: PopScope(
      canPop: !busy,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          toolbarHeight: 48,
          titleSpacing: 0,
          title: showTitle
              ? Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: FamilyPlanColors.text,
                  ),
                )
              : null,
          leading: IconButton(
            icon: const Icon(
              Icons.chevron_left,
              color: FamilyPlanColors.secondaryText,
            ),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: busy ? null : () => Navigator.pop(context),
          ),
          actions: headerActions,
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null)
                Padding(
                  padding: headerFullWidth
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(horizontal: 20),
                  child: header!,
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: busy ? () async {} : onRefresh,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            familyPlanError(
                              error!,
                              AppLocalizations.of(context),
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      if (busy && showLoading)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                      ...children,
                    ],
                  ),
                ),
              ),
              if (actions.isNotEmpty)
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: FamilyPlanColors.border),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class FamilyQuestCard extends StatelessWidget {
  const FamilyQuestCard({
    super.key,
    required this.quest,
    required this.onView,
    this.onAdd,
    this.onRemove,
    this.onMoveUp,
    this.onMoveDown,
    this.added = false,
    this.managing = false,
    this.adding = false,
  });
  final Quest quest;
  final VoidCallback onView;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final bool added;
  final bool managing;
  final bool adding;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (label, color) = switch (quest.category) {
      'ENERGY' => (l.questsEnergy, const Color(0xffffc943)),
      'WATER' => (l.questsWater, const Color(0xff3dadff)),
      _ => (l.questsRecycle, const Color(0xff66d575)),
    };
    return FamilyPlanSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              _FamilyQuestChip(label, color),
              if (quest.minutes case final minutes?)
                _FamilyQuestChip(
                  l.questsMinutes(minutes),
                  const Color(0xffb7b7b7),
                ),
              _FamilyQuestChip(
                l.questsRewardPoints(quest.ecopoints),
                const Color(0xff7eb962),
              ),
              if (quest.gems > 0)
                _FamilyQuestChip(
                  l.questsRewardGems(quest.gems),
                  const Color(0xff3dadff),
                ),
              _FamilyQuestChip(l.questsCollaborative, const Color(0xffb580fa)),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onView,
            child: Row(
              children: [
                if (!managing) ...[
                  QuestTile(theme: quest.theme, size: 84),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quest.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: FamilyPlanColors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        quest.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: FamilyPlanColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FamilyPlanButton(
                  text: l.familyPlanViewQuest,
                  blue: true,
                  compact: true,
                  onPressed: onView,
                ),
              ),
              const SizedBox(width: 6),
              if (!managing)
                Expanded(
                  child: FamilyPlanButton(
                    text: added ? l.familyPlanAdded : l.familyPlanAdd,
                    loading: adding,
                    compact: true,
                    onPressed: added ? null : onAdd,
                  ),
                )
              else ...[
                IconButton(
                  tooltip: l.familyPlanRemove,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 20),
                ),
                IconButton(
                  tooltip: l.familyPlanMoveUp,
                  onPressed: onMoveUp,
                  icon: const Icon(Icons.keyboard_arrow_up),
                ),
                IconButton(
                  tooltip: l.familyPlanMoveDown,
                  onPressed: onMoveDown,
                  icon: const Icon(Icons.keyboard_arrow_down),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FamilyQuestChip extends StatelessWidget {
  const _FamilyQuestChip(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ),
  );
}

Future<bool> confirmFamilyPlanDelete(
  BuildContext context,
  FamilyPlan plan,
) async {
  final l = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ),
                Text(
                  plan.status == 'ACTIVE'
                      ? l.familyPlanCancel
                      : l.familyPlanDelete,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: FamilyPlanColors.text,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  plan.status == 'ACTIVE'
                      ? l.familyPlanCancelWarning
                      : l.familyPlanDeleteWarning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: FamilyPlanColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 20),
                FamilyPlanButton(
                  text: l.familyPlanNo,
                  onPressed: () => Navigator.pop(context, false),
                ),
                const SizedBox(height: 8),
                FamilyPlanButton(
                  text: l.familyPlanYes,
                  secondary: true,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ],
            ),
          ),
        ),
      ) ??
      false;
}
