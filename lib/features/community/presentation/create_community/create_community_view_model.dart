import 'package:flutter/foundation.dart';

import '../../application/can_create_topic_community_use_case.dart';
import '../../application/create_topic_community_use_case.dart';
import '../../application/upload_community_icon_use_case.dart';
import '../../domain/community_icon.dart';
import '../../domain/new_topic_community.dart';
import 'create_community_state.dart';

class CreateCommunityViewModel extends ChangeNotifier {
  CreateCommunityViewModel({
    required this.checkPermission,
    required this.createCommunity,
    required this.uploadIcon,
  });

  final CanCreateTopicCommunityUseCase checkPermission;
  final CreateTopicCommunityUseCase createCommunity;
  final UploadCommunityIconUseCase uploadIcon;
  CreateCommunityState _state = const CreateCommunityState();
  CreateCommunityState get state => _state;
  bool _disposed = false;

  void _emit(CreateCommunityState value) {
    if (_disposed) return;
    _state = value;
    notifyListeners();
  }

  Future<void> refreshPermission() async {
    if (_state.isSubmitting) return;
    _emit(_state.copyWith(isCheckingPermission: true, canCreate: false));
    try {
      final allowed = await checkPermission.execute();
      _emit(_state.copyWith(isCheckingPermission: false, canCreate: allowed));
    } catch (error) {
      _emit(
        _state.copyWith(
          isCheckingPermission: false,
          canCreate: false,
          permissionError: error,
        ),
      );
    }
  }

  void change({
    String? name,
    String? description,
    String? topic,
    String? limit,
  }) {
    if (_state.isSubmitting) return;
    _emit(
      _state.copyWith(
        name: name,
        description: description,
        topic: topic,
        limit: limit,
      ),
    );
  }

  void selectIcon(CommunityIcon? icon) {
    if (_state.isSubmitting) return;
    _emit(_state.copyWith(clearIcon: true).copyWith(icon: icon));
  }

  void imageFailed(Object error) {
    if (!_state.isSubmitting) _emit(_state.copyWith(error: error));
  }

  Future<void> submit() async {
    final current = _state;
    if (current.isSubmitting ||
        current.isCheckingPermission ||
        !current.canCreate ||
        current.createdCommunity != null) {
      return;
    }
    final limit = int.tryParse(current.limit);
    if (current.name.trim().isEmpty ||
        current.topic.trim().isEmpty ||
        limit == null ||
        limit < 1 ||
        limit > 2147483647) {
      _emit(
        _state.copyWith(
          error: const FormatException(
            'Completa el nombre, el tópico y un límite de miembros válido mayor que cero.',
          ),
        ),
      );
      return;
    }
    _emit(_state.copyWith(isSubmitting: true));
    try {
      var url = current.uploadedIconUrl;
      if (current.icon != null && url == null) {
        url = await uploadIcon.execute(current.icon!);
        if (_disposed) return;
        _emit(_state.copyWith(uploadedIconUrl: url, isSubmitting: true));
      }
      final community = await createCommunity.execute(
        NewTopicCommunity(
          name: current.name,
          description: current.description,
          topic: current.topic,
          memberLimit: limit,
          iconUrl: url,
        ),
      );
      _emit(_state.copyWith(isSubmitting: false, createdCommunity: community));
    } catch (error) {
      _emit(_state.copyWith(isSubmitting: false, error: error));
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
