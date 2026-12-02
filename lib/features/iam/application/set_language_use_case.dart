import 'package:ecomind_parents/features/iam/domain/app_preferences.dart';
import 'package:ecomind_parents/features/iam/domain/app_preferences_repository.dart';

class SetLanguageUseCase {
  final AppPreferencesRepository repository;

  const new({required this.repository});

  Future<void> execute(AppLanguage language) {
    return repository.saveLanguage(language);
  }
}
