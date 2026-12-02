import '../domain/minigame_repository.dart';
import '../domain/minigame.dart';

class GetMinigameUseCase {
  const GetMinigameUseCase({required this.repository});
  final MinigameRepository repository;
  Future<Minigame> execute(int id) => repository.getMinigame(id);
}
