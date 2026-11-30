import 'educational_material.dart';

abstract class LearningRepository {
  Future<List<EducationalMaterial>> getMaterials(LearningFilter filter);
  Future<EducationalMaterial> getMaterial(int id);
  Future<bool> toggleFavorite(int id);
  Future<TutorialProgress> getTutorialProgress();
  Future<TutorialProgress> nextTutorialStep();
  Future<TutorialProgress> completeTutorial();
}
