import 'package:ecomind_parents/features/community/infrastructure/community_repository_impl.dart';

import 'dart:async';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'expired local session is preserved as an authentication error',
    () async {
      final repository = CommunityRepositoryImpl(
        sessionRepository: _Sessions(expired: true),
      );
      await expectLater(
        repository.getDirectory('Lima'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            401,
          ),
        ),
      );
      await expectLater(
        repository.getTopicDirectory(),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            401,
          ),
        ),
      );
    },
  );

  test(
    'membership 401 is surfaced without waiting for the other request',
    () async {
      final repository = CommunityRepositoryImpl(
        sessionRepository: _Sessions(),
      );
      final delayed = Completer<http.Response>();
      await http.runWithClient(
        () async {
          try {
            await expectLater(
              repository.getDirectory('Lima'),
              throwsA(
                isA<ApiException>().having(
                  (error) => error.statusCode,
                  'status',
                  401,
                ),
              ),
            );
            expect(delayed.isCompleted, isFalse);
          } finally {
            delayed.complete(http.Response('[]', 200));
          }
        },
        () => MockClient((request) async {
          if (request.url.path.endsWith('/Memberships')) {
            return http.Response(
              '{"code":"UNAUTHORIZED","message":"Authentication is required"}',
              401,
            );
          }
          return delayed.future;
        }),
      );
    },
  );
}

class _Sessions implements SessionRepository {
  _Sessions({this.expired = false});
  final bool expired;
  @override
  Future<Session?> getSession() async => Session(
    accessToken: 'synthetic',
    accountId: 1,
    expiresAt: DateTime.now().add(Duration(hours: expired ? -1 : 1)),
  );
  @override
  Future<void> saveSession(Session session) async {}
  @override
  Future<void> clearSession() async {}
}
