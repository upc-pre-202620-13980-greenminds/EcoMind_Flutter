import 'package:flutter/widgets.dart';

/// Copy scoped to Rewards until the shared ARB files are integrated.
class RewardHistoryCopy {
  RewardHistoryCopy(BuildContext context)
    : _isSpanish = Localizations.localeOf(context).languageCode == 'es';

  final bool _isSpanish;

  String get title =>
      _isSpanish ? 'Historial de recompensas' : 'Reward history';
  String get from => _isSpanish ? 'Desde' : 'From';
  String get to => _isSpanish ? 'Hasta' : 'To';
  String get changeRange =>
      _isSpanish ? 'Cambiar rango de fechas' : 'Change date range';
  String get resetRange => _isSpanish ? 'Restablecer fechas' : 'Reset dates';
  String get apply => _isSpanish ? 'Aplicar' : 'Apply';
  String get rewards => _isSpanish ? 'Recompensas' : 'Rewards';
  String get loadMore => _isSpanish ? 'Cargar más' : 'Load more';
  String get empty => _isSpanish ? 'Historial vacío' : 'No rewards yet';
  String get noResults => _isSpanish ? 'Sin resultados' : 'No results';
  String get emptyMessage => _isSpanish
      ? 'No se registraron recompensas en estas fechas.'
      : 'No rewards were recorded for these dates.';
  String get unavailable => _isSpanish
      ? 'No se pudo cargar el historial.'
      : 'Could not load the reward history.';
  String get forbidden => _isSpanish
      ? 'No tienes acceso a este historial de recompensas.'
      : 'You do not have access to this reward history.';
  String get invalidRange => _isSpanish
      ? 'Elige un rango de fechas válido.'
      : 'Choose a valid date range.';

  String source(String type) {
    final (spanish, english) = switch (type) {
      'QUEST' => ('Reto completado', 'Quest completed'),
      'MINIGAME' => ('Minijuego completado', 'Minigame completed'),
      'COLLABORATIVE_QUEST' => ('Reto colaborativo', 'Collaborative quest'),
      'FAMILY_PLAN' => ('Plan familiar', 'Family plan'),
      'COMMUNITY_GOAL' => ('Meta comunitaria', 'Community goal'),
      'COMMUNITY_EVENT' => ('Evento comunitario', 'Community event'),
      'STREAK_BONUS' => (
        'Bonificación semanal por racha',
        'Weekly streak bonus',
      ),
      _ => ('Recompensa obtenida', 'Reward earned'),
    };
    return _isSpanish ? spanish : english;
  }
}
