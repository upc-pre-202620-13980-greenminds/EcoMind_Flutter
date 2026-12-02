import 'dart:async';

import 'package:ecomind_parents/features/quests/presentation/quest_feature_view_model.dart';
import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_detail_page.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class FamilyPlanStartedPage extends StatefulWidget {
  const FamilyPlanStartedPage({
    super.key,
    required this.repository,
    required this.planId,
  });
  final QuestFeatureViewModel repository;
  final int planId;
  @override
  State<FamilyPlanStartedPage> createState() => _FamilyPlanStartedPageState();
}

class _FamilyPlanStartedPageState extends State<FamilyPlanStartedPage>
    with SingleTickerProviderStateMixin {
  late final _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );
  Timer? _timer;
  bool _finished = false;
  FamilyPlanDetails? _readyDetails;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), _finish);
    unawaited(
      widget.repository.familyPlans
          .loadDetails(widget.planId)
          .then<void>(
            (details) {
              if (mounted) _readyDetails = details;
            },
            onError: (Object _) {
              /* The detail screen provides retry on failure. */
            },
          ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _hop.stop();
      _hop.value = .5;
    } else if (!_hop.isAnimating) {
      _hop.repeat(reverse: true);
    }
  }

  void _finish() {
    if (!mounted || _finished) return;
    _finished = true;
    _timer?.cancel();
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => FamilyPlanDetailPage(
          repository: widget.repository,
          planId: widget.planId,
          initialDetails: _readyDetails,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _finish();
    },
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        minimum: const EdgeInsets.fromLTRB(28, 0, 28, 28),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    AppLocalizations.of(context).familyPlanStarted,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xff262626),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedBuilder(
                  animation: _hop,
                  child: Image.asset(
                    'assets/quests/img_quest_started.png',
                    width: 240,
                    height: 240,
                    excludeFromSemantics: true,
                  ),
                  builder: (context, child) {
                    final value = Curves.fastOutSlowIn.transform(_hop.value);
                    return Transform.translate(
                      offset: Offset(0, 6 - 14 * value),
                      child: Transform.scale(
                        scale: .98 + .04 * value,
                        child: child,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
