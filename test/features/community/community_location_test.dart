import 'package:ecomind_parents/features/community/community_view_model_factory.dart';
import 'package:ecomind_parents/features/community/infrastructure/community_repository_impl.dart';

import 'dart:async';

import 'package:ecomind_parents/core/app_database.dart';
import 'package:ecomind_parents/features/community/infrastructure/local/community_locality_dao.dart';
import 'package:ecomind_parents/features/community/infrastructure/local_community_locality_repository.dart';

import 'package:ecomind_parents/features/community/domain/community.dart';
import 'package:ecomind_parents/features/community/domain/community_locality_repository.dart';
import 'package:ecomind_parents/features/community/domain/community_location_repository.dart';
import 'package:ecomind_parents/features/community/presentation/community_home_page.dart';
import 'package:ecomind_parents/features/iam/domain/session.dart';
import 'package:ecomind_parents/features/iam/domain/session_repository.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saved locality belongs to the authenticated account and survives repository recreation', () async {
    final sessions = _AccountSessions();
    final dao = _LocalityDao();
    var repository = LocalCommunityLocalityRepository(
      sessions: sessions,
      dao: dao,
    );
    await repository.saveLocality('  Cusco  ');
    sessions.accountId = 2;
    expect(await repository.getLocality(), isNull);
    await repository.saveLocality('Arequipa');
    sessions.accountId = 1;
    repository = LocalCommunityLocalityRepository(sessions: sessions, dao: dao);
    expect(await repository.getLocality(), 'Cusco');
    sessions.accountId = 2;
    expect(await repository.getLocality(), 'Arequipa');
  });

  test(
    'a locality read is discarded if the signed in account changes',
    () async {
      final sessions = _AccountSessions();
      final dao = _LocalityDao()..pending = Completer<String?>();
      final repository = LocalCommunityLocalityRepository(
        sessions: sessions,
        dao: dao,
      );
      final read = repository.getLocality();
      await Future<void>.delayed(Duration.zero);
      sessions.accountId = 2;
      dao.pending!.complete('Cusco');
      expect(await read, isNull);
    },
  );

  testWidgets('manual locality is restored when Community is recreated', (
    tester,
  ) async {
    final preferences = _Localities();
    await _open(tester, _Directory(), _Locations(), preferences: preferences);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Arequipa');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(preferences.value, 'Arequipa');
    await tester.pumpWidget(const SizedBox.shrink());
    await _open(tester, _Directory(), _Locations(), preferences: preferences);
    expect(find.text('Locality: Arequipa'), findsOneWidget);
  });

  testWidgets(
    'GPS locality is saved and restored without another GPS request',
    (tester) async {
      final preferences = _Localities();
      final locations = _Locations();
      await _open(tester, _Directory(), locations, preferences: preferences);
      await tester.tap(find.text('Detect location'));
      await tester.pumpAndSettle();
      expect(preferences.value, 'Cusco');
      await tester.pumpWidget(const SizedBox.shrink());
      final restartedLocations = _Locations();
      await _open(
        tester,
        _Directory(),
        restartedLocations,
        preferences: preferences,
      );
      expect(find.text('Locality: Cusco'), findsOneWidget);
      expect(find.text('Cusco Green Community'), findsOneWidget);
      expect(restartedLocations.calls, 0);
    },
  );

  testWidgets('a storage failure preserves the previous locality', (
    tester,
  ) async {
    final preferences = _Localities()..failSave = true;
    await _open(tester, _Directory(), _Locations(), preferences: preferences);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Arequipa');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Locality: Lima'), findsOneWidget);
    expect(
      find.text('Your locality could not be saved. Try again.'),
      findsOneWidget,
    );
    expect(preferences.value, isNull);
  });

  testWidgets('saving the same locality retries the directory query', (
    tester,
  ) async {
    final directory = _Directory();
    await _open(tester, directory, _Locations());
    final previousCalls = directory.localities.length;
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(directory.localities.length, previousCalls + 1);
    expect(directory.localities.last, 'Lima');
  });
  testWidgets(
    'detects only on demand, blocks duplicate taps and filters by locality',
    (tester) async {
      final locations = _Locations()..pending = Completer<String>();
      final directory = _Directory();
      await _open(tester, directory, locations);
      expect(locations.calls, 0);
      await tester.tap(find.text('Detect location'));
      await tester.pump();
      expect(find.text('Detecting locality...'), findsOneWidget);
      await tester.tap(find.text('Detecting locality...'));
      expect(locations.calls, 1);
      locations.pending!.complete('Cusco');
      await tester.pumpAndSettle();
      expect(find.text('Locality: Cusco'), findsOneWidget);
      expect(directory.localities.last, 'Cusco');
      expect(find.text('Cusco Green Community'), findsOneWidget);
    },
  );

  testWidgets('permission denial preserves the manual fallback and can retry', (
    tester,
  ) async {
    final locations = _Locations()..failure = LocalityFailure.permissionDenied;
    final directory = _Directory();
    await _open(tester, directory, locations);
    await tester.tap(find.text('Detect location'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Location permission was denied'),
      findsOneWidget,
    );
    expect(find.text('Locality: Lima'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    locations.failure = null;
    await tester.tap(find.text('Detect location'));
    await tester.pumpAndSettle();
    expect(find.text('Locality: Cusco'), findsOneWidget);
    expect(find.textContaining('Location permission was denied'), findsNothing);
  });

  testWidgets(
    'disabled services and permanent denial offer the appropriate settings',
    (tester) async {
      final locations = _Locations()
        ..failure = LocalityFailure.locationDisabled;
      await _open(tester, _Directory(), locations);
      await tester.tap(find.text('Detect location'));
      await tester.pumpAndSettle();
      final settings = find.text('Open settings');
      await tester.ensureVisible(settings);
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(locations.locationSettings, 1);
      locations.failure = LocalityFailure.permissionDeniedForever;
      await tester.ensureVisible(find.text('Detect location'));
      await tester.tap(find.text('Detect location'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(settings);
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(locations.appSettings, 1);
      locations.failure = LocalityFailure.precisionInsufficient;
      await tester.ensureVisible(find.text('Detect location'));
      await tester.tap(find.text('Detect location'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Enable precise location'), findsOneWidget);
      await tester.ensureVisible(settings);
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(locations.appSettings, 2);
    },
  );

  testWidgets('a late detection cannot replace a manually selected locality', (
    tester,
  ) async {
    final locations = _Locations()..pending = Completer<String>();
    final directory = _Directory();
    await _open(tester, directory, locations);
    await tester.tap(find.text('Detect location'));
    await tester.pump();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Arequipa');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    locations.pending!.complete('Cusco');
    await tester.pumpAndSettle();
    expect(find.text('Locality: Arequipa'), findsOneWidget);
    expect(directory.localities.last, 'Arequipa');
    expect(tester.takeException(), isNull);
  });
}

Future<void> _open(
  WidgetTester tester,
  _Directory directory,
  _Locations locations, {
  CommunityLocalityRepository? preferences,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CommunityHomePage(
          viewModels: CommunityViewModelFactory(
            repository: directory,
            locationRepository: locations,
            localityRepository: preferences,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Detect location'));
}

class _Locations implements CommunityLocationRepository {
  int calls = 0;
  int appSettings = 0;
  int locationSettings = 0;
  LocalityFailure? failure;
  Completer<String>? pending;

  @override
  Future<String> getCurrentLocality() async {
    calls++;
    if (failure != null) throw LocalityException(failure!);
    return pending == null ? 'Cusco' : await pending!.future;
  }

  @override
  Future<void> openAppSettings() async {
    appSettings++;
  }

  @override
  Future<void> openLocationSettings() async {
    locationSettings++;
  }
}

class _Directory extends CommunityRepositoryImpl {
  _Directory() : super(sessionRepository: _Sessions());
  final localities = <String>[];

  @override
  Future<bool> canCreateTopicCommunity() async => false;

  @override
  Future<CommunityDirectory> getDirectory(String locality) async {
    localities.add(locality);
    return (
      communities: locality == 'Cusco' || locality.isEmpty
          ? [
              const Community(
                id: 7,
                name: 'Cusco Green Community',
                description: '',
                locality: 'Cusco',
              ),
            ]
          : <Community>[],
      membershipIds: <int>{},
    );
  }
}

class _Sessions implements SessionRepository {
  @override
  Future<Session?> getSession() async => null;
  @override
  Future<void> saveSession(Session session) async {}
  @override
  Future<void> clearSession() async {}
}

class _Localities implements CommunityLocalityRepository {
  String? value;
  bool failSave = false;

  @override
  Future<String?> getLocality() async => value;

  @override
  Future<void> saveLocality(String locality) async {
    if (failSave) throw StateError('Storage unavailable');
    value = locality;
  }
}

class _AccountSessions implements SessionRepository {
  int accountId = 1;

  @override
  Future<Session?> getSession() async => Session(
    accountId: accountId,
    accessToken: 'synthetic',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );

  @override
  Future<void> saveSession(Session session) async {}

  @override
  Future<void> clearSession() async {}
}

class _LocalityDao extends CommunityLocalityDao {
  _LocalityDao() : super(AppDatabase());

  final values = <int, String>{};
  Completer<String?>? pending;

  @override
  Future<String?> getLocality(int accountId) async =>
      pending == null ? values[accountId] : await pending!.future;

  @override
  Future<void> saveLocality(int accountId, String locality) async {
    values[accountId] = locality;
  }
}
