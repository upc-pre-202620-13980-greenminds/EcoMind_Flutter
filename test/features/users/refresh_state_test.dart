import 'dart:async';

import 'package:ecomind_parents/features/users/application/get_my_family_use_case.dart';
import 'package:ecomind_parents/features/users/application/get_weekly_report_use_case.dart';
import 'package:ecomind_parents/features/users/domain/family.dart';
import 'package:ecomind_parents/features/users/domain/family_weekly_report.dart';
import 'package:ecomind_parents/features/users/presentation/family/family_view_model.dart';
import 'package:ecomind_parents/features/users/presentation/report/weekly_report_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

const family = Family(id: 1, name: 'Familia', commitment: '', members: []);
const otherFamily = Family(
  id: 2,
  name: 'Otra familia',
  commitment: '',
  members: [],
);
const report = FamilyWeeklyReport(
  familyName: 'Familia',
  completedQuests: 2,
  totalQuests: 3,
  achievementsEarned: 1,
);

void main() {
  test('a same-session family refresh preserves members and can clear a removed family', () async {
    final getFamily = _GetFamily();
    final model = FamilyViewModel(getMyFamily: getFamily);
    addTearDown(model.dispose);
    model.onFamilyChanged(family);
    getFamily.pending = Completer<Family?>();
    final refreshing = model.loadFamily(preserveCurrent: true);
    expect(model.state.family, family);
    expect(model.state.hasLoaded, isTrue);
    getFamily.pending!.complete(null);
    await refreshing;
    expect(model.state.family, isNull);
    expect(model.state.hasLoaded, isTrue);
  });

  test('the initial account load never displays the previous family', () async {
    final getFamily = _GetFamily()..pending = Completer<Family?>();
    final model = FamilyViewModel(getMyFamily: getFamily);
    addTearDown(model.dispose);
    model.onFamilyChanged(family);
    final loading = model.loadFamily();
    expect(model.state.family, isNull);
    expect(model.state.hasLoaded, isFalse);
    getFamily.pending!.complete(otherFamily);
    await loading;
    expect(model.state.family, otherFamily);
  });

  test('report refreshes retain same-family data and clear it when the family changes', () async {
    final getReport = _GetReport();
    final model = WeeklyReportViewModel(getWeeklyReport: getReport);
    addTearDown(model.dispose);
    await model.loadReport(family);
    getReport.pending = Completer<FamilyWeeklyReport>();
    final refresh = model.loadReport(family);
    expect(model.state.report, report);
    getReport.pending!.complete(report);
    await refresh;
    getReport.pending = Completer<FamilyWeeklyReport>();
    final changed = model.loadReport(otherFamily);
    expect(model.state.report, isNull);
    getReport.pending!.complete(
      const FamilyWeeklyReport(
        familyName: 'Otra familia',
        completedQuests: 0,
        totalQuests: 0,
        achievementsEarned: 0,
      ),
    );
    await changed;
    expect(model.state.report!.familyName, 'Otra familia');
  });
}

class _GetFamily implements GetMyFamilyUseCase {
  Completer<Family?>? pending;
  @override
  Future<Family?> execute() async => pending?.future ?? Future.value(family);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GetReport implements GetWeeklyReportUseCase {
  Completer<FamilyWeeklyReport>? pending;
  @override
  Future<FamilyWeeklyReport> execute(Family family) async =>
      pending?.future ?? Future.value(report);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
