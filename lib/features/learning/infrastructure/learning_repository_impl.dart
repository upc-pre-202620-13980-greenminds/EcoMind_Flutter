import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:ecomind_parents/features/learning/domain/learning_repository.dart';
import 'package:ecomind_parents/features/learning/infrastructure/remote/learning_api.dart';

class LearningRepositoryImpl implements LearningRepository {
  LearningRepositoryImpl({required this.api, required this.sessionRepository});
  final LearningApi api;
  final SessionRepository sessionRepository;

  Future<T> _authorized<T>(Future<T> Function(String) request) async {
    final session = await sessionRepository.getSession();
    if (session == null || session.isExpired(DateTime.now())) {
      throw StateError('Tu sesión expiró. Inicia sesión nuevamente.');
    }
    return request(session.accessToken);
  }

  @override
  Future<List<EducationalMaterial>> getMaterials(LearningFilter filter) =>
      _authorized((token) => api.getMaterials(token, filter));
  @override
  Future<EducationalMaterial> getMaterial(int id) =>
      _authorized((token) => api.getMaterial(token, id));
  @override
  Future<bool> toggleFavorite(int id) =>
      _authorized((token) => api.toggleFavorite(token, id));
  @override
  Future<TutorialProgress> getTutorialProgress() =>
      _authorized(api.tutorialProgress);
  @override
  Future<TutorialProgress> nextTutorialStep() => _authorized(api.nextStep);
  @override
  Future<TutorialProgress> completeTutorial() => _authorized(api.complete);
}
