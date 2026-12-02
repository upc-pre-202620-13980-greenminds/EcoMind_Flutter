import 'package:flutter/widgets.dart';

// Feature-local copy until the shared ARB resources are updated in integration.
class GamificationSummaryStrings {
  GamificationSummaryStrings(BuildContext context)
    : _isSpanish = Localizations.localeOf(context).languageCode == 'es';

  final bool _isSpanish;

  String get title =>
      _isSpanish ? 'Progreso de gamificación' : 'Gamification progress';
  String get section => _isSpanish ? 'Tu progreso' : 'Your progress';
  String get balance => _isSpanish ? 'Saldo actual' : 'Current balance';
  String get currentStreak => _isSpanish ? 'Racha actual' : 'Current streak';
  String get consecutiveDays =>
      _isSpanish ? 'Días activos consecutivos' : 'Consecutive active days';
  String get longestStreak => _isSpanish ? 'Mejor racha' : 'Longest streak';
  String get personalBest => _isSpanish ? 'Récord personal' : 'Personal best';
  String get lastActivity => _isSpanish ? 'Última actividad' : 'Last activity';
  String get lastProtectedDay =>
      _isSpanish ? 'Último día protegido' : 'Last protected day';
  String get noActivity => _isSpanish
      ? 'Aún no tienes actividad registrada.'
      : 'You have no recorded activity yet.';
  String get loadFailed => _isSpanish
      ? 'No pudimos cargar tu progreso.'
      : 'We couldn’t load your progress.';
  String get refreshFailed => _isSpanish
      ? 'No pudimos actualizar tu progreso. Se muestran los últimos datos disponibles.'
      : 'We couldn’t refresh your progress. Showing the last available values.';

  String days(int count) {
    if (_isSpanish) return count == 1 ? '1 día' : '$count días';
    return count == 1 ? '1 day' : '$count days';
  }
}
