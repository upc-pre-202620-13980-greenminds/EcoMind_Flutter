import 'package:ecomind_parents/features/community/infrastructure/community_repository_impl.dart';

import 'dart:convert';

import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/features/users/domain/achievement_share.dart';
import 'package:ecomind_parents/features/users/infrastructure/achievement_share_repository_impl.dart';
import 'package:ecomind_parents/features/users/infrastructure/local/achievement_share_dao.dart';
import 'package:ecomind_parents/features/users/infrastructure/remote/gamification_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'membership across localities and ambiguous POST recover one publication',
    () async {
      final sessions = _Sessions();
      final storage = _Shares();
      final repository = AchievementShareRepositoryImpl(
        sessions: sessions,
        communities: CommunityRepositoryImpl(sessionRepository: sessions),
        api: GamificationApi(),
        dao: storage,
      );
      Map<String, dynamic>? accepted;
      var posts = 0;
      await http.runWithClient(
        () async {
          final options = await repository.load('award');
          expect(options.communities.map((item) => item.name), [
            'Community in Cusco',
          ]);
          expect(options.draft, isNull);
          await expectLater(repository.submit('award', 7), throwsA(anything));
          final restored = await repository.load('award');
          expect(restored.share?.isPublished, isTrue);
          expect(restored.draft?.requestId, 'recorded-request');
          expect((await repository.submit('award', 7)).publicationId, 12);
          expect(posts, 1);
        },
        () => MockClient((request) async {
          final path = request.url.path;
          expect(request.headers['authorization'], 'Bearer synthetic');
          if (path.endsWith('/Memberships')) {
            return http.Response('[{"community_id":7}]', 200);
          }
          if (path.endsWith('/Communities')) {
            expect(request.url.queryParameters, isEmpty);
            return http.Response('''
          [{"id":7,"name":"Community in Cusco"},{"id":8,"name":"Not joined"}]
        ''', 200);
          }
          if (request.method == 'POST') {
            posts++;
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(storage.request?.requestId, body['requestId']);
            accepted = {
              ...body,
              'requestedBy': 4,
              'status': 'PUBLISHED',
              'publicationId': 12,
            };
            throw http.ClientException('Connection closed after acceptance');
          }
          expect(path, endsWith('/recorded-request'));
          return accepted == null
              ? http.Response('{}', 404)
              : http.Response(jsonEncode(accepted), 200);
        }),
      );
    },
  );
}

class _Shares extends AchievementShareDao {
  _Shares() : super(AppDatabase());

  AchievementShareRequest? request;

  @override
  Future<AchievementShareRequest?> find(int accountId, String awardId) async {
    expect(accountId, 4);
    return request;
  }

  @override
  Future<AchievementShareRequest> getOrCreate(
    int accountId,
    String awardId,
    int communityId,
  ) async {
    expect(accountId, 4);
    return request ??= (
      requestId: 'recorded-request',
      awardId: awardId,
      communityId: communityId,
    );
  }
}

class _Sessions implements SessionRepository {
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'synthetic',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
    accountId: 4,
  );

  @override
  Future<void> saveSession(Session session) async {}

  @override
  Future<void> clearSession() async {}
}
