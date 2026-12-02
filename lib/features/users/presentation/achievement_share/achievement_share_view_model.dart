import 'package:ecomind_parents/features/community/domain/community.dart';
import 'package:ecomind_parents/features/users/domain/achievement_share.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:flutter/foundation.dart';

class AchievementShareViewModel extends ChangeNotifier {
  AchievementShareViewModel({required this.repository, required this.awardId});

  final AchievementShareRepository repository;
  final String awardId;

  List<Community> _communities = const [];
  List<Community> get communities => _communities;
  int? _communityId;
  int? get communityId => _communityId;
  AchievementShareRequest? _draft;
  bool get destinationLocked => _draft != null;
  AchievementShare? _share;
  AchievementShare? get share => _share;
  UsersError? _error;
  UsersError? get error => _error;
  bool _busy = false;
  bool get busy => _busy;
  bool _disposed = false;

  void select(int communityId) {
    if (_busy ||
        _draft != null ||
        !_communities.any((community) => community.id == communityId)) {
      return;
    }
    _communityId = communityId;
    notifyListeners();
  }

  Future<void> load() => _run(() async {
    final result = await repository.load(awardId);
    _communities = result.communities;
    _draft = result.draft;
    _communityId =
        result.draft?.communityId ??
        (_communities.any((item) => item.id == _communityId)
            ? _communityId
            : null);
    _share = result.share;
  });

  Future<void> submit() => _run(() async {
    final communityId = _communityId;
    if (communityId == null || _share != null) return;
    try {
      _share = await repository.submit(awardId, communityId);
    } catch (_) {
      // Resolve any ambiguous result using the stored UUID before offering retry.
      try {
        final restored = await repository.load(awardId);
        _draft = restored.draft;
        _share = restored.share;
        _communities = restored.communities;
        _communityId =
            restored.draft?.communityId ??
            (_communities.any((item) => item.id == communityId)
                ? communityId
                : null);
      } catch (_) {
        // Leave the current selection alone until we can reload.
      }
      if (_share == null) rethrow;
    }
  });

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || _disposed) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } on UsersException catch (error) {
      _error = error.error;
      if (_error == UsersError.sessionExpired) {
        _share = null;
        _draft = null;
        _communityId = null;
        _communities = const [];
      }
    } catch (_) {
      _error = UsersError.unknown;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
