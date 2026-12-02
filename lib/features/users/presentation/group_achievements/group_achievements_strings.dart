// Feature strings stay here until the shared ARB files can be updated.
class GroupAchievementsStrings {
  const GroupAchievementsStrings(this.isSpanish);

  final bool isSpanish;

  String get title => isSpanish ? 'Logros grupales' : 'Group achievements';
  String get familyTitle =>
      isSpanish ? 'Logros familiares' : 'Family achievements';
  String get communityTitle =>
      isSpanish ? 'Logros de la comunidad' : 'Community achievements';
  String get earned => isSpanish ? 'Obtenido' : 'Earned';
  String get pending => isSpanish ? 'Pendiente' : 'Pending';
  String get unknownAchievement => isSpanish ? 'Logro' : 'Achievement';
  String get noGroups => isSpanish
      ? 'Aquí podrás ver los logros de tus grupos cuando formes parte de uno.'
      : 'Join a group to see its achievements here.';
  String get noFamilyAchievements => isSpanish
      ? 'Esta familia aún no tiene logros para mostrar.'
      : 'This family has no achievements to show yet.';
  String get noCommunityAchievements => isSpanish
      ? 'Esta comunidad aún no ha obtenido logros.'
      : 'This community has not earned any achievements yet.';
  String get viewCommunity =>
      isSpanish ? 'Ver logros de comunidades' : 'View community achievements';
  String get viewFamily =>
      isSpanish ? 'Ver logros familiares' : 'View family achievements';
  String get changeGroup => isSpanish ? 'Cambiar de grupo' : 'Change group';
  String get chooseGroup => isSpanish ? 'Elige un grupo' : 'Choose a group';
  String get refreshGroups =>
      isSpanish ? 'Actualizar grupos' : 'Refresh groups';
  String get forbidden => isSpanish
      ? 'Ya no tienes permiso para ver los logros de este grupo.'
      : 'You no longer have permission to view this group’s achievements.';
  String get signInRequired => isSpanish
      ? 'Inicia sesión para consultar los logros de tus grupos.'
      : 'Sign in to see your group achievements.';

  String awarded(String date) =>
      isSpanish ? 'Otorgado el $date' : 'Awarded $date';
}
