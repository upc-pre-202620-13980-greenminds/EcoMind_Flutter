import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_feature_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_builder_page.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_widgets.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class FamilyPlanDetailPage extends StatefulWidget {
  const FamilyPlanDetailPage({
    super.key,
    required this.repository,
    required this.planId,
    this.initialDetails,
  });
  final QuestFeatureViewModel repository;
  final int planId;
  final FamilyPlanDetails? initialDetails;
  @override
  State<FamilyPlanDetailPage> createState() => _FamilyPlanDetailPageState();
}

class _FamilyPlanDetailPageState extends State<FamilyPlanDetailPage> {
  FamilyPlanDetails? _details;
  bool _busy = true;
  Object? _error;
  @override
  void initState() {
    super.initState();
    _details = widget.initialDetails;
    _run(_load);
  }

  Future<void> _load({bool refresh = false}) async {
    if (_details == null) {
      final previous = await widget.repository.familyPlans.previousDetails(
        widget.planId,
      );
      if (mounted && previous != null) setState(() => _details = previous);
    }
    final details = await widget.repository.familyPlans.loadDetails(
      widget.planId,
      refresh: refresh,
    );
    if (mounted) setState(() => _details = details);
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (!await confirmFamilyPlanDelete(context, _details!.plan) || !mounted) {
      return;
    }
    await _run(() async {
      await widget.repository.familyPlans.delete(widget.planId);
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> _complete() async {
    var completed = false;
    await _run(() async {
      final plan = await widget.repository.familyPlans.complete(widget.planId);
      if (!mounted) return;
      final previous = _details!;
      setState(
        () => _details = FamilyPlanDetails(
          plan: plan,
          membership: previous.membership,
          quests: previous.quests,
        ),
      );
      completed = true;
    });
    if (!mounted || !completed) return;
    final l = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.familyPlanCompletedTitle),
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/quests/img_quest_completed.png',
              width: 160,
              height: 160,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: 12),
            Text(l.familyPlanCompletedMessage),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.familyPlanReturn),
          ),
        ],
      ),
    );
  }

  Future<void> _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FamilyPlanBuilderPage(
          repository: widget.repository,
          planId: widget.planId,
          initialDetails: _details,
        ),
      ),
    );
    if (mounted) await _run(_load);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = _details;
    return FamilyPlanLayout(
      title: l.familyPlanTitle(widget.planId),
      showTitle: false,
      busy: _busy,
      showLoading: _details == null,
      error: _error,
      onRefresh: () => _run(() => _load(refresh: true)),
      actions: [
        if (d?.canManage == true && d?.plan.status == 'ACTIVE')
          FamilyPlanButton(
            text: l.familyPlanComplete,
            onPressed: !_busy && d!.canComplete ? _complete : null,
          ),
      ],
      children: [
        if (d != null) ...[
          Text(
            l.familyPlanTitle(d.plan.id),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: FamilyPlanColors.forest,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      familyPlanStatus(d.plan, l),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: FamilyPlanColors.forest,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.familyPlanProgress(
                        d.plan.completedItems,
                        d.plan.items.length,
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (d.canDelete)
                IconButton(
                  onPressed: _busy ? null : _delete,
                  tooltip: d.plan.status == 'ACTIVE'
                      ? l.familyPlanCancel
                      : l.familyPlanDelete,
                  icon: const Icon(Icons.delete_outline, size: 22),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FamilyPlanProgress(progress: d.plan.progress),
          if (d.canEdit) ...[
            const SizedBox(height: 12),
            FamilyPlanButton(
              text: l.familyPlanEdit,
              onPressed: _busy ? null : _edit,
            ),
          ],
          const SizedBox(height: 14),
          for (final item in d.plan.items)
            FamilyPlanSurface(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    d.quests[item.questId]?.title ?? l.familyPlanUnavailable,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (d.quests[item.questId] case final quest?) ...[
                    const SizedBox(height: 12),
                    Text(
                      quest.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: FamilyPlanColors.secondaryText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FamilyPlanProgress(progress: item.progress),
                  if (const ['ACTIVE', 'COMPLETED'].contains(d.plan.status) &&
                      item.sessionId != null) ...[
                    const SizedBox(height: 12),
                    FamilyPlanButton(
                      text: l.familyPlanViewActivities,
                      blue: true,
                      onPressed: !_busy && d.quests[item.questId] != null
                          ? () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => QuestDetailsPage(
                                    viewModel: widget.repository.details(
                                      d.quests[item.questId]!,
                                      familyPlanId: widget.planId,
                                      familyPlanItemId: item.id,
                                    ),
                                  ),
                                ),
                              );
                              if (mounted) await _run(_load);
                            }
                          : null,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }
}
