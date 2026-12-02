import 'package:ecomind_parents/features/users/domain/app_notification.dart';

// Alerts of the phone, outside the inbox (same idea as the student app)
abstract class PushNotifier {
  // From Android 13 and on iOS the parent has to allow the alerts
  Future<void> requestPermission();

  // Without the permission nothing is shown; languageTag sets the language
  // of the channel name shown in the settings of the phone
  Future<void> show(AppNotification notification, String languageTag);
}
