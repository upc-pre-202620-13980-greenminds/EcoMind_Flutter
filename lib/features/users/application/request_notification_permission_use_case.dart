import 'package:ecomind_parents/features/users/domain/push_notifier.dart';

class RequestNotificationPermissionUseCase {
  final PushNotifier pushNotifier;

  const new({required this.pushNotifier});

  Future<void> execute() {
    return pushNotifier.requestPermission();
  }
}
