import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/features/iam/domain/app_preferences_repository.dart';

class GetAppPreferencesUseCase {
  final AppPreferencesRepository repository;

  const new({required this.repository});

  Future<AppPreferences> execute() {
    return repository.getPreferences();
  }
}
