import 'dart:async';

import 'package:ecomind_parents/features/quests/domain/family_plan.dart';
import 'package:ecomind_parents/features/quests/domain/quest.dart';
import 'package:ecomind_parents/features/quests/domain/quest_filters.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_feature_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_started_page.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_widgets.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plan_selection_list.dart';
import 'package:ecomind_parents/features/quests/presentation/family_plans/family_plans_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_filter_panel.dart';

import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class FamilyPlanBuilderPage extends StatefulWidget {
  const FamilyPlanBuilderPage({
    super.key,
    required this.repository,
    this.planId,
    this.initialDetails,
  });
  final QuestFeatureViewModel repository;
  final int? planId;
  final FamilyPlanDetails? initialDetails;
  @override
  State<FamilyPlanBuilderPage> createState() => _FamilyPlanBuilderPageState();
}

class _FamilyPlanBuilderPageState extends State<FamilyPlanBuilderPage> {
  FamilyPlanDetails? _details;
  List<Quest> _catalog = [];
  bool _busy = true;
  bool _searching = false;
  Object? _error;
  Object? _searchError;
  int _tab = 0;
  int _searchVersion = 0;
  String _query = '';
  QuestFilters _filters = const QuestFilters();
  Timer? _debounce;
  int? _planId;

  @override
  void initState() {
    super.initState();
    _planId = widget.planId;
    _details = widget.initialDetails;
    _run(_load);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchVersion++;
    super.dispose();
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

  Future<void> _load({bool refresh = false}) async {
    _planId ??= (await widget.repository.familyPlans.ensureDraft()).id;
    if (_details == null) {
      final previous = await widget.repository.familyPlans.previousDetails(
        _planId!,
      );
      if (mounted && previous != null) setState(() => _details = previous);
    }
    final (details, catalog) = await (
      widget.repository.familyPlans.loadDetails(_planId!, refresh: refresh),
      widget.repository.familyPlans.search(_query),
    ).wait;
    if (mounted) {
      setState(() {
        _details = details;
        _catalog = catalog;
      });
    }
  }

  Future<void> _search() async {
    final version = ++_searchVersion;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final results = await widget.repository.familyPlans.search(_query);
      if (mounted && version == _searchVersion) {
        setState(() => _catalog = results);
      }
    } catch (error) {
      if (mounted && version == _searchVersion) {
        setState(() => _searchError = error);
      }
    } finally {
      if (mounted && version == _searchVersion) {
        setState(() => _searching = false);
      }
    }
  }

  List<int>? _draftIds;
  List<int>? _pendingIds;
  bool _savingSelection = false;
  bool _notifySaved = false;
  Completer<void>? _selectionFinished;

  List<int> get _selectedIds =>
      _draftIds ??
      _details?.plan.items.map((item) => item.questId).toList() ??
      [];

  Future<void> _selection(List<int> ids, {bool notify = false}) {
    if (_busy || _details?.canEdit != true) return Future<void>.value();
    final requested = ids.toSet().toList();
    setState(() {
      _draftIds = requested;
      _pendingIds = requested;
      _notifySaved |= notify;
      // Keep newly selected quests available when switching to Manage immediately.
      _details = FamilyPlanDetails(
        plan: _details!.plan,
        membership: _details!.membership,
        quests: {
          ..._details!.quests,
          for (final quest in _catalog) quest.id: quest,
        },
      );
    });
    if (_savingSelection) return _selectionFinished!.future;
    _selectionFinished = Completer<void>();
    setState(() => _savingSelection = true);
    unawaited(_flushSelection());
    return _selectionFinished!.future;
  }

  Future<void> _flushSelection() async {
    final finished = _selectionFinished!;
    var succeeded = false;
    try {
      // Serialize writes and coalesce later taps so an older response cannot drop a quest.
      while (mounted && _pendingIds != null) {
        final ids = _pendingIds!;
        _pendingIds = null;
        final plan = await widget.repository.familyPlans.update(
          _planId!,
          ids,
          knownDraft: _details,
        );
        if (!mounted) return;
        setState(() {
          _details = FamilyPlanDetails(
            plan: plan,
            membership: _details!.membership,
            quests: _details!.quests,
          );
          if (_pendingIds == null) _draftIds = null;
        });
        widget.repository.familyPlans.rememberDetails(_details!);
      }
      succeeded = true;
    } catch (error) {
      if (mounted) {
        setState(() {
          _pendingIds = null;
          _draftIds = null;
        });
        _selectionMessage(familyPlanError(error, AppLocalizations.of(context)));
      }
    } finally {
      if (mounted) {
        setState(() => _savingSelection = false);
        if (succeeded && _notifySaved) {
          _selectionMessage(AppLocalizations.of(context).familyPlanSaved);
        }
        _notifySaved = false;
      }
      finished.complete();
    }
  }

  void _selectionMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.textScalerOf(context).scale(15) > 19 &&
                  MediaQuery.sizeOf(context).width < 390
              ? 190
              : 80,
        ),
        content: Text(message),
      ),
    );
  }

  void _move(int index, int direction) {
    final ids = _selectedIds.toList();
    final target = index + direction;
    if (target < 0 || target >= ids.length) return;
    ids.insert(target, ids.removeAt(index));
    _selection(ids);
  }

  Future<void> _activate() => _run(() async {
    final plan = await widget.repository.familyPlans.activate(_planId!);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => FamilyPlanStartedPage(
          repository: widget.repository,
          planId: plan.id,
        ),
      ),
    );
  });

  Future<void> _filter() async {
    final filters = await Navigator.push<QuestFilters>(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).questsFilterCategory),
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: QuestFilterPanel(
              initial: _filters,
              familyOnly: true,
              onApply: (value) => Navigator.pop(context, value),
            ),
          ),
        ),
      ),
    );
    if (mounted && filters != null) setState(() => _filters = filters);
  }

  void _preview(Quest quest) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          QuestDetailsPage(viewModel: widget.repository.details(quest)),
    ),
  );

  Future<void> _loadSaved() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FamilyPlansPage(repository: widget.repository),
      ),
    );
    if (mounted) _run(_load);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final details = _details;
    final selected = _selectedIds;
    final editable = details?.canEdit == true && !_busy;
    final catalog = _catalog.where(_filters.matches).toList();
    final footer = [
      FamilyPlanButton(
        text: l.familyPlanSave,
        secondary: true,
        compact: true,
        loading: _savingSelection && _notifySaved,
        onPressed: editable && !_savingSelection
            ? () => _selection(selected, notify: true)
            : null,
      ),
      FamilyPlanButton(
        text: l.familyPlanStart,
        compact: true,
        onPressed: editable && !_savingSelection && details!.canActivate
            ? _activate
            : null,
      ),
      FamilyPlanButton(
        text: l.familyPlanLoad,
        secondary: true,
        compact: true,
        onPressed: _busy || _savingSelection ? null : _loadSaved,
      ),
    ];
    return FamilyPlanLayout(
      title: details == null
          ? l.progressCreateFamilyPlan
          : l.familyPlanTitle(details.plan.id),
      showTitle: false,
      headerFullWidth: true,
      busy: _busy || _savingSelection,
      showLoading: _busy && _details == null,
      error: _error,
      onRefresh: () => _run(() => _load(refresh: true)),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final (index, label) in [
                (0, l.familyPlanAddTab),
                (1, l.familyPlanManageTab),
              ])
                Expanded(
                  child: Semantics(
                    selected: _tab == index,
                    button: true,
                    child: InkWell(
                      onTap: () => setState(() => _tab = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 8,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              width: 2,
                              color: _tab == index
                                  ? FamilyPlanColors.green
                                  : const Color(0xffd9d9d9),
                            ),
                          ),
                        ),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _tab == index
                                ? FamilyPlanColors.forest
                                : const Color(0xff8f8f8f),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_tab == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        hintText: l.questsSearchHint,
                        filled: true,
                        fillColor: FamilyPlanColors.field,
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 22,
                          color: Color(0xff73806a),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        _query = value;
                        _searchVersion++;
                        _debounce?.cancel();
                        _debounce = Timer(
                          const Duration(milliseconds: 300),
                          _search,
                        );
                      },
                      onSubmitted: (_) {
                        _debounce?.cancel();
                        _search();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: _filter,
                    tooltip: l.questsFilterCategory,
                    icon: Icon(
                      _filters.isActive ? Icons.tune : Icons.tune_outlined,
                      color: FamilyPlanColors.forest,
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (details != null)
                    Text(
                      l.familyPlanTitle(details.plan.id),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    l.familyPlanSelection(selected.length),
                    style: const TextStyle(
                      fontSize: 12,
                      color: FamilyPlanColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        LayoutBuilder(
          builder: (context, constraints) =>
              MediaQuery.textScalerOf(context).scale(15) > 19 &&
                  constraints.maxWidth < 350
              ? Column(
                  children: [
                    for (var index = 0; index < footer.length; index++) ...[
                      if (index > 0) const SizedBox(height: 8),
                      footer[index],
                    ],
                  ],
                )
              : Row(
                  children: [
                    for (var index = 0; index < footer.length; index++) ...[
                      if (index > 0) const SizedBox(width: 10),
                      Expanded(child: footer[index]),
                    ],
                  ],
                ),
        ),
      ],
      children: [
        if (details != null && !details.canEdit) Text(l.familyPlanOwnerOnly),
        if (_tab == 0) ...[
          if (_searching)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            ),
          if (_searchError != null) Text(familyPlanError(_searchError!, l)),
          if (!_busy &&
              !_searching &&
              _searchError == null &&
              details != null &&
              catalog.isEmpty)
            Text(l.familyPlanNoResults),
          for (final quest in catalog)
            FamilyQuestCard(
              key: ValueKey(quest.id),
              quest: quest,
              onView: () => _preview(quest),
              added: selected.contains(quest.id),
              adding:
                  _savingSelection &&
                  selected.contains(quest.id) &&
                  !details!.plan.items.any((item) => item.questId == quest.id),
              onAdd: editable && !_searching
                  ? () => _selection([...selected, quest.id])
                  : null,
            ),
        ] else ...[
          if (selected.isEmpty && !_busy) Text(l.familyPlanEmptySelection),
          FamilyPlanSelectionList(
            ids: selected,
            itemBuilder: (id, index) {
              final quest = details!.quests[id];
              if (quest == null) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.familyPlanUnavailable),
                      TextButton(
                        onPressed: editable
                            ? () => _selection(
                                selected.where((value) => value != id).toList(),
                              )
                            : null,
                        child: Text(l.familyPlanRemove),
                      ),
                    ],
                  ),
                );
              }
              return FamilyQuestCard(
                key: ValueKey(id),
                quest: quest,
                onView: () => _preview(quest),
                managing: true,
                onRemove: editable
                    ? () => _selection(
                        selected.where((value) => value != id).toList(),
                      )
                    : null,
                onMoveUp: editable && index > 0 ? () => _move(index, -1) : null,
                onMoveDown: editable && index < selected.length - 1
                    ? () => _move(index, 1)
                    : null,
              );
            },
          ),
        ],
      ],
    );
  }
}
