import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_feature_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_builder_page.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_detail_page.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_widgets.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class FamilyPlansPage extends StatefulWidget {
  const FamilyPlansPage({super.key, required this.repository});
  final QuestFeatureViewModel repository;
  @override
  State<FamilyPlansPage> createState() => _FamilyPlansPageState();
}

class _FamilyPlansPageState extends State<FamilyPlansPage> {
  FamilyPlanOverview? _overview;
  bool _busy = true;
  Object? _error;
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh({bool force = false}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_overview == null) {
        final previous = await widget.repository.familyPlans.previousOverview();
        if (mounted && previous != null) setState(() => _overview = previous);
      }
      final overview = await widget.repository.familyPlans.loadOverview(
        refresh: force,
      );
      if (mounted) setState(() => _overview = overview);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(FamilyPlan? plan) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            plan == null ||
                plan.status == 'DRAFT' &&
                    plan.ownerId == _overview?.membership?.userId &&
                    _overview?.membership?.isParent == true
            ? FamilyPlanBuilderPage(
                repository: widget.repository,
                planId: plan?.id,
              )
            : FamilyPlanDetailPage(
                repository: widget.repository,
                planId: plan.id,
              ),
      ),
    );
    if (mounted) await _refresh();
  }

  Future<void> _delete(FamilyPlan plan) async {
    if (!await confirmFamilyPlanDelete(context, plan) || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.familyPlans.delete(plan.id);
      if (mounted) await _refresh();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final overview = _overview;
    return FamilyPlanLayout(
      title: l.familyPlanLoadTitle,
      busy: _busy,
      showLoading: _overview == null,
      error: _error,
      onRefresh: () => _refresh(force: true),
      children: [
        if (!_busy && overview != null && overview.membership == null)
          Text(l.familyPlanNoFamily),
        if (!_busy && overview?.membership != null && overview!.plans.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.familyPlanEmpty, textAlign: TextAlign.center),
          ),
        for (final plan in overview?.plans ?? <FamilyPlan>[])
          FamilyPlanSurface(
            padding: const EdgeInsets.fromLTRB(14, 8, 10, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.familyPlanTitle(plan.id),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.familyPlanQuestCount(plan.items.length),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        familyPlanStatus(plan, l),
                        style: const TextStyle(
                          fontSize: 12,
                          color: FamilyPlanColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(15) > 19
                      ? 120
                      : 98,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (overview?.membership?.isParent == true &&
                          overview?.membership?.userId == plan.ownerId &&
                          const ['DRAFT', 'ACTIVE'].contains(plan.status))
                        IconButton(
                          tooltip: plan.status == 'ACTIVE'
                              ? l.familyPlanCancel
                              : l.familyPlanDelete,
                          onPressed: _busy ? null : () => _delete(plan),
                          icon: const Icon(Icons.delete_outline, size: 20),
                        ),
                      FamilyPlanButton(
                        text: l.familyPlanLoad,
                        compact: true,
                        secondary: true,
                        onPressed: _busy ? null : () => _open(plan),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
