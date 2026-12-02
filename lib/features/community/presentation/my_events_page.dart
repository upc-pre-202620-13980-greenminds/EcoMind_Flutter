import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/event_participation.dart';
import '../community_view_model_factory.dart';
import 'community_events_view_model.dart';
import 'community_event_card.dart';
import 'community_widgets.dart';

class MyEventsPage extends StatefulWidget {
  const MyEventsPage({
    super.key,
    required this.viewModels,
    required this.onBack,
  });

  final CommunityViewModelFactory viewModels;
  final VoidCallback onBack;

  @override
  State<MyEventsPage> createState() => _MyEventsPageState();
}

class _MyEventsPageState extends State<MyEventsPage>
    with WidgetsBindingObserver {
  late final CommunityEventsViewModel _vm = widget.viewModels.events(
    mine: true,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vm.dispose();
    super.dispose();
  }

  Future<void> _refresh() => _vm.refresh();

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _vm, builder: _buildPage);

  Widget _buildPage(BuildContext context, Widget? child) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back),
              ),
              Text(
                l10n.communityMyEvents,
                style: const TextStyle(
                  color: communityPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: _vm.search,
            decoration: InputDecoration(
              hintText: l10n.communitySearch,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<EventParticipation>>(
            future: _vm.events,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return CommunityFailure(
                  error: snapshot.error,
                  onRetry: _refresh,
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: communityPrimary),
                );
              }
              final items = _vm.filtered(snapshot.data!);
              if (items.isEmpty) return Text(l10n.eventNoMine);
              return Column(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CommunityEventCard(
                        key: ValueKey(item.event.id),
                        item: item,
                        viewModels: widget.viewModels,
                        onChanged: _refresh,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
