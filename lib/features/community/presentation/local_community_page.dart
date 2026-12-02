import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../domain/community.dart';
import '../domain/community_achievement.dart';
import '../domain/community_post.dart';
import '../infrastructure/community_repository.dart';
import 'community_feed_cards.dart';
import 'community_goal_card.dart';
import 'community_widgets.dart';
import 'post_reactions_dialog.dart';

enum _CommunitySection { awards, events, news }

class LocalCommunityPage extends StatefulWidget {
  const LocalCommunityPage({
    super.key,
    required this.community,
    required this.repository,
    required this.onBack,
    this.onLocal,
    this.onMore,
    this.onLeave,
    this.isLeaving = false,
  });

  final Community community;
  final CommunityRepository repository;
  final VoidCallback onBack;
  final VoidCallback? onLocal;
  final VoidCallback? onMore;
  final VoidCallback? onLeave;
  final bool isLeaving;

  @override
  State<LocalCommunityPage> createState() => _LocalCommunityPageState();
}

class _LocalCommunityPageState extends State<LocalCommunityPage> {
  final _search = TextEditingController();
  String _query = '';
  _CommunitySection _section = _CommunitySection.events;
  late Future<List<CommunityEvent>> _events = widget.repository.getEvents(
    widget.community.id,
  );
  late Future<CommunityGoal?> _goal = widget.repository.getGoal(
    widget.community.id,
  );
  late final Future<bool> _permission = widget.repository
      .canCreateTopicCommunity();
  Future<List<CommunityAchievement>>? _awards;
  Future<List<CommunityPost>>? _news;
  final _reactionCounts = <int, int>{};

  Future<void> _openReactions(int postId) async {
    final communityId = widget.community.id;
    await showDialog<void>(
      context: context,
      builder: (context) => PostReactionsDialog(
        postId: postId,
        repository: widget.repository,
        showPicker: true,
        onTotalChanged: (total) {
          if (!mounted || widget.community.id != communityId) return;
          setState(() => _reactionCounts[postId] = total);
        },
      ),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _selectSection(_CommunitySection section) {
    setState(() {
      _section = section;
      if (section == _CommunitySection.awards) {
        _awards ??= widget.repository.getAchievements(widget.community.id);
      }
      if (section == _CommunitySection.news) {
        _news ??= widget.repository.getPosts(widget.community.id);
      }
    });
  }

  Future<void> _reloadSection() async {
    late final Future<Object?> request;
    setState(() {
      switch (_section) {
        case _CommunitySection.events:
          _events = widget.repository.getEvents(widget.community.id);
          request = _events;
        case _CommunitySection.awards:
          _awards = widget.repository.getAchievements(widget.community.id);
          request = _awards!;
        case _CommunitySection.news:
          _reactionCounts.clear();
          _news = widget.repository.getPosts(widget.community.id);
          request = _news!;
      }
    });
    try {
      await request;
    } catch (_) {}
  }

  void _reloadGoal() {
    setState(() {
      _goal = widget.repository.getGoal(widget.community.id);
    });
  }

  Future<void> _refresh() async {
    _reloadGoal();
    try {
      await Future.wait<Object?>([_goal, _reloadSection()]);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      color: communityPrimary,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        children: [
          if (widget.isLeaving)
            const LinearProgressIndicator(color: communityPrimary),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommunitySelector(
                  onLocal: widget.onLocal ?? widget.onBack,
                  onMore: widget.onMore,
                  isMore: widget.community.isTopic,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.community.isTopic)
                      SizedBox(
                        width: 28,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                          tooltip: l10n.communityBackToList,
                          onPressed: widget.isLeaving ? null : widget.onBack,
                          icon: const Icon(
                            Icons.arrow_back,
                            color: communityPrimary,
                            size: 22,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.community.name,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                              color: communityPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.community.isTopic
                                ? widget.community.topic ?? ''
                                : widget.community.locality,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 32,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert),
                        tooltip: l10n.communityOptions,
                        onSelected: (_) => widget.onLeave?.call(),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'leave',
                            enabled:
                                !widget.isLeaving && widget.onLeave != null,
                            child: Text(l10n.communityLeaveTitle),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                FutureBuilder<CommunityGoal?>(
                  future: _goal,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done &&
                        !snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: communityPrimary,
                            ),
                          ),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return CommunityFailure(
                        error: snapshot.error,
                        onRetry: _reloadGoal,
                      );
                    }
                    return CommunityGoalCard(goal: snapshot.data);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildTabs(l10n),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: switch (_section) {
              _CommunitySection.events => Column(
                children: [
                  _buildEventSearch(l10n),
                  const SizedBox(height: 16),
                  _buildList<CommunityEvent>(
                    future: _events,
                    emptyText: l10n.communityNoEvents,
                    matches: (event) =>
                        event.name.toLowerCase().contains(_query),
                    card: (event) => _EventCard(event: event),
                  ),
                ],
              ),
              _CommunitySection.awards => _buildList<CommunityAchievement>(
                future: _awards!,
                emptyText: l10n.communityNoAwards,
                card: (award) => CommunityAwardCard(achievement: award),
              ),
              _CommunitySection.news => _buildList<CommunityPost>(
                future: _news!,
                emptyText: l10n.communityNoNews,
                card: (post) => CommunityNewsCard(
                  post: post,
                  reactionCount: _reactionCounts[post.id],
                  onChooseReaction: () => _openReactions(post.id),
                  onShowReactions: () => _openReactions(post.id),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(AppLocalizations l10n) => Row(
    children: [
      for (final item in [
        (_CommunitySection.awards, l10n.communityAwards),
        (_CommunitySection.events, l10n.communityEvents),
        (_CommunitySection.news, l10n.communityNews),
      ])
        Expanded(
          child: Semantics(
            selected: _section == item.$1,
            child: InkWell(
              onTap: () => _selectSection(item.$1),
              child: Container(
                alignment: Alignment.center,
                constraints: const BoxConstraints(minHeight: 42),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _section == item.$1
                          ? communityPrimary
                          : const Color(0xFFB4B4B4),
                      width: 2.5,
                    ),
                  ),
                ),
                child: Text(
                  item.$2,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _section == item.$1
                        ? communityDarkGreen
                        : const Color(0xFFCECECE),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _buildEventSearch(AppLocalizations l10n) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
          onSubmitted: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          decoration: InputDecoration(
            hintText: l10n.communitySearch,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            prefixIcon: IconButton(
              tooltip: l10n.questsFilters,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.communityFiltersPending)),
              ),
              icon: Icon(
                Icons.menu,
                size: 22,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            suffixIcon: IconButton(
              tooltip: l10n.communitySearch,
              onPressed: () =>
                  setState(() => _query = _search.text.trim().toLowerCase()),
              icon: Icon(
                Icons.search,
                size: 25,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            isDense: true,
          ),
        ),
      ),
      const SizedBox(width: 8),
      SizedBox(
        width: 86,
        child: Column(
          children: [
            FutureBuilder<bool>(
              future: _permission,
              builder: (context, snapshot) {
                if (snapshot.data != true) return const SizedBox.shrink();
                return _eventAction(
                  l10n.communityCreate,
                  () => communityComingSoon(context),
                );
              },
            ),
            const SizedBox(height: 8),
            _eventAction(
              l10n.communityMyEvents,
              () => communityComingSoon(context),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _eventAction(String label, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    height: 20,
    child: FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: communityPrimary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w400,
        ),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    ),
  );

  Widget _buildList<T>({
    required Future<List<T>> future,
    required String emptyText,
    required Widget Function(T) card,
    bool Function(T)? matches,
  }) => FutureBuilder<List<T>>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done &&
          !snapshot.hasData) {
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: CircularProgressIndicator(color: communityPrimary),
          ),
        );
      }
      if (snapshot.hasError) {
        return CommunityFailure(error: snapshot.error, onRetry: _reloadSection);
      }
      final items = snapshot.data!
          .where((item) => matches?.call(item) ?? true)
          .toList();
      if (items.isEmpty) {
        return Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              emptyText,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        );
      }
      return Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: card(item),
            ),
        ],
      );
    },
  );
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final CommunityEvent event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return CommunityCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.name,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (event.location.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(event.location, style: text.bodySmall),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'Cupos disponibles: ${event.availablePlaces}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                CommunityImage(url: event.imageUrl, size: 76),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: null,
              child: const Text('Inscripción próximamente'),
            ),
          ],
        ),
      ),
    );
  }
}
