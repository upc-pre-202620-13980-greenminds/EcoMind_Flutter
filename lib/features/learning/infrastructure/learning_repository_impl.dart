import 'dart:typed_data';

import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/learning/domain/educational_material.dart';
import 'package:ecomind_parents/features/learning/domain/learning_repository.dart';
import 'package:ecomind_parents/features/learning/infrastructure/local/learning_cache_dao.dart';
import 'package:ecomind_parents/features/learning/infrastructure/remote/learning_api.dart';
import 'package:http/http.dart' as http;

class LearningRepositoryImpl implements LearningRepository {
  LearningRepositoryImpl({
    required this.api,
    required this.cache,
    required this.sessionRepository,
  });
  final LearningApi api;
  final LearningCacheDao cache;
  final SessionRepository sessionRepository;
  DateTime? _lastRefresh;
  int? _lastAccount;
  Future<void>? _refreshing;
  bool _catalogLoaded = false;

  Future<Session> _session() async =>
      await sessionRepository.getSession() ??
      (throw StateError('Inicia sesión para ver tus materiales guardados.'));

  bool _online(Session session) => !session.isExpired(DateTime.now());

  Future<T> _authorized<T>(Future<T> Function(String) request) async {
    final session = await _session();
    if (!_online(session)) {
      throw StateError('Tu sesión expiró. Inicia sesión nuevamente.');
    }
    return request(session.accessToken);
  }

  Future<void> _refresh(Session session) async {
    if (_lastAccount != session.accountId) {
      _lastAccount = session.accountId;
      _lastRefresh = null;
      _refreshing = null;
      _catalogLoaded = false;
    }
    if (_lastRefresh != null &&
        DateTime.now().difference(_lastRefresh!) < const Duration(seconds: 30))
      return;
    if (_refreshing != null) return _refreshing;
    final task = _refreshFromServer(session);
    _refreshing = task;
    try {
      await task;
      _lastRefresh = DateTime.now();
      _catalogLoaded = true;
    } catch (_) {
      // Keep typing/searching responsive while the phone is offline.
      _lastRefresh = DateTime.now();
      rethrow;
    } finally {
      _refreshing = null;
    }
  }

  Future<void> _refreshFromServer(Session session) async {
    // Fetch the full Spanish catalog so every filter also works without a network.
    final hasCache = (await cache.all(session.accountId)).isNotEmpty;
    final materials = await api.getMaterials(
      session.accessToken,
      const LearningFilter(),
      timeout: hasCache ? const Duration(seconds: 15) : null,
    );
    final byId = {for (final item in materials) item.id: item};
    for (final change in await cache.pending(session.accountId)) {
      final serverItem = byId[change.id];
      if (serverItem == null) continue;
      final actual = serverItem.favorite == change.desired
          ? change.desired
          : await api.toggleFavorite(session.accessToken, change.id);
      byId[change.id] = serverItem.withFavorite(actual);
      if (actual == change.desired)
        await cache.clearPending(session.accountId, change.id);
    }
    await cache.saveAll(session.accountId, byId.values.toList());
  }

  @override
  Future<List<EducationalMaterial>> getMaterials(LearningFilter filter) async {
    final session = await _session();
    Object? failure;
    if (_online(session)) {
      try {
        await _refresh(session);
        if (filter.recentOnly) {
          final recent = await api.getMaterials(
            session.accessToken,
            const LearningFilter(recentOnly: true),
            timeout: const Duration(seconds: 15),
          );
          final desiredFavorites = {
            for (final change in await cache.pending(session.accountId))
              change.id: change.desired,
          };
          for (final item in recent.reversed) {
            await cache.save(session.accountId, desiredFavorites.containsKey(item.id)
                ? item.withFavorite(desiredFavorites[item.id]!) : item);
            await cache.viewed(session.accountId, item.id);
          }
        }
      } catch (error) {
        failure = error;
      }
    }
    final cached = await cache.all(session.accountId);
    if (failure != null && cached.isEmpty) throw failure;
    if (cached.isEmpty && !_catalogLoaded) {
      throw StateError(
        'Abre Aprendizaje una vez con conexión para guardar los materiales.',
      );
    }
    return cache.filtered(session.accountId, filter);
  }

  @override
  Future<EducationalMaterial> getMaterial(int id) async {
    final session = await _session();
    if (_online(session)) {
      try {
        var item = await api.getMaterial(session.accessToken, id);
        for (final change in await cache.pending(session.accountId)) {
          if (change.id == id) item = item.withFavorite(change.desired);
        }
        await cache.save(session.accountId, item);
        await cache.viewed(session.accountId, id);
        return item;
      } catch (_) {
        // A material already saved on this phone remains readable offline.
      }
    }
    final item = await cache.get(session.accountId, id);
    if (item == null)
      throw StateError('Este material aún no está guardado en el celular.');
    await cache.viewed(session.accountId, id);
    return item;
  }

  @override
  Future<bool> toggleFavorite(int id) async {
    final session = await _session();
    final current = await cache.get(session.accountId, id);
    if (current == null)
      throw StateError('Primero abre este material con conexión.');
    final desired = !current.favorite;
    await cache.setFavorite(session.accountId, id, desired, pending: true);
    _lastRefresh = null;
    if (_online(session)) {
      try {
        await _refresh(session);
      } catch (_) {
        // The desired state is reconciled with the server on the next refresh.
      }
    }
    return desired;
  }

  @override
  Future<Uint8List?> getImage(EducationalMaterial material) async {
    final session = await _session();
    final saved = await cache.image(session.accountId, material.id);
    if (saved != null) return saved;
    final uri = Uri.tryParse(material.imageUrl ?? '');
    if (!_online(session) ||
        uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http'))
      return null;
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200 || response.bodyBytes.length > 2000000)
        return null;
      await cache.saveImage(session.accountId, material.id, response.bodyBytes);
      return response.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<TutorialProgress> getTutorialProgress() =>
      _authorized(api.tutorialProgress);
  @override
  Future<TutorialProgress> nextTutorialStep() => _authorized(api.nextStep);
  @override
  Future<TutorialProgress> completeTutorial() => _authorized(api.complete);
}
