// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'EcoMind';

  @override
  String get logoDescription => 'Logotipo de EcoMind';

  @override
  String get navStore => 'Tienda';

  @override
  String get navRanking => 'Ranking';

  @override
  String get rankingLocal => 'Local';

  @override
  String get rankingGlobal => 'Global';

  @override
  String get rankingFriends => 'Amigos';

  @override
  String get rankingFamilies => 'Familias';

  @override
  String get rankingDaily => 'Diario';

  @override
  String get rankingWeekly => 'Semanal';

  @override
  String get rankingMonthly => 'Mensual';

  @override
  String get rankingAllTime => 'Histórico';

  @override
  String get rankingLoading => 'Cargando rankings…';

  @override
  String get rankingLocked => 'Completa una actividad para acceder al ranking';

  @override
  String get rankingLockedDescription =>
      'Debes haber completado una actividad en los últimos siete días.';

  @override
  String get rankingSessionRequired =>
      'Vuelve a iniciar sesión para ver el ranking';

  @override
  String get rankingLoadFailed => 'No pudimos cargar el ranking';

  @override
  String get rankingLoadFailedDescription =>
      'Comprueba tu conexión y vuelve a intentarlo.';

  @override
  String get rankingRetry => 'Reintentar';

  @override
  String get rankingEmpty => 'No hay información disponible';

  @override
  String get rankingLocalityRequired =>
      'Elige tu localidad para ver el ranking local';

  @override
  String get rankingLocalityDescription =>
      'Únete a una comunidad local para comparar tus EcoPoints con otros miembros.';

  @override
  String get rankingChooseLocality => 'Ir a Comunidades';

  @override
  String get rankingYourFamily => 'Tu familia';

  @override
  String get rankingYourPosition => 'Tu posición';

  @override
  String rankingPosition(String position, String points) {
    return '#$position · $points EcoPoints';
  }

  @override
  String get rankingNoPosition => 'Sin posición en este período';

  @override
  String get rankingToday => 'Hoy';

  @override
  String get rankingThisWeek => 'Esta semana';

  @override
  String get rankingThisMonth => 'Este mes';

  @override
  String rankingTopForPeriod(String period) {
    return 'Primeros 20 · $period';
  }

  @override
  String get rankingEcopoints => 'EcoPoints';

  @override
  String rankingCurrentName(String name) {
    return '$name (tú)';
  }

  @override
  String get navMainMenu => 'Retos';

  @override
  String get navProgress => 'Progreso';

  @override
  String get progressActive => 'En curso';

  @override
  String get progressFamily => 'Reto familiar';

  @override
  String get progressFinished => 'Terminados';

  @override
  String get progressSeeMore => 'Ver más';

  @override
  String get progressViewHistory => 'Ver historial';

  @override
  String get progressHistory => 'Historial de retos';

  @override
  String get progressEmptyActive => 'No tienes ninguna actividad activa.';

  @override
  String get progressEmptyFamily => '¡Crea un plan familiar para empezar!';

  @override
  String get progressEmptyFinished =>
      'No has completado ninguna actividad. ¡Empieza una!';

  @override
  String get progressUnavailableQuest => 'Reto no disponible';

  @override
  String get progressMissingDate => 'Fecha de finalización no disponible';

  @override
  String progressCompletedOn(String date) {
    return 'Completado el $date';
  }

  @override
  String get progressLoadError =>
      'No pudimos actualizar tu progreso. Desliza hacia abajo o vuelve a intentarlo.';

  @override
  String get progressCreateFamilyPlan => 'Crear plan familiar';

  @override
  String get progressShowCompletions => 'Mostrar otras finalizaciones';

  @override
  String get progressHideCompletions => 'Ocultar otras finalizaciones';

  @override
  String get navCommunity => 'Comunidad';

  @override
  String get navProfile => 'Perfil';

  @override
  String get topBarNotifications => 'Notificaciones';

  @override
  String get topBarSettings => 'Ajustes';

  @override
  String get comingSoonTitle => 'Próximamente';

  @override
  String get comingSoonMessage => 'Esta sección estará disponible pronto.';

  @override
  String get loading => 'Cargando';

  @override
  String get signInEmailLabel => 'Correo electrónico';

  @override
  String get signInPasswordLabel => 'Contraseña';

  @override
  String get signInButton => 'Iniciar sesión';

  @override
  String get signInNoAccount => '¿No tienes una cuenta?';

  @override
  String get signInSignUpLink => 'Regístrate';

  @override
  String get signInVerifyEmailHint =>
      'Si acabas de registrarte, primero verifica tu correo.';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get signUpNameLabel => 'Nombre';

  @override
  String get signUpConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get signUpTermsPrefix => 'Acepto los';

  @override
  String get signUpTermsLink => 'términos y la política';

  @override
  String get signUpTermsCheckbox => 'Acepto los términos y la política';

  @override
  String get signUpButton => 'Registrarme';

  @override
  String get signUpHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get termsTitle => 'Términos y política';

  @override
  String get termsBody =>
      'Versión 1.2 · Actualizado el 12 de noviembre de 2026\n\n1. Acerca de EcoMind\nEcoMind es una aplicación académica de sostenibilidad y aprendizaje desarrollada por el equipo del proyecto GreenMinds como parte de un curso universitario de la UPC. Estos términos comprenden el acceso a la cuenta y las funciones de actividades, familia, comunidad, aprendizaje y recompensas disponibles en esta versión. Su disponibilidad puede variar durante el desarrollo del proyecto.\n\n2. Cuenta y aceptación\nRegístrate con información que tengas autorización para utilizar. Lee estos términos y la información de privacidad antes de marcar la casilla de aceptación. Mantén en privado tu contraseña, los códigos de verificación y los enlaces de recuperación. Tu correo se utiliza para verificar el registro y recuperar el acceso. Cierra sesión después de usar un dispositivo compartido. Dejar de usar la aplicación no elimina la cuenta; consulta la sección 7. Si no estás de acuerdo, no completes el registro o deja de utilizar la cuenta.\n\n3. Menores y adultos responsables\nLos menores solo pueden participar con la intervención y las autorizaciones legalmente necesarias de su padre, madre o tutor. El uso escolar debe coordinarse con un adulto responsable. Vincular cuentas como familia no verifica que un participante sea padre, madre o tutor legal de un menor. Seleccionar Estudiante o Padre/Madre es una elección de perfil; no verifica la edad, la tutela ni la autorización parental. No proporciones información de otro menor sin la autoridad necesaria.\n\n4. Información utilizada por la aplicación\nEl registro utiliza nombre, correo, contraseña y rol de perfil. El servidor guarda un hash de la contraseña; la aplicación conserva las credenciales de sesión en el dispositivo mientras mantengas la sesión iniciada. Según las funciones utilizadas, el servidor también conserva datos del perfil, relaciones familiares y de amistad, compromisos, actividades y progreso, puntos y logros, participación comunitaria, preferencias de aprendizaje y registros de compras o movimientos de gemas. Proporciona solo la información necesaria para la actividad elegida.\n\n5. Finalidad y visibilidad\nEstos registros permiten gestionar el acceso, la verificación y recuperación de la cuenta, las funciones solicitadas, el progreso y las recompensas, y la validación del proyecto. Tu nombre, avatar, publicaciones, reacciones, logros compartidos o participación pueden ser visibles para otros participantes mediante las funciones de familia, amistades o comunidad correspondientes. No consideres privado el contenido comunitario. No publiques contraseñas, enlaces de recuperación, la ubicación exacta de tu vivienda, información sensible ni imágenes de otras personas sin permiso. Aceptar estos términos no autoriza publicidad ajena a estas finalidades ni el uso ilimitado de imágenes personales.\n\n6. Proveedores de servicios y pagos\nAzure aloja el backend y la base de datos configurados y procesa los registros almacenados de la aplicación. Azure Communication Services Email procesa la dirección del destinatario y el mensaje de verificación o recuperación. Resend puede utilizarse si se configura en otro entorno del proyecto. Cloudinary procesa las imágenes de eventos que se suben mediante las funciones de comunidad. Las versiones de desarrollo pueden registrar códigos de verificación y tokens de recuperación en la salida del servidor, visible para el equipo del proyecto; utiliza cuentas de prueba en las demostraciones compartidas. Las pantallas de pago de esta versión académica utilizan un entorno de prueba (sandbox) y no se han validado para compras reales. No ingreses datos reales de tarjetas ni de cuentas bancarias; utiliza solo los datos de prueba indicados. Los menores deben contar con su adulto responsable. Nunca envíes datos de pago mediante publicaciones comunitarias o mensajes de soporte.\n\n7. Control de tu información\nCerrar sesión elimina las credenciales de sesión de este dispositivo; no elimina la cuenta del servidor ni los registros compartidos. Tampoco cierra sesiones en otros dispositivos ni invalida las credenciales de acceso que el servidor ya haya emitido antes de su vencimiento. Contacta al equipo del proyecto si sospechas que tu cuenta o dispositivo han sido comprometidos. Desinstalar la aplicación tampoco elimina los datos del backend. Esta versión no ofrece una pantalla para eliminar la cuenta o exportar datos por cuenta propia. Puedes solicitar acceso, rectificación, cancelación o eliminación, u oponerte a un uso de tu información, mediante el contacto del equipo GreenMinds que te proporcionó esta versión académica, utilizando ese canal privado del curso o proyecto. Identifica el correo de la cuenta, pero nunca envíes una contraseña, código o enlace de recuperación. Las solicitudes requieren atención manual y una verificación de identidad apropiada. Los datos se utilizan para las funciones descritas y la validación académica; esta versión no implementa un plazo fijo de eliminación automática de las cuentas.\n\n8. Participación, contenido y seguridad\nRespeta a los demás participantes. No acoses, suplantes identidades, manipules resultados, hagas un uso indebido de las cuentas ni intentes acceder sin autorización. Completa las actividades con honestidad y elige acciones seguras y apropiadas para tu edad y entorno. Respeta la autoría, las fuentes y las licencias de los materiales educativos y del contenido compartido. Las actividades son orientación educativa y no sustituyen el asesoramiento profesional de seguridad ni los servicios de emergencia.\n\n9. Puntos, recompensas y afirmaciones ambientales\nLos EcoPoints, las gemas, rachas, posiciones en clasificaciones y logros representan participación dentro de EcoMind. No son dinero, inversiones ni evidencia de ahorro ambiental medido. Completar una actividad no certifica por sí mismo una reducción en el uso de agua o energía, o en las emisiones o los residuos. Cualquier estimación debe interpretarse con su fuente y limitaciones.\n\n10. Disponibilidad y actualizaciones\nEcoMind es un proyecto académico y puede presentar funciones incompletas, interrupciones o errores. No lo utilices como único registro de información esencial. Las actualizaciones de estos términos indicarán su versión y fecha y podrán consultarse desde el registro o tu cuenta. Estos términos no eliminan derechos irrenunciables reconocidos por la normativa aplicable. Para consultas sobre cuenta, privacidad o contenido, contacta al equipo GreenMinds mediante el canal privado del proyecto por el que recibiste esta versión.';

  @override
  String get verifyEmailSubtitle => '¡Ya casi terminas!';

  @override
  String verifyEmailMessage(String email) {
    return 'Enviamos un correo a $email. Revisa tu bandeja de entrada e ingresa el código.';
  }

  @override
  String get verifyEmailCodeLabel => 'Código de confirmación';

  @override
  String get verifyEmailButton => 'Confirmar correo';

  @override
  String get verifyEmailResend => 'Reenviar código';

  @override
  String get verifyEmailCodeResent => 'Te enviamos un código nuevo.';

  @override
  String get verifyEmailGoBack => 'Volver';

  @override
  String get errorEmailRequired => 'Ingresa tu correo electrónico.';

  @override
  String get errorEmailInvalid => 'Ingresa un correo electrónico válido.';

  @override
  String get errorPasswordRequired => 'Ingresa tu contraseña.';

  @override
  String get errorInvalidCredentials =>
      'El correo o la contraseña son incorrectos.';

  @override
  String get errorNameInvalid => 'Ingresa tu nombre (de 2 a 120 caracteres).';

  @override
  String get errorPasswordPolicy =>
      'La contraseña debe tener entre 8 y 72 caracteres, con al menos una letra y un número.';

  @override
  String get errorPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get errorTermsRequired => 'Debes aceptar los términos y la política.';

  @override
  String get errorEmailConflict =>
      'Este correo electrónico ya está registrado.';

  @override
  String get errorCodeFormat => 'Ingresa el código de 6 dígitos.';

  @override
  String get errorCodeInvalid => 'El código de verificación no es válido.';

  @override
  String get errorCodeExpired =>
      'El código de verificación venció. Solicita uno nuevo.';

  @override
  String get errorCodeAttempts =>
      'Demasiados intentos. Solicita un código nuevo.';

  @override
  String get signUpRoleLabel => 'Soy';

  @override
  String get errorRoleRequired => 'Selecciona un rol.';

  @override
  String get commitmentTitle => 'Mi compromiso';

  @override
  String get commitmentEmpty =>
      'Define un compromiso personal que te mantenga en marcha.';

  @override
  String get commitmentAdd => 'Añadir compromiso';

  @override
  String get commitmentAddTitle => 'Añadir compromiso';

  @override
  String get commitmentEditTitle => 'Editar compromiso';

  @override
  String get commitmentSubtitle => '¿Qué hábito sostenible quieres mantener?';

  @override
  String get commitmentLabel => 'Mi compromiso';

  @override
  String get commitmentPlaceholder => 'Escribe tu compromiso';

  @override
  String get commitmentSave => 'Guardar compromiso';

  @override
  String get commitmentRetry => 'Reintentar';

  @override
  String get commitmentCancel => 'Cancelar';

  @override
  String get commitmentRequired => 'Escribe un compromiso antes de guardar.';

  @override
  String commitmentLength(int max) {
    return 'Tu compromiso puede tener hasta $max caracteres.';
  }

  @override
  String commitmentCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String commitmentCounterDescription(int count, int max) {
    return '$count de $max caracteres';
  }

  @override
  String get commitmentSaveFailed => 'No se pudo guardar tu compromiso.';

  @override
  String get commitmentSaveFailedHint =>
      'Tu texto sigue aquí. Inténtalo de nuevo.';

  @override
  String get medalsTitle => 'Medallas y logros';

  @override
  String get medalsEmpty => 'Aún no tienes medallas.';

  @override
  String get achievementViewAll => 'Ver todo';

  @override
  String get achievementViewAllLabel => 'Ver todas las medallas y logros';

  @override
  String get achievementDetailTitle => 'Detalle del logro';

  @override
  String get achievementEarned => 'Obtenido';

  @override
  String get achievementPending => 'Pendiente';

  @override
  String get achievementArchived => 'Archivado';

  @override
  String achievementEarnedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Obtenidos · $countString';
  }

  @override
  String achievementPendingCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Pendientes · $countString';
  }

  @override
  String get achievementPendingEmpty => 'No tienes logros pendientes.';

  @override
  String get achievementLoadFailed =>
      'No se pudieron cargar los logros. Reintenta.';

  @override
  String get achievementNotFound => 'Este logro ya no está disponible.';

  @override
  String get achievementSessionExpired =>
      'Tu sesión venció. Vuelve a iniciar sesión.';

  @override
  String get achievementUntitled => 'Logro';

  @override
  String get achievementRequirement => 'Requisito';

  @override
  String get achievementAwardDate => 'Fecha de obtención';

  @override
  String achievementQuestTarget(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Completa $countString retos',
      one: 'Completa 1 reto',
    );
    return '$_temp0';
  }

  @override
  String achievementStreakTarget(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alcanza una racha de $countString días',
      one: 'Alcanza una racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String achievementEcoPointsTarget(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gana $countString EcoPoints',
      one: 'Gana 1 EcoPoint',
    );
    return '$_temp0';
  }

  @override
  String achievementMetricTarget(String metric, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$metric · Meta: $countString';
  }

  @override
  String get familyEmptyStudentMessage =>
      'Tu madre o tu padre puede crear una familia y añadirte como miembro.';

  @override
  String get preferencesQuests => 'Misiones nuevas y diarias';

  @override
  String get preferencesQuestsDescription =>
      'Misiones nuevas disponibles y misiones diarias';

  @override
  String get preferencesLearning => 'Recordatorios de aprendizaje';

  @override
  String get preferencesLearningDescription =>
      'Materiales pendientes que aún no revisas';

  @override
  String get errorResetOutcomeUnknown =>
      'No pudimos confirmar el cambio de contraseña. Intenta iniciar sesión con tu nueva contraseña o reintenta sin cambiarla.';

  @override
  String get errorConnection =>
      'No se pudo conectar con el servidor. Inténtalo de nuevo.';

  @override
  String get errorUnknown => 'Ocurrió un problema. Inténtalo de nuevo.';

  @override
  String topBarGems(int count) {
    return '$count gemas';
  }

  @override
  String get profileTitle => 'Tu perfil';

  @override
  String get profileEdit => 'Editar';

  @override
  String get roleParent => 'Madre o padre';

  @override
  String get roleStudent => 'Estudiante';

  @override
  String get profileStatStreak => 'Días de racha';

  @override
  String get profileStatEcopoints => 'EcoPoints';

  @override
  String get profileStatGems => 'Gemas';

  @override
  String profileStatDescription(int value, String label) {
    return '$value, $label';
  }

  @override
  String get profileShare => 'Compartir';

  @override
  String get profileFavorites => 'Favoritos';

  @override
  String get profileTabProfile => 'Perfil';

  @override
  String get profileTabFriends => 'Amigos';

  @override
  String get profileTabFamily => 'Familia';

  @override
  String get profileTryAgain => 'Reintentar';

  @override
  String get profileErrorTitle => 'No pudimos cargar tu perfil';

  @override
  String get profileErrorMessage =>
      'Tu información no está disponible en este momento.\nReintenta para cargarla de nuevo.';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get editProfileNameLabel => 'Nombre';

  @override
  String get editProfileNamePlaceholder => 'Escribe tu nombre';

  @override
  String get editProfileRoleLabel => 'Rol';

  @override
  String get editProfileSave => 'Guardar cambios';

  @override
  String get editProfileCancel => 'Cancelar';

  @override
  String get editProfileNameRequired => 'Ingresa tu nombre.';

  @override
  String get editProfileNameLength =>
      'El nombre debe tener entre 2 y 120 caracteres.';

  @override
  String get editProfileSaveFailed => 'No pudimos guardar tus cambios.';

  @override
  String get editProfileSaveFailedHint =>
      'Tu texto sigue aquí. Inténtalo de nuevo.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get tabError => 'No se pudo cargar esta información.';

  @override
  String get familyEmptyTitle => 'Aún no tienes familia';

  @override
  String get familyEmptyMessage => 'Crea tu familia para reunir a todos.';

  @override
  String get familyCreate => 'Crear familia';

  @override
  String get familyManage => 'Gestionar';

  @override
  String familyMembersCount(int count) {
    return 'Miembros · $count';
  }

  @override
  String get familyManagerRole => 'Madre o padre · gestiona la familia';

  @override
  String get familyRoleParent => 'Madre o padre';

  @override
  String get familyRoleChild => 'Hija o hijo';

  @override
  String get familyYou => 'Tú';

  @override
  String get createFamilyTitle => 'Crear familia';

  @override
  String get familyNameLabel => 'Nombre de la familia';

  @override
  String get familyNamePlaceholder => 'Escribe el nombre de la familia';

  @override
  String get familyCommitmentLabel => 'Compromiso de la familia';

  @override
  String get familyCommitmentPlaceholder =>
      'Escribe el compromiso de la familia';

  @override
  String get familyNameRequired => 'Ingresa un nombre para la familia.';

  @override
  String get familyCommitmentRequired =>
      'Ingresa un compromiso para la familia.';

  @override
  String get familyRequiredInfo => 'Completa la información obligatoria.';

  @override
  String get createFamilySave => 'Guardar cambios';

  @override
  String get errorCreatorNotParent =>
      'Solo una cuenta de madre o padre puede crear una familia.';

  @override
  String get errorAlreadyInFamily => 'Ya perteneces a una familia.';

  @override
  String get errorFamilyFull => 'Una familia puede tener hasta 5 miembros.';

  @override
  String get manageFamilyTitle => 'Gestionar familia';

  @override
  String get manageMembersTitle => 'Miembros';

  @override
  String get manageAddMember => 'Agregar miembro';

  @override
  String get manageEditMember => 'Editar';

  @override
  String manageEditMemberDescription(String name) {
    return 'Abrir a $name';
  }

  @override
  String get manageNoMembers => 'Aún no hay otros miembros.';

  @override
  String get inviteTitle => 'Invitar a un amigo';

  @override
  String get inviteChooseFriend => 'Elige a un amigo';

  @override
  String get inviteSearchHint => 'Busca entre tus amigos';

  @override
  String get inviteFriendSubtitle => 'Amigo';

  @override
  String get inviteButton => 'Invitar';

  @override
  String inviteButtonDescription(String name) {
    return 'Agregar a $name a la familia';
  }

  @override
  String get inviteEmpty =>
      'Ninguno de tus amigos puede unirse ahora. No se muestran los amigos que ya pertenecen a una familia.';

  @override
  String inviteAdded(String name) {
    return '$name se agregó a la familia.';
  }

  @override
  String get memberTitle => 'Miembro de la familia';

  @override
  String get memberRoleLabel => 'Rol en la familia';

  @override
  String get memberRoleHelp =>
      'Describe su lugar en la familia.\nNo cambia el rol de su cuenta.';

  @override
  String get removeMemberAction => 'Quitar miembro';

  @override
  String get removeMemberTitle => 'Quitar miembro';

  @override
  String removeMemberMessage(String name, String family) {
    return '¿Quitar a $name de $family?\nYa no pertenecerá a esta familia.';
  }

  @override
  String get conflictTitle => 'Agregar miembro';

  @override
  String get conflictHeading => 'Ya pertenece a una familia';

  @override
  String get conflictMessage =>
      'Un usuario solo puede pertenecer a una familia activa a la vez.';

  @override
  String get conflictBack => 'Volver a los miembros';

  @override
  String get weeklyReportTitle => 'Reporte semanal familiar';

  @override
  String get weeklyReportView => 'Ver reporte';

  @override
  String get weeklyReportLink => 'Reporte semanal';

  @override
  String get weeklyReportThisWeek => 'Esta semana';

  @override
  String get weeklyReportProgress => 'Progreso semanal';

  @override
  String weeklyReportQuests(int completed, int total) {
    return '$completed de $total retos completados';
  }

  @override
  String weeklyReportAchievements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logros obtenidos esta semana',
      one: '1 logro obtenido esta semana',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportNoData =>
      'No hay datos suficientes para generar un reporte esta semana.';

  @override
  String get weeklyReportNoFamily =>
      'Crea tu familia para ver su reporte semanal.';

  @override
  String topBarNotificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notificaciones, $count sin leer',
      one: 'Notificaciones, 1 sin leer',
    );
    return '$_temp0';
  }

  @override
  String get topBarNotificationsCurrent =>
      'Notificaciones. Ya estás en Notificaciones.';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin leer',
      one: '1 sin leer',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAllRead => 'Estás al día';

  @override
  String get notificationsMarkAll => 'Marcar todo como leído';

  @override
  String get notificationsEmptyTitle => 'Aún no tienes notificaciones';

  @override
  String get notificationsEmptyMessage =>
      'Te avisaremos sobre los logros de tu familia, los reportes semanales y los eventos de la comunidad.';

  @override
  String get notificationsErrorTitle =>
      'No se pudieron cargar tus notificaciones';

  @override
  String get notificationsErrorMessage =>
      'Tus notificaciones no están disponibles en este momento. Inténtalo de nuevo para volver a cargarlas.';

  @override
  String get notificationsActionFailed =>
      'No se pudieron actualizar tus notificaciones. Inténtalo de nuevo.';

  @override
  String get notificationsLabelAchievements => 'LOGROS';

  @override
  String get notificationsLabelProgress => 'PROGRESO';

  @override
  String get notificationsLabelEvents => 'EVENTOS';

  @override
  String get notificationsLabelCommunity => 'COMUNIDAD';

  @override
  String get notificationsLabelQuests => 'MISIONES';

  @override
  String get notificationsLabelLearning => 'APRENDIZAJE';

  @override
  String notificationsTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String notificationsTimeHours(int hours) {
    return '$hours h';
  }

  @override
  String get notificationsTimeYesterday => 'Ayer';

  @override
  String notificationsTimeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String notificationsRowUnread(
    String category,
    String title,
    String message,
    String time,
  ) {
    return 'Sin leer. $category. $title. $message. $time';
  }

  @override
  String notificationsRowRead(
    String category,
    String title,
    String message,
    String time,
  ) {
    return '$category. $title. $message. $time';
  }

  @override
  String get preferencesTitle => 'Preferencias de notificaciones';

  @override
  String get preferencesDescription =>
      'Elige qué notificaciones quieres recibir.';

  @override
  String get preferencesAchievements => 'Logros e insignias';

  @override
  String get preferencesAchievementsDescription =>
      'Insignias y logros de la familia';

  @override
  String get preferencesWeekly => 'Resumen semanal de progreso';

  @override
  String get preferencesWeeklyDescription => 'El reporte semanal de tu familia';

  @override
  String get preferencesEvents => 'Eventos comunitarios para familias';

  @override
  String get preferencesEventsDescription =>
      'Eventos para familias publicados en tu comunidad';

  @override
  String get preferencesActivity => 'Actividad de la comunidad';

  @override
  String get preferencesActivityDescription =>
      'Reacciones, logros compartidos y metas de la comunidad';

  @override
  String get preferencesSaveFailed =>
      'No se pudo guardar tu preferencia. Inténtalo de nuevo.';

  @override
  String get errorResetTokenInvalid =>
      'Este enlace para restablecer la contraseña venció o ya se usó. Solicita un enlace nuevo.';

  @override
  String get errorEmailDelivery =>
      'No pudimos enviar el correo en este momento. Inténtalo de nuevo en unos minutos.';

  @override
  String get signInForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get recoveryTitle => 'Restablece tu contraseña';

  @override
  String get recoveryMessage =>
      'Ingresa el correo de tu cuenta de padre o madre y te enviaremos un enlace para crear una contraseña nueva.';

  @override
  String get recoveryButton => 'Enviar enlace';

  @override
  String get recoveryBackToSignIn => 'Volver a iniciar sesión';

  @override
  String get recoverySentTitle => 'Revisa tu correo';

  @override
  String recoverySentMessage(String email) {
    return 'Si $email pertenece a una cuenta de padre o madre de EcoMind, recibirás un enlace para restablecer tu contraseña. Ábrelo en este dispositivo. Si no lo ves, revisa tu carpeta de spam.';
  }

  @override
  String get recoveryResend => 'Enviar el enlace de nuevo';

  @override
  String get recoveryLinkResent =>
      'Si la cuenta existe, te enviamos un enlace nuevo.';

  @override
  String get recoveryChangeEmail => 'Usar otro correo';

  @override
  String get resetTitle => 'Crea una contraseña nueva';

  @override
  String get resetMessage =>
      'Elige una contraseña nueva para tu cuenta de EcoMind.';

  @override
  String get resetPasswordLabel => 'Contraseña nueva';

  @override
  String get resetConfirmPasswordLabel => 'Confirmar contraseña nueva';

  @override
  String get resetButton => 'Guardar contraseña nueva';

  @override
  String get resetInvalidTitle => 'Este enlace no es válido';

  @override
  String get resetInvalidMessage =>
      'El enlace está incompleto o dañado. Solicita un enlace nuevo para restablecer tu contraseña.';

  @override
  String get resetRequestNewLink => 'Solicitar un enlace nuevo';

  @override
  String get resetSuccessTitle => 'Contraseña actualizada';

  @override
  String get resetSuccessMessage =>
      'Tu contraseña se cambió. Inicia sesión con tu contraseña nueva.';

  @override
  String get questsWelcome => 'Bienvenido de vuelta';

  @override
  String questsWelcomeName(String name) {
    return 'Bienvenido de vuelta, $name';
  }

  @override
  String get questsPickUp => 'Continúa donde te quedaste';

  @override
  String get questsContinue => 'Continuar reto';

  @override
  String get questsRecommended => 'Retos recomendados';

  @override
  String get questsSearch => 'Buscar';

  @override
  String get questsSearchHint => 'Buscar por título';

  @override
  String questsMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String questsAge(int age) {
    return 'Desde $age años';
  }

  @override
  String get questsRetry => 'Reintentar';

  @override
  String get questsEmpty => 'Por ahora no hay retos recomendados.';

  @override
  String get questsNoResults => 'No encontramos retos.';

  @override
  String get questsPendingError => 'No pudimos cargar tu reto pendiente.';

  @override
  String get questsCatalogError => 'No pudimos cargar los retos recomendados.';

  @override
  String get questsResponse => 'Tu respuesta';

  @override
  String questsMinCharacters(int count) {
    return 'Mínimo $count caracteres';
  }

  @override
  String get questsStart => 'Empezar reto';

  @override
  String get questsFinish => 'Finalizar reto';

  @override
  String get questsCompleted => 'Reto completado';

  @override
  String get questsDetailLabel => 'RETO';

  @override
  String get questsEnergy => 'energía';

  @override
  String get questsWater => 'agua';

  @override
  String get questsRecycle => 'reciclaje';

  @override
  String get questsCollaborative => 'colaborativo';

  @override
  String questsRewardPoints(int count) {
    return '$count EcoPoints';
  }

  @override
  String questsRewardGems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemas',
      one: '1 gema',
    );
    return '$_temp0';
  }

  @override
  String questsPercentCompleted(int percent) {
    return '$percent % completado';
  }

  @override
  String questsAnswerCount(int count, int minimum) {
    return '$count / $minimum caracteres como mínimo';
  }

  @override
  String get questsAnswerSaved => 'Guardado';

  @override
  String get questsViewSaved => 'Ver respuestas guardadas';

  @override
  String get questsRestart => 'Reiniciar reto';

  @override
  String get questsActivitiesUnavailable =>
      'Estas actividades no están disponibles aquí.';

  @override
  String get questsStarting => '¡Preparados, listos…\ncomenzó el reto!';

  @override
  String get questsCelebration => '¡Reto completado!\n¡Buen trabajo!';

  @override
  String get questsNice => '¡Genial!';

  @override
  String get questsDaily => 'Reto diario';

  @override
  String get questsPending => 'Reto en curso';

  @override
  String get questsFilters => 'Filtros';

  @override
  String get questsFilterCategory => 'Categoría';

  @override
  String get questsFilterType => 'Tipo de reto';

  @override
  String get questsFilterAge => 'Edad recomendada';

  @override
  String get questsFilterTime => 'Tiempo estimado';

  @override
  String get questsFilterApply => 'Aplicar';

  @override
  String get questsFilterMinigame => 'Minijuego';

  @override
  String get questsFilterActivities => 'Actividades';

  @override
  String questsFilterAgeRange(String range) {
    return '$range años';
  }

  @override
  String get questsFilterUpTo15 => 'Hasta 15 min';

  @override
  String get questsFilterOver60 => 'Más de 60 min';

  @override
  String get communityFormTitle => 'Nueva comunidad';

  @override
  String get communityFormName => 'Nombre de la comunidad';

  @override
  String get communityFormDescription => 'Descripción';

  @override
  String get communityFormTopic => 'Tópico';

  @override
  String get communityFormLimit => 'Límite';

  @override
  String get communityFormIcon => 'Ícono';

  @override
  String get communityFormIconHint => 'Opcional. JPG o PNG, hasta 5 MiB.';

  @override
  String get communityFormChooseIcon => 'Seleccionar ícono';

  @override
  String get communityFormRemoveIcon => 'Quitar ícono';

  @override
  String get communityFormImageError => 'No se pudo mostrar la imagen.';

  @override
  String get communityFormParentOnly =>
      'Solo los usuarios con rol padre pueden crear comunidades.';

  @override
  String get communityFormSaving => 'Creando…';

  @override
  String get communityFormCancel => 'Cancelar';

  @override
  String communityDirectoryLocality(String locality) {
    return 'Localidad: $locality';
  }

  @override
  String get communityChangeLocality => 'Cambiar';

  @override
  String get communityDetectLocation => 'Detectar ubicación';

  @override
  String get communityLocationPrecisionRequired =>
      'No se recibió una ubicación con el acceso aproximado. Activa la ubicación precisa en los ajustes de la app y reintenta, o ingresa tu localidad manualmente.';

  @override
  String get communityDetectingLocation => 'Detectando localidad...';

  @override
  String get communityLocationPermissionDenied =>
      'No se concedió el permiso de ubicación. Reintenta o ingresa tu localidad manualmente.';

  @override
  String get communityLocationPermissionPermanent =>
      'Activa el permiso de ubicación en los ajustes de la app y reintenta. También puedes ingresar tu localidad manualmente.';

  @override
  String get communityLocationDisabled =>
      'Activa la ubicación del dispositivo y reintenta, o ingresa tu localidad manualmente.';

  @override
  String get communityLocationUnavailable =>
      'No se pudo obtener tu ubicación. Reintenta o ingresa tu localidad manualmente.';

  @override
  String get communityGeocodingUnavailable =>
      'No se pudo identificar tu localidad. Reintenta o ingrésala manualmente.';

  @override
  String get communityLocationSettings => 'Abrir ajustes';

  @override
  String get communityLocationSettingsError =>
      'No se pudieron abrir los ajustes. Ábrelos manualmente desde tu dispositivo.';

  @override
  String get communityJoin => 'Unirme';

  @override
  String get communityNoDescription => 'No hay una descripción disponible.';

  @override
  String get communityJoinLocality => 'Localidad';

  @override
  String get communityJoinCreator => 'Creado por';

  @override
  String get communityCreatorUnavailable => 'No disponible';

  @override
  String get communityCreatorRetry => 'Reintentar consulta del creador';

  @override
  String get communityEnter => 'Entrar';

  @override
  String get communityDirectoryCommunities => 'Comunidades';

  @override
  String get communityDirectoryDiscover => 'Descubrir';

  @override
  String get communityDirectoryLocalEmpty =>
      'No se encontraron comunidades. Prueba otra búsqueda o cambia la localidad.';

  @override
  String get communityDirectoryTopicEmpty =>
      'No se encontraron comunidades para esta vista.';

  @override
  String get communityLocal => 'Comunidad local';

  @override
  String get communityMore => 'Más comunidades';

  @override
  String get communityAwards => 'Premios';

  @override
  String get communityEvents => 'Eventos';

  @override
  String get communityNews => 'Noticias';

  @override
  String get communitySearch => 'Buscar';

  @override
  String get communityCreate => '+ Crear';

  @override
  String get communityMyEvents => 'Mis eventos';

  @override
  String get communityNoEvents => 'No hay eventos para mostrar.';

  @override
  String goalFlowTitle(int target, String topic) {
    return 'Meta comunitaria: completa $target retos de $topic';
  }

  @override
  String get goalFlowLoading => 'Cargando meta comunitaria...';

  @override
  String get goalFlowProgress => 'Progreso';

  @override
  String goalFlowCount(int progress, int target) {
    return '$progress de $target';
  }

  @override
  String goalFlowParticipants(int count) {
    return '$count participantes';
  }

  @override
  String get goalFlowExpand => 'Mostrar detalles de la meta';

  @override
  String get goalFlowCollapse => 'Ocultar detalles de la meta';

  @override
  String get goalFlowCreate => 'Crear';

  @override
  String get goalFlowJoin => 'Inscribirme';

  @override
  String get goalFlowJoined => 'Ya estás inscrito en esta meta';

  @override
  String get goalFlowOtherActive => 'Ya participas en otra meta activa.';

  @override
  String get goalFlowRefresh => 'Actualizar';

  @override
  String get goalFlowCreateTitle => 'Crear meta comunitaria';

  @override
  String get goalFlowChooseTopic => 'Elige un tópico';

  @override
  String goalFlowTargetPreview(int members, int target) {
    return '$members miembros × 10 = $target retos. El objetivo final se calcula al crear la meta.';
  }

  @override
  String get goalFlowAutoJoin =>
      'Te inscribirás automáticamente. El objetivo permanece fijo después de crear la meta.';

  @override
  String get goalFlowError =>
      'No se pudo actualizar la meta. Recarga para comprobar su estado actual.';

  @override
  String get goalFlowWater => 'Agua';

  @override
  String get goalFlowEnergy => 'Energía';

  @override
  String get goalFlowRecycle => 'Reciclaje';

  @override
  String get goalFlowCancel => 'Cancelar';

  @override
  String get communityNoGoal => 'No hay una meta comunitaria activa.';

  @override
  String get communityNoAwards => 'No hay logros comunitarios para mostrar.';

  @override
  String get communityNoNews => 'No hay noticias para mostrar.';

  @override
  String get communityGoalHint =>
      'Cuando exista una meta comunitaria, aparecerá aquí.';

  @override
  String communityGoalProgress(int progress, int target) {
    return 'Progreso: $progress / $target';
  }

  @override
  String get communityOptions => 'Opciones de comunidad';

  @override
  String get communityViewLocal => 'Ver comunidades locales';

  @override
  String get communityLeaveTitle => 'Abandonar comunidad';

  @override
  String get communityLeaveConfirm => 'Abandonar';

  @override
  String communityLeaveConfirmation(String name) {
    return '¿Abandonar $name? Se cancelarán tu participación en metas comunitarias y tus inscripciones a eventos, incluidas las familiares que hayas realizado. Los eventos que hayas creado y sus chats se eliminarán.';
  }

  @override
  String get communityBackToList => 'Volver a comunidades';

  @override
  String get communityViewTopics => 'Ver comunidades temáticas';

  @override
  String get communityFiltersPending =>
      'Los filtros de eventos aún no están disponibles.';

  @override
  String get communitySystemAuthor => 'EcoMind';

  @override
  String get communityChooseReaction => 'Elige tu reacción';

  @override
  String get communityReactionsTitle => 'Reacciones';

  @override
  String get communityYourReaction => 'Tu reacción';

  @override
  String get communityRemoveReaction => 'Quitar mi reacción';

  @override
  String get communityReactionsRetry => 'Reintentar';

  @override
  String get communityReactionsClose => 'Cerrar';

  @override
  String get communityReactionsError =>
      'No se pudieron sincronizar las reacciones. Recarga para comprobar su estado actual.';

  @override
  String get communityReactionLike => 'Me gusta';

  @override
  String get communityReactionLove => 'Me encanta';

  @override
  String get communityReactionFunny => 'Me divierte';

  @override
  String get communityReactionSurprise => 'Me sorprende';

  @override
  String get communityReactionSad => 'Me entristece';

  @override
  String get communityReactionAngry => 'Me enoja';

  @override
  String get communityMemberAuthor => 'Miembro de la comunidad';

  @override
  String communityReactions(int count) {
    return '$count reacciones';
  }

  @override
  String topBarStreak(int count) {
    return 'Racha: $count días';
  }

  @override
  String get partyInvitations => 'Invitaciones a misiones';

  @override
  String get partyEmptyInvitations => 'No tienes invitaciones pendientes.';

  @override
  String get partyParticipants => 'Participantes';

  @override
  String get partyInviteFriends => 'Invitar amigos';

  @override
  String get partyAccept => 'Aceptar';

  @override
  String get partyDecline => 'Rechazar';

  @override
  String get partyInvite => 'Invitar';

  @override
  String get partyInvited => 'Invitado';

  @override
  String get partyJoined => 'Participando';

  @override
  String get partyUnavailable => 'No disponible';

  @override
  String get partyNoFriends => 'No tienes amigos disponibles para invitar.';

  @override
  String get partySearch => 'Buscar amigos';

  @override
  String get partyNoMatches => 'No se encontraron amigos.';

  @override
  String get partyStart => 'Iniciar misión';

  @override
  String get partyLeave => 'Abandonar sesión';

  @override
  String get partyRemove => 'Retirar';

  @override
  String get partyCancelSession => 'Cancelar sesión';

  @override
  String get partyOwner => 'Organizador';

  @override
  String get partyPending => 'Pendiente';

  @override
  String get partyAccepted => 'Aceptado';

  @override
  String partyUser(int id) {
    return 'Usuario $id';
  }

  @override
  String get partyError =>
      'No se pudo actualizar la sesión. Vuelve a intentarlo.';

  @override
  String get partyWaiting => 'El organizador debe iniciar la sesión.';

  @override
  String get partyAcceptBlocked =>
      'Ya tienes una sesión o misión activa. No puedes aceptar otra invitación para esta misión.';

  @override
  String get partyConfirmTitle => '¿Deseas continuar?';

  @override
  String get partyConfirm => 'Continuar';

  @override
  String get partyDismiss => 'Volver';

  @override
  String get partyLeaveWarning => 'Abandonarás la sesión colaborativa.';

  @override
  String get partyRemoveWarning =>
      'Se retirará a este participante de la sesión.';

  @override
  String get partyCancelWarning =>
      'Se cancelará la sesión para todos los participantes.';

  @override
  String get partyStartWarning =>
      'Al iniciar, las invitaciones pendientes dejarán de estar disponibles.';

  @override
  String get partyReceivedWarning =>
      'Tus invitaciones pendientes para esta misión dejarán de estar disponibles.';

  @override
  String get questsSessionExpired =>
      'Tu sesión venció. Vuelve a iniciar sesión.';

  @override
  String get familyPlansTitle => 'Planes familiares';

  @override
  String familyPlanTitle(int id) {
    return 'Plan familiar #$id';
  }

  @override
  String get familyPlanCreate => 'Crear plan';

  @override
  String get familyPlanLoad => 'Cargar';

  @override
  String get familyPlanSave => 'Guardar';

  @override
  String get familyPlanActivate => 'Activar plan';

  @override
  String get familyPlanComplete => 'Completar plan';

  @override
  String get familyPlanEdit => 'Editar plan';

  @override
  String get familyPlanDelete => 'Eliminar plan';

  @override
  String get familyPlanCancel => 'Cancelar plan';

  @override
  String get familyPlanAddTab => 'Agregar retos';

  @override
  String get familyPlanManageTab => 'Gestionar plan';

  @override
  String get familyPlanAdd => 'Agregar';

  @override
  String get familyPlanAdded => 'Agregada';

  @override
  String get familyPlanRemove => 'Quitar';

  @override
  String get familyPlanMoveUp => 'Subir misión';

  @override
  String get familyPlanMoveDown => 'Bajar misión';

  @override
  String familyPlanSelection(int count) {
    return 'Misiones seleccionadas: $count';
  }

  @override
  String get familyPlanEmptySelection =>
      'Agrega al menos una misión para activar el plan.';

  @override
  String get familyPlanEmpty => 'Todavía no hay planes familiares.';

  @override
  String get familyPlanNoFamily =>
      'Únete a una familia o crea una desde la pestaña Familia para acceder a sus planes.';

  @override
  String get familyPlanParentOnly =>
      'Solo un padre o madre de la familia puede crear planes.';

  @override
  String get familyPlanOwnerOnly =>
      'Solo el responsable puede modificar este plan.';

  @override
  String get familyPlanUnavailable => 'Esta misión ya no está disponible.';

  @override
  String get familyPlanInactive =>
      'Este plan ya no está activo. Puedes consultar su progreso.';

  @override
  String get familyPlanSaved => 'Plan guardado.';

  @override
  String get familyPlanDraft => 'Borrador';

  @override
  String get familyPlanActive => 'Activo';

  @override
  String get familyPlanCompleted => 'Completado';

  @override
  String get familyPlanCancelled => 'Cancelado';

  @override
  String get familyPlanDeleteWarning =>
      'Se eliminará este borrador y su selección de misiones.';

  @override
  String get familyPlanCancelWarning =>
      'Se cancelará el plan activo para toda la familia. Se conservará el progreso registrado.';

  @override
  String get familyPlanCompletedTitle => '¡Plan completado!';

  @override
  String get familyPlanCompletedMessage =>
      'La familia ha completado todas las misiones de este plan.';

  @override
  String get familyPlanReturn => 'Volver al plan';

  @override
  String get familyPlanViewActivities => 'Ver actividades';

  @override
  String familyPlanProgress(int completed, int total) {
    return '$completed de $total misiones completadas';
  }

  @override
  String get familyPlanSearch => 'Buscar misiones familiares';

  @override
  String get familyPlanNoResults => 'No se encontraron misiones familiares.';

  @override
  String get familyPlanError =>
      'No se pudo cargar o actualizar el plan. Desliza para volver a intentarlo.';

  @override
  String get familyPlanList => 'Mis planes familiares';

  @override
  String get familyPlanViewQuest => 'Ver reto';

  @override
  String familyPlanQuestCount(int count) {
    return '$count retos planificados';
  }

  @override
  String get familyPlanStart => 'Iniciar';

  @override
  String get familyPlanLoadTitle => 'Planes familiares guardados';

  @override
  String get familyPlanNo => 'No';

  @override
  String get familyPlanYes => 'Sí';

  @override
  String get familyPlanView => 'Ver plan familiar';

  @override
  String get familyPlanContinue => 'Continuar plan';

  @override
  String get familyPlanStarted => '¡Reto familiar iniciado!';

  @override
  String get minigameTitle => 'Recoge residuos';

  @override
  String get minigamePlay => 'Iniciar minijuego';

  @override
  String get minigameReplay => 'Volver a jugar';

  @override
  String minigameInstructions(int minScore) {
    return 'Toca los residuos cuando aparezcan. Puntaje objetivo: $minScore.';
  }

  @override
  String get minigameUnavailable =>
      'Este minijuego no está disponible en este momento.';

  @override
  String minigameTime(int seconds) {
    return 'Quedan $seconds s';
  }

  @override
  String minigameScore(int score) {
    return 'Puntaje de la partida: $score';
  }

  @override
  String get minigameBottle => 'Recoger botella';

  @override
  String get minigameCan => 'Recoger lata';

  @override
  String get minigamePaper => 'Recoger periódico';

  @override
  String get minigameResult => 'Resultado de la partida';

  @override
  String get minigameZeroReward =>
      'Prueba otros minijuegos para seguir sumando ecopuntos.';

  @override
  String get minigameUnsuccessful =>
      'No alcanzaste el puntaje objetivo. Esta partida terminó sin recompensa.';

  @override
  String get minigameRewardPending =>
      'Tu puntaje quedó registrado. Los ecopuntos están pendientes de confirmación.';

  @override
  String get minigameCheckReward => 'Consultar recompensa de nuevo';

  @override
  String get minigameStartError => 'No se pudo iniciar la partida.';

  @override
  String get minigameActiveAttempt =>
      'Ya tienes una partida activa. Abre ese reto para jugarla o cancelarla.';

  @override
  String get minigameFinishError =>
      'No se pudo confirmar el resultado de la partida.';

  @override
  String get minigameCancelError => 'No se pudo cancelar la partida.';

  @override
  String get minigameSessionExpired =>
      'Tu sesión venció. Vuelve a iniciar sesión.';

  @override
  String minigameConfirmedReward(int count) {
    return '+$count ecopuntos';
  }

  @override
  String get questsOfflineRejected =>
      'El servidor no pudo aceptar estos cambios. Tus respuestas guardadas se conservan en este dispositivo.';

  @override
  String get questsOfflinePending =>
      'Finalización pendiente de sincronización. Las recompensas estarán disponibles tras la confirmación del servidor.';

  @override
  String get questsOfflineEdited =>
      'Cambios guardados en este dispositivo. Se sincronizarán cuando haya conexión.';

  @override
  String get gamificationProgressLink => 'Progreso de gamificación';

  @override
  String get gamificationRewardLink => 'Historial de recompensas';

  @override
  String get gamificationGroupsLink => 'Logros grupales';

  @override
  String get shareAchievement => 'Compartir logro';

  @override
  String get confirmAchievementShare => '¿Compartir este logro?';

  @override
  String get confirmAchievementShareBody =>
      'Los integrantes de la comunidad elegida podrán verlo.';

  @override
  String get achievementSharePublished => 'Logro publicado';

  @override
  String get achievementSharePending => 'Publicación pendiente';

  @override
  String get achievementSharePendingBody =>
      'Recibimos tu solicitud. Actualiza para consultar el estado.';

  @override
  String get refreshAchievementShare => 'Consultar estado de publicación';

  @override
  String get achievementShareNoCommunities =>
      'Únete a una comunidad para compartir tu logro.';

  @override
  String get achievementShareSelectCommunity => 'Elige una comunidad';

  @override
  String get previousAchievementDestination =>
      'Al reintentar se usará la comunidad elegida para la solicitud original.';

  @override
  String get gamificationNextWeeklyBonus => 'Próxima bonificación por racha';

  @override
  String gamificationWeeklyBonusProgress(int goal, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Faltan $remaining días activos',
      one: 'Falta 1 día activo',
    );
    return 'Alcanza una racha de $goal días. $_temp0.';
  }

  @override
  String gamificationWeeklyBonusAmount(int points) {
    return '+$points EcoPoints';
  }

  @override
  String get gamificationWeeklyBonusPending => 'Racha pendiente de actualizar';

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos',
      one: '1 amigo',
    );
    return '$_temp0';
  }

  @override
  String get friendsEmptyTitle => 'Aún no tienes amigos';

  @override
  String get friendsEmptyMessage => 'Busca a un amigo o envía una invitación.';

  @override
  String get findFriendsTitle => 'Buscar amigos';

  @override
  String get findFriendsSearchLabel => 'Buscar por nombre';

  @override
  String get findFriendsSearchHint => 'Escribe un nombre';

  @override
  String get findFriendsFriends => 'Amigos';

  @override
  String get findFriendsSent => 'Enviada';

  @override
  String get findFriendsReply => 'Responder';

  @override
  String get findFriendsAdd => 'Agregar';

  @override
  String findFriendsReplyDescription(String name) {
    return 'Responder la solicitud de $name';
  }

  @override
  String findFriendsAddDescription(String name) {
    return 'Enviar una solicitud de amistad a $name';
  }

  @override
  String get findFriendsEmptyTitle => 'No se encontraron usuarios';

  @override
  String get findFriendsEmptyMessage => 'Prueba con otro nombre.';

  @override
  String get friendRequestsTitle => 'Solicitudes de amistad';

  @override
  String friendRequestsRowDescription(int count) {
    return 'Solicitudes de amistad, $count pendientes';
  }

  @override
  String friendRequestsReceived(int count) {
    return 'Recibidas · $count';
  }

  @override
  String friendRequestsSent(int count) {
    return 'Enviadas · $count';
  }

  @override
  String get friendRequestsReceivedEmpty => 'No hay solicitudes nuevas.';

  @override
  String get friendRequestsSentEmpty => 'No hay invitaciones pendientes.';

  @override
  String get friendRequestsAccept => 'Aceptar';

  @override
  String get friendRequestsDecline => 'Rechazar';

  @override
  String friendRequestsAcceptDescription(String name) {
    return 'Aceptar la solicitud de $name';
  }

  @override
  String friendRequestsDeclineDescription(String name) {
    return 'Rechazar la solicitud de $name';
  }

  @override
  String get friendRequestsStatusPending => 'Pendiente';

  @override
  String get friendRequestsStatusDeclined => 'Rechazada';

  @override
  String get friendRequestsDeclinedNotice => 'Esta solicitud fue rechazada.';

  @override
  String get friendRequestsRetryNotice =>
      'Podrás enviar una nueva invitación después de 7 días.';

  @override
  String get friendErrorAlreadyExists =>
      'Ya existe una solicitud de amistad entre tú y este usuario.';

  @override
  String get friendErrorAlreadyAnswered => 'Esta solicitud ya fue respondida.';

  @override
  String get friendErrorFailed =>
      'No se pudo completar la solicitud. Inténtalo de nuevo.';

  @override
  String get friendErrorUnansweredRecently =>
      'Tu última solicitud no fue respondida. Podrás enviar otra 7 días después de que venció.';

  @override
  String get friendErrorExpired =>
      'Esta solicitud venció porque no se respondió en 48 horas.';

  @override
  String get friendErrorCodeInvalid =>
      'El código tiene 8 letras o números, sin 0, O, 1 ni I.';

  @override
  String get friendErrorCodeNotFound =>
      'Nadie tiene este código de invitación.';

  @override
  String get friendErrorOwnCode => 'Este es tu propio código de invitación.';

  @override
  String get friendErrorForbidden =>
      'Solo los dos amigos pueden eliminar esta amistad.';

  @override
  String get friendErrorWaitingPeriod =>
      'No puedes eliminar esta solicitud hasta que terminen sus 7 días de espera.';

  @override
  String get friendProfileTitle => 'Perfil';

  @override
  String get friendProfileYouAreFriends => 'Son amigos';

  @override
  String get friendProfileRemove => 'Eliminar amigo';

  @override
  String friendProfileRemoveTitle(String name) {
    return '¿Eliminar a $name?';
  }

  @override
  String friendProfileRemoveDescription(String name) {
    return 'Eliminar a $name de tus amigos';
  }

  @override
  String get friendProfileRemoveMessage =>
      'Ya no aparecerán en la lista de amigos del otro.';

  @override
  String get friendProfileRemoveFailed =>
      'No se pudo eliminar a tu amigo. Inténtalo de nuevo.';

  @override
  String friendProfileRemoved(String name) {
    return '$name ya no es tu amigo.';
  }

  @override
  String get inviteFriendsTitle => 'Invitar amigos';

  @override
  String get inviteFriendsSubtitle => 'Elige cómo invitar a un amigo.';

  @override
  String get inviteFriendsContacts => 'Elegir contactos';

  @override
  String get inviteFriendsContactsHint =>
      'Selecciona a un amigo para invitarlo';

  @override
  String get inviteFriendsCode => 'Generar código de invitación';

  @override
  String get inviteFriendsCodeHint => 'Comparte un código con tu amigo';

  @override
  String get inviteCodeRedeemTitle => '¿Tienes un código? Escríbelo aquí';

  @override
  String get inviteCodeRedeemLabel => 'Código de invitación';

  @override
  String get inviteCodeRedeemHint => 'Escribe el código de tu amigo';

  @override
  String get inviteCodeRedeemSend => 'Enviar solicitud de amistad';

  @override
  String get chooseContactsTitle => 'Elegir contactos';

  @override
  String get chooseContactsSearchLabel => 'Buscar';

  @override
  String get chooseContactsSearchHint => 'Escribe para buscar';

  @override
  String chooseContactsSelected(int count) {
    return 'Seleccionados · $count';
  }

  @override
  String get chooseContactsSelectedContact => 'Contacto seleccionado';

  @override
  String get chooseContactsContact => 'Contacto';

  @override
  String get chooseContactsSelect => 'Seleccionar';

  @override
  String get chooseContactsSelectedAction => 'Seleccionado';

  @override
  String chooseContactsSelectDescription(String name) {
    return 'Seleccionar a $name';
  }

  @override
  String chooseContactsUnselectDescription(String name) {
    return 'Quitar a $name de la selección';
  }

  @override
  String get chooseContactsSend => 'Enviar invitación';

  @override
  String get invitationCodeTitle => 'Código de invitación';

  @override
  String get invitationCodeSubtitle => 'Comparte esta invitación con tu amigo.';

  @override
  String get invitationCodeLabel => 'Código de invitación';

  @override
  String get invitationCodeCopy => 'Copiar invitación';

  @override
  String get invitationCodeCopied => 'Invitación copiada';

  @override
  String get invitationCodeShare => 'Enviar a…';

  @override
  String invitationCodeShareText(String code) {
    return '¡Únete a EcoMind conmigo! Mi código de invitación es $code.';
  }

  @override
  String invitationCodeDescription(String code) {
    return 'Tu código de invitación es $code';
  }

  @override
  String get invitationStatusSentTitle => 'Invitación enviada';

  @override
  String get invitationStatusTitle => 'Estado de la invitación';

  @override
  String get invitationStatusAwaiting => 'Esperando respuesta';

  @override
  String get invitationStatusSentBox => 'Invitación enviada';

  @override
  String get invitationStatusWaiting => 'Esperando a que tu amigo responda.';

  @override
  String get invitationStatusExpires =>
      'Una invitación sin respuesta vence en 48 horas.';

  @override
  String get invitationStatusNoResponseSubtitle =>
      'Sin respuesta después de 48 horas';

  @override
  String get invitationStatusNoResponseTitle => 'Sin respuesta';

  @override
  String get invitationStatusNoResponseMessage =>
      'Podrás enviar una nueva invitación\ndespués del periodo de espera de 7 días.';

  @override
  String get invitationStatusJoinedSubtitle => 'Se unió a EcoMind';

  @override
  String get invitationStatusFriend => 'Amigo';

  @override
  String get invitationStatusJoined => '¡Tu amigo se unió!';

  @override
  String get profileShareSubject => 'Mi perfil de EcoMind';

  @override
  String profileShareText(String name, String role, int streak, int ecopoints) {
    return '$name · $role en EcoMind\nDías de racha: $streak · EcoPoints: $ecopoints';
  }

  @override
  String profileShareCode(String code) {
    return 'Agrégame como amigo con mi código de invitación $code.';
  }

  @override
  String get eventName => 'Nombre del evento';

  @override
  String get eventLimit => 'Límite';

  @override
  String get eventDescription => 'Descripción';

  @override
  String get eventDate => 'Fecha';

  @override
  String get eventTime => 'Hora';

  @override
  String get eventAddress => 'Dirección';

  @override
  String get eventIcon => 'Imagen';

  @override
  String get eventLatitude => 'Latitud';

  @override
  String get eventLongitude => 'Longitud';

  @override
  String get eventCreate => 'Crear evento';

  @override
  String get eventCancel => 'Cancelar';

  @override
  String get eventSaving => 'Creando…';

  @override
  String get eventParentRequired => 'Solo los padres pueden crear eventos.';

  @override
  String get eventInvalidName => 'Escribe un nombre de 1 a 255 caracteres.';

  @override
  String get eventInvalidCapacity =>
      'Ingresa un límite válido de al menos 1, incluyéndote.';

  @override
  String get eventInvalidSchedule => 'Selecciona una fecha y hora válidas.';

  @override
  String get eventInvalidCoordinates =>
      'Selecciona un punto en el mapa o ingresa coordenadas válidas.';

  @override
  String get eventMapError =>
      'No se pudo cargar el mapa. Revisa tu conexión. Puedes ingresar las coordenadas manualmente.';

  @override
  String get eventImageSelected => 'Seleccionada';

  @override
  String get eventRemoveImage => 'Quitar imagen';

  @override
  String get eventCreated => 'Evento creado. Ya estás inscrito.';

  @override
  String get eventActive => 'Activo';

  @override
  String get eventEnded => 'Finalizado';

  @override
  String get eventChat => 'Chat';

  @override
  String get eventLeave => 'Salir';

  @override
  String get eventDelete => 'Eliminar';

  @override
  String get eventJoin => 'Unirme';

  @override
  String get eventFull => 'Lleno';

  @override
  String get eventJoinIndividual => 'Unirme individualmente';

  @override
  String get eventJoinFamily => 'Unirme con mi familia';

  @override
  String get eventCreator => 'Creador';

  @override
  String get eventJoinedIndividual => 'Te uniste al evento\ncomunitario';

  @override
  String get eventJoinedFamily => 'Tu familia se unió al\nevento comunitario';

  @override
  String get eventContinue => 'Continuar';

  @override
  String get eventCancelGroup => 'Cancelar inscripción familiar';

  @override
  String get eventDeleteConfirm =>
      'Eliminar tu evento borra todas las inscripciones y su chat. ¿Continuar?';

  @override
  String get eventLeaveConfirm =>
      '¿Salir de este evento? Tu cupo quedará disponible.';

  @override
  String get eventCancelGroupConfirm =>
      '¿Cancelar la inscripción de todos los familiares que siguen inscritos?';

  @override
  String get eventNoMine => 'No tienes inscripciones a eventos.';

  @override
  String eventParticipants(int count, int total) {
    return 'Participantes: $count de $total';
  }

  @override
  String get eventChatUnavailable => 'Este chat ya no está disponible.';

  @override
  String get eventMessage => 'Mensaje';

  @override
  String get eventSend => 'Enviar';

  @override
  String get communityLocalityLoadFailed =>
      'No se pudo recuperar tu localidad guardada. Puedes seleccionarla nuevamente.';

  @override
  String get communityLocalitySaveFailed =>
      'No se pudo guardar tu localidad. Inténtalo nuevamente.';

  @override
  String eventParticipantLimit(int count, int total) {
    return 'Límite: $count/$total participantes';
  }

  @override
  String get settingsPreferences => 'Preferencias';

  @override
  String get settingsNotificationPreferences =>
      'Preferencias de notificaciones';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsHelp => 'Ayuda';

  @override
  String get settingsLanguageDescription => 'Elige el idioma de la aplicación.';

  @override
  String get settingsThemeDescription => 'Elige cómo se ve EcoMind.';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSpanish => 'Español (Latinoamérica)';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsThemeSystem => 'Predeterminado del sistema';

  @override
  String get settingsSaveFailed =>
      'No se pudo guardar tu preferencia. Inténtalo de nuevo.';

  @override
  String get settingsSigningOut => 'Cerrando sesión…';

  @override
  String get settingsSignOutFailed =>
      'No se pudo eliminar tu sesión de este dispositivo. Inténtalo de nuevo.';

  @override
  String get settingsHelpSupport => 'Ayuda y soporte';

  @override
  String get helpSupportTitle => 'Ayuda y soporte';

  @override
  String get helpContactTitle => 'Contactar con soporte';

  @override
  String get helpContactDetails =>
      'Si necesitas ayuda con tu cuenta o con EcoMind, elige cómo contactar al equipo.';

  @override
  String get supportEmail => 'Correo';

  @override
  String get supportPhone => 'Teléfono';

  @override
  String get supportCopy => 'Copiar';

  @override
  String get supportAppUnavailable =>
      'No hay una aplicación disponible para abrir este contacto.';

  @override
  String get helpSupportQuestion => '¿Cómo podemos ayudarte?';

  @override
  String get faqTitle => 'Preguntas frecuentes';

  @override
  String get faqSubtitle => 'Respuestas organizadas por categoría';

  @override
  String get faqEmpty => 'No hay preguntas frecuentes disponibles';

  @override
  String get faqBackToQuestions => 'Volver a las preguntas';

  @override
  String get faqCategoryGettingStarted => 'Primeros pasos';

  @override
  String get faqCategoryEcopointsRanking => 'EcoPoints y ranking';

  @override
  String get faqCategoryGemsStore => 'Gemas y tienda';

  @override
  String get faqCategoryFamilyCommunity => 'Familia y comunidad';

  @override
  String get faqWhatIsEcoMindQuestion => '¿Qué es EcoMind?';

  @override
  String get faqWhatIsEcoMindAnswer =>
      'EcoMind convierte hábitos sostenibles en misiones, aprendizaje y recompensas para ayudarte a cuidar el planeta.';

  @override
  String get faqCompleteQuestQuestion => '¿Cómo completo una misión?';

  @override
  String get faqCompleteQuestAnswer =>
      'Entra a Misiones, selecciona una actividad, revisa sus instrucciones y completa cada objetivo. Al finalizar, confirma la misión para recibir tus EcoPoints.';

  @override
  String get faqEarnEcopointsQuestion => '¿Cómo gano EcoPoints?';

  @override
  String get faqEarnEcopointsAnswer =>
      'Ganas EcoPoints completando misiones, actividades educativas y minijuegos. Prueba actividades diferentes para seguir aumentando tu puntuación.';

  @override
  String get faqRankingQuestion => '¿Quién aparece en el ranking?';

  @override
  String get faqRankingAnswer =>
      'El ranking muestra participantes según el alcance y periodo elegidos: local, global, amistades o familias; diario, semanal, mensual o histórico.';

  @override
  String get faqGetGemsQuestion => '¿Cómo consigo gemas?';

  @override
  String get faqGetGemsAnswer =>
      'Puedes obtener gemas mediante recompensas y paquetes disponibles en la tienda. Sirven para adquirir avatares, cosméticos y potenciadores.';

  @override
  String get faqCommunityEventQuestion =>
      '¿Cómo participo en un evento comunitario?';

  @override
  String get faqCommunityEventAnswer =>
      'Abre Comunidad, entra en Eventos, selecciona uno disponible y presiona Unirme. Allí podrás revisar sus detalles y participantes.';

  @override
  String get notificationsChannelName => 'Notificaciones de EcoMind';

  @override
  String get notificationsChannelDescription =>
      'Retos, materiales, logros y actividad de la comunidad.';
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');

  @override
  String get questsOfflineRejected =>
      'El servidor no pudo aceptar estos cambios. Tus respuestas guardadas se conservan en este dispositivo.';

  @override
  String get questsOfflinePending =>
      'Finalización pendiente de sincronización. Las recompensas estarán disponibles tras la confirmación del servidor.';

  @override
  String get questsOfflineEdited =>
      'Cambios guardados en este dispositivo. Se sincronizarán cuando haya conexión.';
}
