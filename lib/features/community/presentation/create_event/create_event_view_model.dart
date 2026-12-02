import 'package:flutter/foundation.dart';

import '../../application/can_create_community_events_use_case.dart';
import '../../application/create_community_event_use_case.dart';
import '../../application/upload_event_image_use_case.dart';
import '../../domain/community.dart';
import '../../domain/community_icon.dart';
import '../../domain/event_participation.dart';

enum EventFormError { name, capacity, schedule, coordinates }

class CreateEventViewModel extends ChangeNotifier {
  CreateEventViewModel({
    required this.checkCreationPermission,
    required this.createEvent,
    required this.uploadImage,
    required this.communityId,
  });
  final CanCreateCommunityEventsUseCase checkCreationPermission;
  final CreateCommunityEventUseCase createEvent;
  final UploadEventImageUseCase uploadImage;
  final int communityId;
  bool checkingPermission = true;
  bool canCreate = false;
  bool submitting = false;
  bool _disposed = false;
  Object? error;
  EventFormError? validation;
  CommunityIcon? image;
  String? _uploadedUrl;
  CommunityEvent? created;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> checkPermission() async {
    checkingPermission = true;
    canCreate = false;
    error = null;
    _notify();
    try {
      final allowed = await checkCreationPermission.execute();
      if (_disposed) return;
      canCreate = allowed;
    } catch (failure) {
      error = failure;
    } finally {
      checkingPermission = false;
      _notify();
    }
  }

  void selectImage(CommunityIcon? value) {
    if (submitting) return;
    image = value;
    _uploadedUrl = null;
    error = null;
    _notify();
  }

  void imageFailed(Object failure) {
    error = failure;
    _notify();
  }

  Future<void> submit({
    required String name,
    required String capacity,
    required String description,
    required String date,
    required String time,
    required String address,
    required String latitude,
    required String longitude,
  }) async {
    if (submitting || checkingPermission || !canCreate || created != null) {
      return;
    }
    validation = null;
    error = null;
    final limit = int.tryParse(capacity);
    final lat = double.tryParse(latitude.replaceAll(',', '.'));
    final lng = double.tryParse(longitude.replaceAll(',', '.'));
    final day = DateTime.tryParse(date);
    final clock = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time);
    if (name.trim().isEmpty || name.trim().length > 255) {
      validation = EventFormError.name;
    } else if (limit == null || limit < 1 || limit > 2147483647) {
      validation = EventFormError.capacity;
    } else if (day == null ||
        day.toIso8601String().substring(0, 10) != date ||
        clock == null ||
        int.parse(clock[1]!) > 23 ||
        int.parse(clock[2]!) > 59) {
      validation = EventFormError.schedule;
    } else if (lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      validation = EventFormError.coordinates;
    }
    if (validation != null) {
      _notify();
      return;
    }
    submitting = true;
    _notify();
    try {
      if (image != null && _uploadedUrl == null) {
        _uploadedUrl = await uploadImage.execute(image!);
        if (_disposed) return;
      }
      created = await createEvent.execute(
        NewCommunityEvent(
          communityId: communityId,
          name: name.trim(),
          description: description.trim(),
          date: date,
          startTime: '$time:00',
          location: address.trim(),
          latitude: lat!,
          longitude: lng!,
          capacity: limit!,
          imageUrl: _uploadedUrl,
        ),
      );
    } catch (failure) {
      error = failure;
    } finally {
      submitting = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
