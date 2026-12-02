import 'package:flutter/foundation.dart';

import '../application/get_post_reactions_use_case.dart';
import '../application/set_post_reaction_use_case.dart';
import '../application/remove_post_reaction_use_case.dart';
import '../domain/post_reactions.dart';

class PostReactionsViewModel extends ChangeNotifier {
  PostReactionsViewModel({
    required this.postId,
    required this.getReactions,
    required this.setReaction,
    required this.removeReaction,
  });
  final int postId;
  final GetPostReactionsUseCase getReactions;
  final SetPostReactionUseCase setReaction;
  final RemovePostReactionUseCase removeReaction;
  PostReactions? summary;
  Object? error;
  bool loading = true;
  bool saving = false;
  int _version = 0;
  bool _disposed = false;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    if (_disposed || saving) return;
    final version = ++_version;
    loading = true;
    error = null;
    summary = null;
    _notify();
    try {
      final result = await getReactions.execute(postId);
      if (!_disposed && version == _version) summary = result;
    } catch (failure) {
      if (!_disposed && version == _version) error = failure;
    } finally {
      if (!_disposed && version == _version) {
        loading = false;
        _notify();
      }
    }
  }

  Future<bool> mutate(PostReactionType? type) async {
    if (saving ||
        loading ||
        summary == null ||
        summary!.ownReaction == type ||
        _disposed) {
      return false;
    }
    final version = ++_version;
    saving = true;
    error = null;
    _notify();
    try {
      if (type == null) {
        await removeReaction.execute(postId);
      } else {
        await setReaction.execute(postId, type);
      }
      if (_disposed || version != _version) return false;
      final result = await getReactions.execute(postId);
      if (_disposed || version != _version) return false;
      summary = result;
      return true;
    } catch (failure) {
      if (!_disposed && version == _version) {
        summary = null;
        error = failure;
      }
      return false;
    } finally {
      if (!_disposed && version == _version) {
        saving = false;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _version++;
    super.dispose();
  }
}
