import 'package:ecomind_parents/features/community/community_view_model_factory.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository_impl.dart';

import 'dart:async';
import 'dart:convert';

import 'package:ecomind_parents/core/api_exception.dart';
import 'package:ecomind_parents/features/community/domain/post_reactions.dart';
import 'package:ecomind_parents/features/community/domain/community_repository.dart';
import 'package:ecomind_parents/features/community/presentation/post_reactions_dialog.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'uses authenticated reaction endpoints and aggregates the current user',
    () async {
      final repository = CommunityRepositoryImpl(
        sessionRepository: _Sessions(),
      );
      final requests = <http.Request>[];
      await http.runWithClient(
        () async {
          final summary = await repository.getPostReactions(7);
          expect(summary.total, 3);
          expect(summary.counts[PostReactionType.like], 2);
          expect(summary.ownReaction, PostReactionType.love);
          await repository.setPostReaction(7, PostReactionType.sad);
          await repository.removePostReaction(7);
          expect(requests.map((request) => request.method), [
            'GET',
            'POST',
            'DELETE',
          ]);
        },
        () => MockClient((request) async {
          requests.add(request);
          expect(request.headers['authorization'], 'Bearer synthetic');
          if (request.method == 'GET') {
            expect(request.url.path, '/api/v1/Community/Posts/7/Reactions');
            return http.Response(
              jsonEncode([
                {'user_id': 2, 'reaction_type': 'LIKE'},
                {'user_id': 3, 'reaction_type': 'LIKE'},
                {'user_id': 1, 'reaction_type': 'LOVE'},
              ]),
              200,
            );
          }
          if (request.method == 'POST') {
            expect(request.url.path, '/api/v1/Community/Post-Reactions');
            expect(jsonDecode(request.body), {
              'post_id': 7,
              'reaction_type': 'sad',
            });
            return http.Response('{}', 200);
          }
          expect(request.url.path, '/api/v1/Community/Posts/7/Reactions');
          return http.Response('', 204);
        }),
      );
    },
  );

  test('rejects a summary returned after the account changes', () async {
    final sessions = _Sessions();
    final repository = CommunityRepositoryImpl(sessionRepository: sessions);
    await http.runWithClient(
      () async {
        await expectLater(
          repository.getPostReactions(7),
          throwsA(isA<ApiException>()),
        );
      },
      () => MockClient((request) async {
        sessions.current = Session(
          accessToken: 'another',
          accountId: 2,
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        );
        return http.Response('[]', 200);
      }),
    );
  });

  testWidgets('picker changes and removes the reaction and refreshes totals', (
    tester,
  ) async {
    final repository = _Reactions();
    final totals = <int>[];
    await _open(tester, repository, totals.add);
    expect(find.text('Choose your reaction'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(6));
    expect(find.text('Yours'), findsOneWidget);
    await tester.tap(find.text('Like'));
    await tester.pumpAndSettle();
    expect(repository.writes, 0);
    await tester.tap(find.text('Love'));
    await tester.pumpAndSettle();
    expect(repository.own, PostReactionType.love);
    expect(totals, [2, 2]);
    final remove = find.text('Remove my reaction');
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(repository.own, isNull);
    expect(totals.last, 1);
    expect(find.text('Remove my reaction'), findsNothing);
    expect(find.text('Choose your reaction'), findsOneWidget);
  });

  testWidgets('summary can switch to the picker without closing the dialog', (
    tester,
  ) async {
    final repository = _Reactions();
    await _open(tester, repository, (_) {}, picker: false);
    expect(find.text('Reactions'), findsOneWidget);
    expect(find.text('Yours'), findsNothing);
    expect(find.text('Remove my reaction'), findsNothing);
    await tester.tap(find.text('Love'));
    await tester.pumpAndSettle();
    expect(repository.writes, 0);
    await tester.tap(find.text('Choose your reaction'));
    await tester.pumpAndSettle();
    expect(find.text('Reactions'), findsNothing);
    expect(find.text('Yours'), findsOneWidget);
    await tester.tap(find.text('Love'));
    await tester.pumpAndSettle();
    expect(repository.writes, 1);
    expect(repository.own, PostReactionType.love);
  });

  testWidgets(
    'first reaction increases a zero counter and removal restores zero',
    (tester) async {
      final repository = _Reactions()
        ..own = null
        ..otherLikes = 0;
      final totals = <int>[];
      await _open(tester, repository, totals.add, picker: false);
      expect(find.text('0 reactions'), findsOneWidget);
      await tester.tap(find.text('Choose your reaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Love'));
      await tester.pumpAndSettle();
      expect(find.text('1 reactions'), findsOneWidget);
      expect(totals, [0, 1]);
      final remove = find.text('Remove my reaction');
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(totals, [0, 1, 0]);
    },
  );

  testWidgets('saving blocks duplicate input, back and barrier dismissal', (
    tester,
  ) async {
    final repository = _Reactions()..pending = Completer<void>();
    await _open(tester, repository, (_) {});
    await tester.tap(find.text('Love'));
    await tester.pump();
    await tester.tap(find.text('Funny'));
    await tester.tapAt(const Offset(1, 1));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(PostReactionsDialog), findsOneWidget);
    expect(repository.writes, 1);
    repository.pending!.complete();
    await tester.pumpAndSettle();
    final close = find.text('Close');
    await tester.ensureVisible(close);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byType(PostReactionsDialog), findsNothing);
  });

  testWidgets(
    'failed refresh after saving retries a read instead of another write',
    (tester) async {
      final repository = _Reactions();
      final totals = <int>[];
      await _open(tester, repository, totals.add);
      repository.failNextRead = true;
      await tester.tap(find.text('Love'));
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
      expect(totals, [2]);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(repository.writes, 1);
      expect(repository.own, PostReactionType.love);
      expect(find.text('Yours'), findsOneWidget);
      expect(totals, [2, 2]);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _open(
  WidgetTester tester,
  CommunityRepository repository,
  ValueChanged<int> onTotalChanged, {
  bool picker = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => PostReactionsDialog(
                viewModel: CommunityViewModelFactory(repository: repository)
                    .reactions(7),
                showPicker: picker,
                onTotalChanged: onTotalChanged,
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

class _Sessions implements SessionRepository {
  Session? current = Session(
    accessToken: 'synthetic',
    accountId: 1,
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );

  @override
  Future<Session?> getSession() async => current;
  @override
  Future<void> saveSession(Session session) async => current = session;
  @override
  Future<void> clearSession() async => current = null;
}

class _Reactions extends CommunityRepositoryImpl {
  _Reactions() : super(sessionRepository: _Sessions());

  PostReactionType? own = PostReactionType.like;
  int otherLikes = 1;
  int writes = 0;
  bool failNextRead = false;
  Completer<void>? pending;

  @override
  Future<PostReactions> getPostReactions(int postId) async {
    if (failNextRead) {
      failNextRead = false;
      throw StateError('Unavailable');
    }
    return PostReactions(
      counts: {
        PostReactionType.like: otherLikes,
        ?own: own == PostReactionType.like ? otherLikes + 1 : 1,
      },
      ownReaction: own,
    );
  }

  @override
  Future<void> setPostReaction(int postId, PostReactionType type) async {
    writes++;
    if (pending != null) await pending!.future;
    own = type;
  }

  @override
  Future<void> removePostReaction(int postId) async {
    writes++;
    own = null;
  }
}
