import 'package:ecomind_parents/features/main/secondary_scaffold.dart';
import 'package:ecomind_parents/features/quests/domain/quest_filters.dart';
import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_search_view_model.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_details_page.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_filter_panel.dart';
import 'package:ecomind_parents/features/quests/presentation/quest_tile.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class QuestSearchPage extends StatefulWidget {
  const new({super.key, required this.viewModel});

  final QuestSearchViewModel viewModel;

  @override
  State<QuestSearchPage> createState() => _QuestSearchPageState();
}

class _QuestSearchPageState extends State<QuestSearchPage> {
  final _query = TextEditingController();
  late final viewModel = widget.viewModel;
  QuestFilters get _filters => viewModel.state.filters;
  bool _showFilters = false;
  @override
  void initState() {
    super.initState();
    viewModel.addListener(_changed);
    viewModel.load();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _search() => viewModel.load();
  void _toggleFilters() {
    FocusScope.of(context).unfocus();
    viewModel.cancelDebounce();
    setState(() => _showFilters = !_showFilters);
    if (!_showFilters) _search();
  }

  void _applyFilters(QuestFilters filters) {
    FocusScope.of(context).unfocus();
    setState(() => _showFilters = false);
    viewModel.applyFilters(filters);
  }

  @override
  void dispose() {
    viewModel.removeListener(_changed);
    viewModel.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_showFilters,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showFilters) _toggleFilters();
      },
      child: SecondaryScaffold(
        title: l10n.questsSearch,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            spacing: 12,
            children: [
              TextField(
                controller: _query,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: l10n.questsSearchHint,
                  prefixIcon: IconButton(
                    tooltip: l10n.questsFilters,
                    isSelected: _showFilters,
                    onPressed: _toggleFilters,
                    icon: Badge(
                      isLabelVisible: _filters.isActive,
                      child: const Icon(Icons.tune),
                    ),
                  ),
                  suffixIcon: IconButton(
                    tooltip: l10n.questsSearch,
                    onPressed: () => _applyFilters(_filters),
                    icon: const Icon(Icons.search),
                  ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (query) =>
                    viewModel.changeQuery(query, search: !_showFilters),
                onSubmitted: (_) => _applyFilters(_filters),
              ),
              Expanded(
                child: _showFilters
                    ? QuestFilterPanel(
                        initial: _filters,
                        onApply: _applyFilters,
                      )
                    : Builder(
                        builder: (context) {
                          final snapshot = viewModel.state.results;
                          if (snapshot.isLoading) {
                            return Center(
                              child: CircularProgressIndicator(
                                semanticsLabel: l10n.loading,
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: TextButton(
                                onPressed: _search,
                                child: Text(l10n.questsRetry),
                              ),
                            );
                          }
                          final results = snapshot.requireData;
                          if (results.isEmpty) {
                            return Center(child: Text(l10n.questsNoResults));
                          }
                          return ListView.builder(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: results.length,
                            itemBuilder: (context, index) {
                              final quest = results[index];
                              return ListTile(
                                leading: QuestTile(
                                  theme: quest.theme,
                                  size: 42,
                                ),
                                title: Text(quest.title),
                                onTap: () {
                                  FocusScope.of(context).unfocus();
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute(
                                      builder: (_) => QuestDetailsPage(
                                        viewModel: getIt<QuestDetailsViewModel>(
                                          param1: quest,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
