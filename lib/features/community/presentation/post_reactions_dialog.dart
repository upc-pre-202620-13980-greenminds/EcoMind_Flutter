import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:ecomind_parents/core/api_exception.dart';
import 'package:flutter/material.dart';

import '../domain/post_reactions.dart';
import 'post_reactions_view_model.dart';
import 'community_widgets.dart';

class PostReactionsDialog extends StatefulWidget {
  const PostReactionsDialog({
    super.key,
    required this.viewModel,
    required this.showPicker,
    required this.onTotalChanged,
  });

  final PostReactionsViewModel viewModel;
  final bool showPicker;
  final ValueChanged<int> onTotalChanged;

  @override
  State<PostReactionsDialog> createState() => _PostReactionsDialogState();
}

class _PostReactionsDialogState extends State<PostReactionsDialog> {
  PostReactionsViewModel get _vm => widget.viewModel;
  late bool _showPicker = widget.showPicker;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _vm.load();
    if (mounted && _vm.summary != null) {
      widget.onTotalChanged(_vm.summary!.total);
    }
  }

  Future<void> _mutate(PostReactionType? type) async {
    if (!_showPicker) return;
    final changed = await _vm.mutate(type);
    if (changed && mounted && _vm.summary != null) {
      widget.onTotalChanged(_vm.summary!.total);
    }
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l10n, PostReactionType type) => switch (type) {
    PostReactionType.like => l10n.communityReactionLike,
    PostReactionType.love => l10n.communityReactionLove,
    PostReactionType.funny => l10n.communityReactionFunny,
    PostReactionType.surprise => l10n.communityReactionSurprise,
    PostReactionType.sad => l10n.communityReactionSad,
    PostReactionType.angry => l10n.communityReactionAngry,
  };

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _vm, builder: _buildDialog);

  Widget _buildDialog(BuildContext context, Widget? child) {
    final l10n = AppLocalizations.of(context);
    final summary = _vm.summary;
    return PopScope(
      canPop: !_vm.saving,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width * 0.05,
          vertical: 24,
        ),
        backgroundColor: const Color(0xFFE4F5DA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(
                  _showPicker
                      ? l10n.communityChooseReaction
                      : l10n.communityReactionsTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (_vm.loading)
                  const Center(child: CircularProgressIndicator())
                else if (_vm.error != null) ...[
                  Text(
                    _vm.error is ApiException
                        ? communityError(_vm.error)
                        : l10n.communityReactionsError,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _load,
                      child: Text(l10n.communityReactionsRetry),
                    ),
                  ),
                ] else if (summary != null) ...[
                  Text(l10n.communityReactions(summary.total)),
                  if (!_showPicker)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setState(() => _showPicker = true),
                        icon: const Icon(Icons.add_reaction_outlined),
                        label: Text(l10n.communityChooseReaction),
                      ),
                    ),
                  for (final type in PostReactionType.values)
                    Material(
                      color: _showPicker && summary.ownReaction == type
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _showPicker && !_vm.saving
                            ? () => _mutate(type)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Image.asset(
                                type.imagePath,
                                width: 30,
                                height: 30,
                                excludeFromSemantics: true,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(_label(l10n, type))),
                              if (_showPicker &&
                                  summary.ownReaction == type) ...[
                                Flexible(
                                  child: Text(
                                    l10n.communityYourReaction,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall,
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Text('${summary.counts[type] ?? 0}'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_showPicker && summary.ownReaction != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _vm.saving ? null : () => _mutate(null),
                        child: Text(l10n.communityRemoveReaction),
                      ),
                    ),
                ],
                if (_vm.saving)
                  const Center(
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _vm.saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.communityReactionsClose),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
