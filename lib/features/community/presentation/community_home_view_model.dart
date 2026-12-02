import 'package:flutter/foundation.dart';

import '../application/get_community_directory_use_case.dart';
import '../application/get_topic_community_directory_use_case.dart';
import '../application/get_community_creator_name_use_case.dart';
import '../application/can_create_topic_community_use_case.dart';
import '../application/join_community_use_case.dart';
import '../application/leave_community_use_case.dart';
import '../application/get_current_locality_use_case.dart';
import '../application/get_saved_community_locality_use_case.dart';
import '../application/save_community_locality_use_case.dart';
import '../application/open_community_app_settings_use_case.dart';
import '../application/open_community_location_settings_use_case.dart';
import '../domain/community.dart';
import '../domain/community_location_repository.dart';

enum CommunityLocalityNotice { loadFailed, saveFailed, settingsFailed }

class CommunityHomeViewModel extends ChangeNotifier {
  CommunityHomeViewModel({
    required this.getDirectory,
    required this.getTopics,
    required this.getCreatorName,
    required this.canCreate,
    required this.joinCommunity,
    required this.leaveCommunity,
    this.getCurrentLocality,
    this.getSavedLocality,
    this.saveLocality,
    this.openAppSettings,
    this.openLocationSettings,
  });

  final GetCommunityDirectoryUseCase getDirectory;
  final GetTopicCommunityDirectoryUseCase getTopics;
  final GetCommunityCreatorNameUseCase getCreatorName;
  final CanCreateTopicCommunityUseCase canCreate;
  final JoinCommunityUseCase joinCommunity;
  final LeaveCommunityUseCase leaveCommunity;
  final GetCurrentLocalityUseCase? getCurrentLocality;
  final GetSavedCommunityLocalityUseCase? getSavedLocality;
  final SaveCommunityLocalityUseCase? saveLocality;
  final OpenCommunityAppSettingsUseCase? openAppSettings;
  final OpenCommunityLocationSettingsUseCase? openLocationSettings;

  String locality = 'Lima';
  String query = '';
  bool more = false;
  bool membersOnly = true;
  Community? selected;
  Community? localCommunity;
  bool joining = false;
  bool leaving = false;
  bool detectingLocality = false;
  bool savingLocality = false;
  LocalityFailure? localityFailure;
  CommunityLocalityNotice? notice;
  Object? error;
  int _localityVersion = 0;
  bool _disposed = false;
  Future<bool>? _permission;
  Future<bool> get permission => _permission ??= canCreate.execute();
  late Future<CommunityDirectory> directory = _loadInitialDirectory();
  bool get busy => joining || leaving || savingLocality;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<CommunityDirectory> _loadInitialDirectory() async {
    final version = _localityVersion;
    try {
      final saved = await getSavedLocality?.execute();
      if (!_disposed && version == _localityVersion && saved != null) {
        locality = saved;
        _notify();
      }
    } catch (_) {
      if (!_disposed) {
        notice = CommunityLocalityNotice.loadFailed;
        _notify();
      }
    }
    final result = await getDirectory.execute('');
    final joined = result.communities
        .where(
          (item) => !item.isTopic && result.membershipIds.contains(item.id),
        )
        .firstOrNull;
    if (!_disposed &&
        joined != null &&
        version == _localityVersion &&
        !more &&
        selected == null) {
      selected = joined;
      localCommunity = joined;
      locality = joined.locality;
      _notify();
    }
    return (
      communities: result.communities
          .where((item) => item.locality == locality)
          .toList(),
      membershipIds: result.membershipIds,
    );
  }

  Future<void> reload() async {
    if (_disposed) return;
    final request = more ? getTopics.execute() : getDirectory.execute(locality);
    directory = request;
    _notify();
    try {
      await request;
    } catch (_) {}
  }

  Future<String?> loadCreatorName(int accountId) =>
      getCreatorName.execute(accountId);

  CommunityLocalityNotice? takeNotice() {
    final value = notice;
    notice = null;
    return value;
  }

  void refreshPermission() {
    _permission = canCreate.execute();
    _notify();
  }

  void cancelDetection() {
    _localityVersion++;
    detectingLocality = false;
    localityFailure = null;
    _notify();
  }

  void showDirectory(bool showMore) {
    if (busy) return;
    cancelDetection();
    more = showMore;
    selected = showMore ? null : localCommunity;
    query = '';
    if (more) refreshPermission();
    _notify();
    if (!more && localCommunity != null) return;
    reload();
  }

  void search(String value) {
    query = value.trim().toLowerCase();
    _notify();
  }

  void toggleMembers() {
    membersOnly = !membersOnly;
    _notify();
  }

  List<Community> visibleCommunities(CommunityDirectory result) => result
      .communities
      .where(
        (item) =>
            (item.name.toLowerCase().contains(query) ||
                (more && (item.topic ?? '').toLowerCase().contains(query))) &&
            (!more || result.membershipIds.contains(item.id) == membersOnly),
      )
      .toList();

  Future<bool> _persistLocality(String value) async {
    savingLocality = true;
    _notify();
    try {
      await saveLocality?.execute(value);
      return !_disposed;
    } catch (_) {
      if (!_disposed) {
        notice = CommunityLocalityNotice.saveFailed;
        _notify();
      }
      return false;
    } finally {
      savingLocality = false;
      _notify();
    }
  }

  Future<bool> chooseLocality(String value) async {
    if (busy || _disposed) return false;
    cancelDetection();
    if (!await _persistLocality(value) || _disposed) return false;
    locality = value.trim();
    query = '';
    await reload();
    return true;
  }

  Future<bool> detectLocality() async {
    if (detectingLocality || busy || more || _disposed) return false;
    final version = ++_localityVersion;
    detectingLocality = true;
    localityFailure = null;
    _notify();
    try {
      final value = await getCurrentLocality?.execute();
      if (_disposed ||
          version != _localityVersion ||
          more ||
          selected != null ||
          value == null) {
        return false;
      }
      if (!await _persistLocality(value) ||
          _disposed ||
          version != _localityVersion) {
        return false;
      }
      locality = value;
      query = '';
      await reload();
      return true;
    } catch (failure) {
      if (!_disposed && version == _localityVersion) {
        localityFailure = failure is LocalityException
            ? failure.reason
            : LocalityFailure.locationUnavailable;
        _notify();
      }
      return false;
    } finally {
      if (!_disposed && version == _localityVersion) {
        detectingLocality = false;
        _notify();
      }
    }
  }

  Future<void> openSettings() async {
    try {
      if (localityFailure == LocalityFailure.permissionDeniedForever ||
          localityFailure == LocalityFailure.precisionInsufficient) {
        await openAppSettings?.execute();
      } else {
        await openLocationSettings?.execute();
      }
    } catch (_) {
      if (!_disposed) {
        notice = CommunityLocalityNotice.settingsFailed;
        _notify();
      }
    }
  }

  void selectCommunity(Community community) {
    selected = community;
    if (!community.isTopic) {
      localCommunity = community;
      locality = community.locality;
    }
    _notify();
  }

  Future<bool> join(Community community) async {
    if (busy || _disposed) return false;
    joining = true;
    error = null;
    _notify();
    try {
      await joinCommunity.execute(community.id);
      if (_disposed) return false;
      await reload();
      if (_disposed) return false;
      selectCommunity(community);
      return true;
    } catch (failure) {
      error = failure;
      return false;
    } finally {
      joining = false;
      _notify();
    }
  }

  Future<bool> leave() async {
    final community = selected;
    if (community == null || busy || _disposed) return false;
    leaving = true;
    error = null;
    _notify();
    try {
      await leaveCommunity.execute(community.id);
      if (_disposed) return false;
      if (localCommunity?.id == community.id) localCommunity = null;
      selected = null;
      more = community.isTopic;
      query = '';
      await reload();
      return !_disposed;
    } catch (failure) {
      error = failure;
      return false;
    } finally {
      leaving = false;
      _notify();
    }
  }

  void backToDirectory() {
    if (leaving || selected?.isTopic != true) return;
    selected = null;
    more = true;
    _notify();
    reload();
  }

  void onCreated(Community community) {
    more = true;
    membersOnly = true;
    query = '';
    selected = community;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _localityVersion++;
    super.dispose();
  }
}
