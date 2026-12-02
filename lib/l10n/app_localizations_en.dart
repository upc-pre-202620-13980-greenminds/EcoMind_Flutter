// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EcoMind';

  @override
  String get logoDescription => 'EcoMind logo';

  @override
  String get navStore => 'Store';

  @override
  String get navRanking => 'Ranking';

  @override
  String get rankingLocal => 'Local';

  @override
  String get rankingGlobal => 'Global';

  @override
  String get rankingFriends => 'Friends';

  @override
  String get rankingFamilies => 'Families';

  @override
  String get rankingDaily => 'Daily';

  @override
  String get rankingWeekly => 'Weekly';

  @override
  String get rankingMonthly => 'Monthly';

  @override
  String get rankingAllTime => 'All-time';

  @override
  String get rankingLoading => 'Loading rankings…';

  @override
  String get rankingLocked => 'Complete an activity to access the ranking';

  @override
  String get rankingLockedDescription =>
      'You need to have completed an activity in the last seven days.';

  @override
  String get rankingSessionRequired => 'Sign in again to view the ranking';

  @override
  String get rankingLoadFailed => 'Couldn’t load the ranking';

  @override
  String get rankingLoadFailedDescription =>
      'Check your connection and try again.';

  @override
  String get rankingRetry => 'Try again';

  @override
  String get rankingEmpty => 'No information available';

  @override
  String get rankingLocalityRequired =>
      'Choose your locality to see the local ranking';

  @override
  String get rankingLocalityDescription =>
      'Join a local community to compare EcoPoints with nearby members.';

  @override
  String get rankingChooseLocality => 'Open Communities';

  @override
  String get rankingYourFamily => 'Your family';

  @override
  String get rankingYourPosition => 'Your position';

  @override
  String rankingPosition(String position, String points) {
    return '#$position · $points EcoPoints';
  }

  @override
  String get rankingNoPosition => 'No position in this period';

  @override
  String get rankingToday => 'Today';

  @override
  String get rankingThisWeek => 'This week';

  @override
  String get rankingThisMonth => 'This month';

  @override
  String rankingTopForPeriod(String period) {
    return 'Top 20 · $period';
  }

  @override
  String get rankingEcopoints => 'EcoPoints';

  @override
  String rankingCurrentName(String name) {
    return '$name (You)';
  }

  @override
  String get navMainMenu => 'Quests';

  @override
  String get navProgress => 'Progress';

  @override
  String get progressActive => 'In Progress';

  @override
  String get progressFamily => 'Family Quest';

  @override
  String get progressFinished => 'Finished';

  @override
  String get progressSeeMore => 'See more';

  @override
  String get progressViewHistory => 'View history';

  @override
  String get progressHistory => 'Quest history';

  @override
  String get progressEmptyActive => 'You have no active activities.';

  @override
  String get progressEmptyFamily => 'Create a family plan to start!';

  @override
  String get progressEmptyFinished =>
      'You haven’t completed any activities yet. Start one!';

  @override
  String get progressUnavailableQuest => 'Unavailable quest';

  @override
  String get progressMissingDate => 'Completion date unavailable';

  @override
  String progressCompletedOn(String date) {
    return 'Completed on $date';
  }

  @override
  String get progressLoadError =>
      'We couldn’t update your progress. Pull down or try again.';

  @override
  String get progressCreateFamilyPlan => 'Create family plan';

  @override
  String get progressShowCompletions => 'Show other completions';

  @override
  String get progressHideCompletions => 'Hide other completions';

  @override
  String get navCommunity => 'Community';

  @override
  String get navProfile => 'Profile';

  @override
  String get topBarNotifications => 'Notifications';

  @override
  String get topBarSettings => 'Settings';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonMessage => 'This section will be available soon.';

  @override
  String get loading => 'Loading';

  @override
  String get signInEmailLabel => 'Email';

  @override
  String get signInPasswordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signInNoAccount => 'Don\'t have an account?';

  @override
  String get signInSignUpLink => 'Sign up';

  @override
  String get signInVerifyEmailHint =>
      'If you just signed up, verify your email first.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signUpNameLabel => 'Name';

  @override
  String get signUpConfirmPasswordLabel => 'Confirm password';

  @override
  String get signUpTermsPrefix => 'I agree to the';

  @override
  String get signUpTermsLink => 'terms & policy';

  @override
  String get signUpTermsCheckbox => 'I agree to the terms and policy';

  @override
  String get signUpButton => 'Sign up';

  @override
  String get signUpHaveAccount => 'Already have an account?';

  @override
  String get termsTitle => 'Terms & policy';

  @override
  String get termsBody =>
      'Version 1.2 · Updated November 12, 2026\n\n1. About EcoMind\nEcoMind is an academic sustainability and learning application developed by the GreenMinds project team as part of a UPC university course. These terms cover account access and the activities, family, community, learning and reward features available in this build. Availability may vary while the project is developed.\n\n2. Accounts and acceptance\nRegister with information you are authorized to use. Read these terms and the privacy information below before selecting the acceptance checkbox. Keep your password, email verification codes and recovery links private. Your email is used to verify registration and recover access. Sign out after using a shared device. Stopping use of the app does not delete your account; see section 7. If you do not agree, do not complete registration or stop using the account.\n\n3. Children and responsible adults\nChildren may participate only with the involvement and any legally required authorization of a parent or guardian. School use should be coordinated by a responsible adult. Linking accounts as a family does not verify that a participant is a legal parent or guardian. Selecting Student or Parent is a profile choice; it does not verify age, guardianship or parental authorization. Do not provide information about another child without the necessary authority.\n\n4. Information used by the app\nRegistration uses a name, email, password and profile role. The server stores a password hash; the app keeps session credentials on the device while you are signed in. Depending on the features you use, the server also keeps profile details, family and friendship relationships, commitments, activity and progress records, points and achievements, community participation, learning preferences and purchase or gem transaction records. Only provide information needed for the activity you choose.\n\n5. Purpose and visibility\nThese records support account access, verification and recovery, the features you request, progress and rewards, and project validation. Your name, avatar, posts, reactions, shared achievements or participation may be visible to other participants through the relevant family, friend or community features. Do not treat community content as private. Do not publish passwords, recovery links, precise home locations, sensitive information or images of other people without permission. Accepting these terms does not authorize unrelated marketing or unrestricted use of personal images.\n\n6. Service providers and payments\nAzure hosts the configured backend and database and processes stored app records. Azure Communication Services Email processes the recipient address and verification or recovery message. Resend may be used if configured in another project environment. Cloudinary processes event images uploaded through the community features. Development versions may record verification codes and recovery tokens in server logs visible to the project team; use test accounts for shared demonstrations. The payment screens in this academic build use a sandbox and have not been validated for real purchases. Do not enter real card or bank account details; use only designated payment test data. Minors must involve their responsible adult. Never send payment details through community posts or support messages.\n\n7. Control of your information\nSigning out removes session credentials from this device; it does not erase the server account or shared records. It does not end sessions on other devices or invalidate access credentials already issued by the server before they expire. Contact the project team if you suspect your account or device is compromised. Uninstalling the app also does not erase backend data. This build does not provide a self-service account deletion or data export screen. You may request access, correction or deletion of your information, or object to a use of your information, through the GreenMinds project contact who provided this academic build, using that private course or project channel. Identify the account email, but never send a password, code or recovery link. Requests require manual handling and appropriate identity verification. App data is used for the stated features and academic validation; no fixed automatic deletion schedule for account records is implemented in this build.\n\n8. Participation, content and safety\nTreat other participants respectfully. Do not harass, impersonate others, manipulate activity results, misuse accounts or attempt unauthorized access. Complete activities honestly and choose actions that are safe and appropriate for your age and surroundings. Respect the authors, sources and licenses of educational materials and content you share. Activities are educational guidance and do not replace professional safety advice or emergency services.\n\n9. Points, rewards and environmental claims\nEcoPoints, gems, streaks, rankings and achievements describe participation within EcoMind. They are not cash, investments or proof of measured environmental savings. Completing an activity does not by itself certify a reduction in water, energy, emissions or waste. Any stated estimate must be interpreted with its source and limitations.\n\n10. Project availability and updates\nEcoMind is an academic project and may contain incomplete features, interruptions or errors. Do not use it as the only record of essential information. Updates to these terms will identify their version and date and can be read from registration or your account. Nothing in these terms removes rights that cannot be waived under applicable law. Contact the GreenMinds team through the private project channel used to receive this build for account, privacy or content concerns.';

  @override
  String get verifyEmailSubtitle => 'You\'re almost there!';

  @override
  String verifyEmailMessage(String email) {
    return 'We\'ve sent an email to $email. Please check your inbox and enter the code.';
  }

  @override
  String get verifyEmailCodeLabel => 'Confirmation code';

  @override
  String get verifyEmailButton => 'Confirm email';

  @override
  String get verifyEmailResend => 'Resend code';

  @override
  String get verifyEmailCodeResent => 'We sent you a new code.';

  @override
  String get verifyEmailGoBack => 'Go back';

  @override
  String get errorEmailRequired => 'Enter your email address.';

  @override
  String get errorEmailInvalid => 'Enter a valid email address.';

  @override
  String get errorPasswordRequired => 'Enter your password.';

  @override
  String get errorInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get errorNameInvalid => 'Enter your name (2 to 120 characters).';

  @override
  String get errorPasswordPolicy =>
      'The password must have 8 to 72 characters, with at least one letter and one digit.';

  @override
  String get errorPasswordMismatch => 'The passwords do not match.';

  @override
  String get errorTermsRequired => 'You must accept the terms and policy.';

  @override
  String get errorEmailConflict => 'This email address is already registered.';

  @override
  String get errorCodeFormat => 'Enter the 6-digit code.';

  @override
  String get errorCodeInvalid => 'The verification code is not valid.';

  @override
  String get errorCodeExpired =>
      'The verification code has expired. Request a new one.';

  @override
  String get errorCodeAttempts => 'Too many attempts. Request a new code.';

  @override
  String get signUpRoleLabel => 'I am a';

  @override
  String get errorRoleRequired => 'Select a role.';

  @override
  String get commitmentTitle => 'My commitment';

  @override
  String get commitmentEmpty => 'Set a personal commitment to keep you going.';

  @override
  String get commitmentAdd => 'Add commitment';

  @override
  String get commitmentAddTitle => 'Add commitment';

  @override
  String get commitmentEditTitle => 'Edit commitment';

  @override
  String get commitmentSubtitle =>
      'What sustainable habit do you want to keep?';

  @override
  String get commitmentLabel => 'My commitment';

  @override
  String get commitmentPlaceholder => 'Write your commitment';

  @override
  String get commitmentSave => 'Save commitment';

  @override
  String get commitmentRetry => 'Retry';

  @override
  String get commitmentCancel => 'Cancel';

  @override
  String get commitmentRequired => 'Write a commitment before saving.';

  @override
  String commitmentLength(int max) {
    return 'Your commitment can have up to $max characters.';
  }

  @override
  String commitmentCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String commitmentCounterDescription(int count, int max) {
    return '$count of $max characters';
  }

  @override
  String get commitmentSaveFailed => 'Couldn’t save your commitment.';

  @override
  String get commitmentSaveFailedHint => 'Your text is still here. Try again.';

  @override
  String get medalsTitle => 'Medals and achievements';

  @override
  String get medalsEmpty => 'You have no medals yet.';

  @override
  String get achievementViewAll => 'View all';

  @override
  String get achievementViewAllLabel => 'View all medals and achievements';

  @override
  String get achievementDetailTitle => 'Achievement details';

  @override
  String get achievementEarned => 'Earned';

  @override
  String get achievementPending => 'Pending';

  @override
  String get achievementArchived => 'Archived';

  @override
  String achievementEarnedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Earned · $countString';
  }

  @override
  String achievementPendingCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Pending · $countString';
  }

  @override
  String get achievementPendingEmpty => 'You have no pending achievements.';

  @override
  String get achievementLoadFailed => 'Could not load achievements. Try again.';

  @override
  String get achievementNotFound => 'This achievement is no longer available.';

  @override
  String get achievementSessionExpired =>
      'Your session has expired. Sign in again.';

  @override
  String get achievementUntitled => 'Achievement';

  @override
  String get achievementRequirement => 'Requirement';

  @override
  String get achievementAwardDate => 'Date earned';

  @override
  String achievementQuestTarget(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Complete $countString quests',
      one: 'Complete 1 quest',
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
      other: 'Reach a streak of $countString days',
      one: 'Reach a streak of 1 day',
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
      other: 'Earn $countString EcoPoints',
      one: 'Earn 1 EcoPoint',
    );
    return '$_temp0';
  }

  @override
  String achievementMetricTarget(String metric, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$metric · Target: $countString';
  }

  @override
  String get familyEmptyStudentMessage =>
      'A parent can create a family and add you as a member.';

  @override
  String get preferencesQuests => 'New and daily quests';

  @override
  String get preferencesQuestsDescription =>
      'New quests available and daily quests';

  @override
  String get preferencesLearning => 'Learning reminders';

  @override
  String get preferencesLearningDescription =>
      'Pending materials you haven’t reviewed';

  @override
  String get errorResetOutcomeUnknown =>
      'We couldn\'t confirm the password change. Try signing in with your new password, or retry without changing it.';

  @override
  String get errorConnection => 'Could not connect to the server. Try again.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String topBarGems(int count) {
    return '$count gems';
  }

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileEdit => 'Edit';

  @override
  String get roleParent => 'Parent';

  @override
  String get roleStudent => 'Student';

  @override
  String get profileStatStreak => 'Day streak';

  @override
  String get profileStatEcopoints => 'EcoPoints';

  @override
  String get profileStatGems => 'Gems';

  @override
  String profileStatDescription(int value, String label) {
    return '$value, $label';
  }

  @override
  String get profileShare => 'Share';

  @override
  String get profileFavorites => 'Favorites';

  @override
  String get profileTabProfile => 'Profile';

  @override
  String get profileTabFriends => 'Friends';

  @override
  String get profileTabFamily => 'Family';

  @override
  String get profileTryAgain => 'Try again';

  @override
  String get profileErrorTitle => 'Couldn’t load your profile';

  @override
  String get profileErrorMessage =>
      'Your information is currently unavailable.\nTry again to reload it.';

  @override
  String get signOut => 'Sign out';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get editProfileNameLabel => 'Name';

  @override
  String get editProfileNamePlaceholder => 'Write name';

  @override
  String get editProfileRoleLabel => 'Role';

  @override
  String get editProfileSave => 'Save changes';

  @override
  String get editProfileCancel => 'Cancel';

  @override
  String get editProfileNameRequired => 'Enter your name.';

  @override
  String get editProfileNameLength => 'The name must have 2 to 120 characters.';

  @override
  String get editProfileSaveFailed => 'Couldn’t save your changes.';

  @override
  String get editProfileSaveFailedHint => 'Your text is still here. Try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get tabError => 'This information could not be loaded.';

  @override
  String get familyEmptyTitle => 'No family yet';

  @override
  String get familyEmptyMessage =>
      'Create your family to bring everyone together.';

  @override
  String get familyCreate => 'Create family';

  @override
  String get familyManage => 'Manage';

  @override
  String familyMembersCount(int count) {
    return 'Members · $count';
  }

  @override
  String get familyManagerRole => 'Parent · family manager';

  @override
  String get familyRoleParent => 'Parent';

  @override
  String get familyRoleChild => 'Child';

  @override
  String get familyYou => 'You';

  @override
  String get createFamilyTitle => 'Create family';

  @override
  String get familyNameLabel => 'Family name';

  @override
  String get familyNamePlaceholder => 'Write family name';

  @override
  String get familyCommitmentLabel => 'Family commitment';

  @override
  String get familyCommitmentPlaceholder => 'Write family commitment';

  @override
  String get familyNameRequired => 'Enter a family name.';

  @override
  String get familyCommitmentRequired => 'Enter a family commitment.';

  @override
  String get familyRequiredInfo => 'Complete the required information.';

  @override
  String get createFamilySave => 'Save changes';

  @override
  String get errorCreatorNotParent =>
      'Only a parent account can create a family.';

  @override
  String get errorAlreadyInFamily => 'You already belong to a family.';

  @override
  String get errorFamilyFull => 'A family can have up to 5 members.';

  @override
  String get manageFamilyTitle => 'Manage family';

  @override
  String get manageMembersTitle => 'Members';

  @override
  String get manageAddMember => 'Add member';

  @override
  String get manageEditMember => 'Edit';

  @override
  String manageEditMemberDescription(String name) {
    return 'Open $name';
  }

  @override
  String get manageNoMembers => 'No other members yet.';

  @override
  String get inviteTitle => 'Invite a friend';

  @override
  String get inviteChooseFriend => 'Choose a friend';

  @override
  String get inviteSearchHint => 'Search your friends';

  @override
  String get inviteFriendSubtitle => 'Friend';

  @override
  String get inviteButton => 'Invite';

  @override
  String inviteButtonDescription(String name) {
    return 'Add $name to the family';
  }

  @override
  String get inviteEmpty =>
      'None of your friends can join right now. Friends who already belong to a family are not shown.';

  @override
  String inviteAdded(String name) {
    return '$name was added to the family.';
  }

  @override
  String get memberTitle => 'Family member';

  @override
  String get memberRoleLabel => 'Role in the family';

  @override
  String get memberRoleHelp =>
      'This describes their place in the family.\nIt does not change their account role.';

  @override
  String get removeMemberAction => 'Remove member';

  @override
  String get removeMemberTitle => 'Remove member';

  @override
  String removeMemberMessage(String name, String family) {
    return 'Remove $name from $family?\nThey will no longer belong to this family.';
  }

  @override
  String get conflictTitle => 'Add family member';

  @override
  String get conflictHeading => 'Already in a family';

  @override
  String get conflictMessage =>
      'A user can belong to only one active family at a time.';

  @override
  String get conflictBack => 'Back to members';

  @override
  String get weeklyReportTitle => 'Family weekly report';

  @override
  String get weeklyReportView => 'View report';

  @override
  String get weeklyReportLink => 'Weekly report';

  @override
  String get weeklyReportThisWeek => 'This week';

  @override
  String get weeklyReportProgress => 'Weekly progress';

  @override
  String weeklyReportQuests(int completed, int total) {
    return '$completed of $total quests completed';
  }

  @override
  String weeklyReportAchievements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count achievements earned this week',
      one: '1 achievement earned this week',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportNoData =>
      'There is not enough data to generate a report this week.';

  @override
  String get weeklyReportNoFamily =>
      'Create your family to see its weekly report.';

  @override
  String topBarNotificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications, $count unread',
      one: 'Notifications, 1 unread',
    );
    return '$_temp0';
  }

  @override
  String get topBarNotificationsCurrent =>
      'Notifications. You are already in Notifications.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAllRead => 'All caught up';

  @override
  String get notificationsMarkAll => 'Mark all as read';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyMessage =>
      'You’ll be notified about family achievements, weekly reports and community events.';

  @override
  String get notificationsErrorTitle => 'Couldn’t load your notifications';

  @override
  String get notificationsErrorMessage =>
      'Your notifications are currently unavailable. Try again to reload them.';

  @override
  String get notificationsActionFailed =>
      'Couldn’t update your notifications. Try again.';

  @override
  String get notificationsLabelAchievements => 'ACHIEVEMENTS';

  @override
  String get notificationsLabelProgress => 'PROGRESS';

  @override
  String get notificationsLabelEvents => 'EVENTS';

  @override
  String get notificationsLabelCommunity => 'COMMUNITY';

  @override
  String get notificationsLabelQuests => 'QUESTS';

  @override
  String get notificationsLabelLearning => 'LEARNING';

  @override
  String notificationsTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String notificationsTimeHours(int hours) {
    return '$hours h';
  }

  @override
  String get notificationsTimeYesterday => 'Yesterday';

  @override
  String notificationsTimeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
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
    return 'Unread. $category. $title. $message. $time';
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
  String get preferencesTitle => 'Notification preferences';

  @override
  String get preferencesDescription =>
      'Choose which notifications you want to receive.';

  @override
  String get preferencesAchievements => 'Achievements and badges';

  @override
  String get preferencesAchievementsDescription =>
      'Family badges and achievements';

  @override
  String get preferencesWeekly => 'Weekly progress summary';

  @override
  String get preferencesWeeklyDescription => 'Your family weekly report';

  @override
  String get preferencesEvents => 'Family community events';

  @override
  String get preferencesEventsDescription =>
      'Events for families published in your community';

  @override
  String get preferencesActivity => 'Community activity';

  @override
  String get preferencesActivityDescription =>
      'Reactions, shared achievements and community goals';

  @override
  String get preferencesSaveFailed =>
      'Couldn’t save your preference. Try again.';

  @override
  String get errorResetTokenInvalid =>
      'This reset link has expired or was already used. Request a new link to reset your password.';

  @override
  String get errorEmailDelivery =>
      'We couldn\'t send the email right now. Try again in a few minutes.';

  @override
  String get signInForgotPassword => 'Forgot your password?';

  @override
  String get recoveryTitle => 'Reset your password';

  @override
  String get recoveryMessage =>
      'Enter the email of your parent account and we\'ll send you a link to create a new password.';

  @override
  String get recoveryButton => 'Send link';

  @override
  String get recoveryBackToSignIn => 'Back to sign in';

  @override
  String get recoverySentTitle => 'Check your email';

  @override
  String recoverySentMessage(String email) {
    return 'If $email belongs to an EcoMind parent account, you\'ll receive a link to reset your password. Open it on this device. If you don\'t see it, check your spam folder.';
  }

  @override
  String get recoveryResend => 'Send the link again';

  @override
  String get recoveryLinkResent => 'If the account exists, we sent a new link.';

  @override
  String get recoveryChangeEmail => 'Use a different email';

  @override
  String get resetTitle => 'Create a new password';

  @override
  String get resetMessage => 'Choose a new password for your EcoMind account.';

  @override
  String get resetPasswordLabel => 'New password';

  @override
  String get resetConfirmPasswordLabel => 'Confirm new password';

  @override
  String get resetButton => 'Save new password';

  @override
  String get resetInvalidTitle => 'This link isn\'t valid';

  @override
  String get resetInvalidMessage =>
      'The link is incomplete or damaged. Request a new link to reset your password.';

  @override
  String get resetRequestNewLink => 'Request a new link';

  @override
  String get resetSuccessTitle => 'Password updated';

  @override
  String get resetSuccessMessage =>
      'Your password was changed. Sign in with your new password.';

  @override
  String get questsWelcome => 'Welcome back';

  @override
  String questsWelcomeName(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get questsPickUp => 'Pick up where you left off';

  @override
  String get questsContinue => 'Continue quest';

  @override
  String get questsRecommended => 'Recommended quests';

  @override
  String get questsSearch => 'Search';

  @override
  String get questsSearchHint => 'Search by title';

  @override
  String questsMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String questsAge(int age) {
    return 'Ages $age+';
  }

  @override
  String get questsRetry => 'Try again';

  @override
  String get questsEmpty => 'There are no recommendations right now.';

  @override
  String get questsNoResults => 'No quests found.';

  @override
  String get questsPendingError => 'Could not load your pending quest.';

  @override
  String get questsCatalogError => 'Could not load the recommendations.';

  @override
  String get questsResponse => 'Your answer';

  @override
  String questsMinCharacters(int count) {
    return 'Minimum $count characters';
  }

  @override
  String get questsStart => 'Start quest';

  @override
  String get questsFinish => 'Finish quest';

  @override
  String get questsCompleted => 'Quest completed';

  @override
  String get questsDetailLabel => 'QUEST';

  @override
  String get questsEnergy => 'energy';

  @override
  String get questsWater => 'water';

  @override
  String get questsRecycle => 'recycling';

  @override
  String get questsCollaborative => 'collaborative';

  @override
  String questsRewardPoints(int count) {
    return '$count EcoPoints';
  }

  @override
  String questsRewardGems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gems',
      one: '1 gem',
    );
    return '$_temp0';
  }

  @override
  String questsPercentCompleted(int percent) {
    return '$percent% completed';
  }

  @override
  String questsAnswerCount(int count, int minimum) {
    return '$count / $minimum characters minimum';
  }

  @override
  String get questsAnswerSaved => 'Saved';

  @override
  String get questsViewSaved => 'View saved answers';

  @override
  String get questsRestart => 'Restart quest';

  @override
  String get questsActivitiesUnavailable =>
      'These activities are unavailable here.';

  @override
  String get questsStarting => 'Ready... set...\nQuest started!';

  @override
  String get questsCelebration => 'Quest completed!\nGood job!';

  @override
  String get questsNice => 'Nice!';

  @override
  String get questsDaily => 'Daily quest';

  @override
  String get questsPending => 'Quest in progress';

  @override
  String get questsFilters => 'Filters';

  @override
  String get questsFilterCategory => 'Category';

  @override
  String get questsFilterType => 'Quest type';

  @override
  String get questsFilterAge => 'Recommended age';

  @override
  String get questsFilterTime => 'Estimated time';

  @override
  String get questsFilterApply => 'Apply';

  @override
  String get questsFilterMinigame => 'Minigame';

  @override
  String get questsFilterActivities => 'Activities';

  @override
  String questsFilterAgeRange(String range) {
    return 'Ages $range';
  }

  @override
  String get questsFilterUpTo15 => 'Up to 15 min';

  @override
  String get questsFilterOver60 => 'More than 60 min';

  @override
  String get communityFormTitle => 'New Community';

  @override
  String get communityFormName => 'Community name';

  @override
  String get communityFormDescription => 'Description';

  @override
  String get communityFormTopic => 'Topic';

  @override
  String get communityFormLimit => 'Limit';

  @override
  String get communityFormIcon => 'Icon';

  @override
  String get communityFormIconHint => 'Optional. JPG or PNG, up to 5 MiB.';

  @override
  String get communityFormChooseIcon => 'Choose icon';

  @override
  String get communityFormRemoveIcon => 'Remove icon';

  @override
  String get communityFormImageError => 'The image could not be displayed.';

  @override
  String get communityFormParentOnly =>
      'Only users with the parent role can create communities.';

  @override
  String get communityFormSaving => 'Creating…';

  @override
  String get communityFormCancel => 'Cancel';

  @override
  String communityDirectoryLocality(String locality) {
    return 'Locality: $locality';
  }

  @override
  String get communityChangeLocality => 'Change';

  @override
  String get communityDetectLocation => 'Detect location';

  @override
  String get communityLocationPrecisionRequired =>
      'No location was received with approximate access. Enable precise location in app settings and try again, or enter your locality manually.';

  @override
  String get communityDetectingLocation => 'Detecting locality...';

  @override
  String get communityLocationPermissionDenied =>
      'Location permission was denied. Try again or enter your locality manually.';

  @override
  String get communityLocationPermissionPermanent =>
      'Enable location permission in app settings, then try again. You can also enter your locality manually.';

  @override
  String get communityLocationDisabled =>
      'Turn on location services, then try again, or enter your locality manually.';

  @override
  String get communityLocationUnavailable =>
      'Could not obtain your location. Try again or enter your locality manually.';

  @override
  String get communityGeocodingUnavailable =>
      'Could not identify your locality. Try again or enter it manually.';

  @override
  String get communityLocationSettings => 'Open settings';

  @override
  String get communityLocationSettingsError =>
      'Could not open settings. Open your device settings manually.';

  @override
  String get communityJoin => 'Join';

  @override
  String get communityNoDescription => 'No description available.';

  @override
  String get communityJoinLocality => 'Locality';

  @override
  String get communityJoinCreator => 'Created by';

  @override
  String get communityCreatorUnavailable => 'Not available';

  @override
  String get communityCreatorRetry => 'Retry creator lookup';

  @override
  String get communityEnter => 'Enter';

  @override
  String get communityDirectoryCommunities => 'Communities';

  @override
  String get communityDirectoryDiscover => 'Discover';

  @override
  String get communityDirectoryLocalEmpty =>
      'No communities found. Try another search or change the locality.';

  @override
  String get communityDirectoryTopicEmpty =>
      'No communities found in this view.';

  @override
  String get communityLocal => 'Local Community';

  @override
  String get communityMore => 'More Communities';

  @override
  String get communityAwards => 'Awards';

  @override
  String get communityEvents => 'Events';

  @override
  String get communityNews => 'News';

  @override
  String get communitySearch => 'Search';

  @override
  String get communityCreate => '+ Create';

  @override
  String get communityMyEvents => 'My Events';

  @override
  String get communityNoEvents => 'No events to show.';

  @override
  String goalFlowTitle(int target, String topic) {
    return 'Community Goal: Complete $target $topic Quests';
  }

  @override
  String get goalFlowLoading => 'Loading community goal...';

  @override
  String get goalFlowProgress => 'Progress';

  @override
  String goalFlowCount(int progress, int target) {
    return '$progress out of $target';
  }

  @override
  String goalFlowParticipants(int count) {
    return '$count participants';
  }

  @override
  String get goalFlowExpand => 'Show goal details';

  @override
  String get goalFlowCollapse => 'Hide goal details';

  @override
  String get goalFlowCreate => 'Create';

  @override
  String get goalFlowJoin => 'Join';

  @override
  String get goalFlowJoined => 'You joined this goal';

  @override
  String get goalFlowOtherActive =>
      'You already participate in another active goal.';

  @override
  String get goalFlowRefresh => 'Refresh';

  @override
  String get goalFlowCreateTitle => 'Create community goal';

  @override
  String get goalFlowChooseTopic => 'Choose a topic';

  @override
  String goalFlowTargetPreview(int members, int target) {
    return '$members members × 10 = $target Quests. The final target is calculated when the goal is created.';
  }

  @override
  String get goalFlowAutoJoin =>
      'You will join automatically. The target stays fixed after creation.';

  @override
  String get goalFlowError =>
      'Could not update the goal. Refresh to check its current state.';

  @override
  String get goalFlowWater => 'Water';

  @override
  String get goalFlowEnergy => 'Energy';

  @override
  String get goalFlowRecycle => 'Recycling';

  @override
  String get goalFlowCancel => 'Cancel';

  @override
  String get communityNoGoal => 'No active community goal.';

  @override
  String get communityNoAwards => 'No community awards to show.';

  @override
  String get communityNoNews => 'No news to show.';

  @override
  String get communityGoalHint =>
      'When a community goal is available, it will appear here.';

  @override
  String communityGoalProgress(int progress, int target) {
    return 'Progress: $progress / $target';
  }

  @override
  String get communityOptions => 'Community options';

  @override
  String get communityViewLocal => 'View local communities';

  @override
  String get communityLeaveTitle => 'Leave community';

  @override
  String get communityLeaveConfirm => 'Leave';

  @override
  String communityLeaveConfirmation(String name) {
    return 'Leave $name? Your participation in community goals and event registrations, including family registrations you made, will be cancelled. Events you created and their chats will be deleted.';
  }

  @override
  String get communityBackToList => 'Back to communities';

  @override
  String get communityViewTopics => 'View topic communities';

  @override
  String get communityFiltersPending => 'Event filters are not available yet.';

  @override
  String get communitySystemAuthor => 'EcoMind';

  @override
  String get communityChooseReaction => 'Choose your reaction';

  @override
  String get communityReactionsTitle => 'Reactions';

  @override
  String get communityYourReaction => 'Yours';

  @override
  String get communityRemoveReaction => 'Remove my reaction';

  @override
  String get communityReactionsRetry => 'Retry';

  @override
  String get communityReactionsClose => 'Close';

  @override
  String get communityReactionsError =>
      'Could not synchronize reactions. Reload to check their current state.';

  @override
  String get communityReactionLike => 'Like';

  @override
  String get communityReactionLove => 'Love';

  @override
  String get communityReactionFunny => 'Funny';

  @override
  String get communityReactionSurprise => 'Surprise';

  @override
  String get communityReactionSad => 'Sad';

  @override
  String get communityReactionAngry => 'Angry';

  @override
  String get communityMemberAuthor => 'Community member';

  @override
  String communityReactions(int count) {
    return '$count reactions';
  }

  @override
  String topBarStreak(int count) {
    return 'Streak: $count days';
  }

  @override
  String get partyInvitations => 'Quest invitations';

  @override
  String get partyEmptyInvitations => 'You have no pending invitations.';

  @override
  String get partyParticipants => 'Participants';

  @override
  String get partyInviteFriends => 'Invite friends';

  @override
  String get partyAccept => 'Accept';

  @override
  String get partyDecline => 'Decline';

  @override
  String get partyInvite => 'Invite';

  @override
  String get partyInvited => 'Invited';

  @override
  String get partyJoined => 'Joined';

  @override
  String get partyUnavailable => 'Unavailable';

  @override
  String get partyNoFriends => 'You have no friends available to invite.';

  @override
  String get partySearch => 'Search friends';

  @override
  String get partyNoMatches => 'No friends found.';

  @override
  String get partyStart => 'Start quest';

  @override
  String get partyLeave => 'Leave session';

  @override
  String get partyRemove => 'Remove';

  @override
  String get partyCancelSession => 'Cancel session';

  @override
  String get partyOwner => 'Organizer';

  @override
  String get partyPending => 'Pending';

  @override
  String get partyAccepted => 'Accepted';

  @override
  String partyUser(int id) {
    return 'User $id';
  }

  @override
  String get partyError => 'Could not update the session. Try again.';

  @override
  String get partyWaiting => 'The organizer must start the session.';

  @override
  String get partyAcceptBlocked =>
      'You already have an active session or quest. You cannot accept another invitation for this quest.';

  @override
  String get partyConfirmTitle => 'Do you want to continue?';

  @override
  String get partyConfirm => 'Continue';

  @override
  String get partyDismiss => 'Go back';

  @override
  String get partyLeaveWarning => 'You will leave the collaborative session.';

  @override
  String get partyRemoveWarning =>
      'This participant will be removed from the session.';

  @override
  String get partyCancelWarning =>
      'The session will be canceled for all participants.';

  @override
  String get partyStartWarning => 'Starting will close pending invitations.';

  @override
  String get partyReceivedWarning =>
      'Your pending invitations for this quest will become unavailable.';

  @override
  String get questsSessionExpired => 'Your session has expired. Sign in again.';

  @override
  String get familyPlansTitle => 'Family plans';

  @override
  String familyPlanTitle(int id) {
    return 'Family plan #$id';
  }

  @override
  String get familyPlanCreate => 'Create plan';

  @override
  String get familyPlanLoad => 'Load';

  @override
  String get familyPlanSave => 'Save';

  @override
  String get familyPlanActivate => 'Activate plan';

  @override
  String get familyPlanComplete => 'Complete plan';

  @override
  String get familyPlanEdit => 'Edit plan';

  @override
  String get familyPlanDelete => 'Delete plan';

  @override
  String get familyPlanCancel => 'Cancel plan';

  @override
  String get familyPlanAddTab => 'Add quests';

  @override
  String get familyPlanManageTab => 'Manage plan';

  @override
  String get familyPlanAdd => 'Add';

  @override
  String get familyPlanAdded => 'Added';

  @override
  String get familyPlanRemove => 'Remove';

  @override
  String get familyPlanMoveUp => 'Move quest up';

  @override
  String get familyPlanMoveDown => 'Move quest down';

  @override
  String familyPlanSelection(int count) {
    return 'Selected quests: $count';
  }

  @override
  String get familyPlanEmptySelection =>
      'Add at least one quest to activate the plan.';

  @override
  String get familyPlanEmpty => 'There are no family plans yet.';

  @override
  String get familyPlanNoFamily =>
      'Join or create a family from the Family tab to access its plans.';

  @override
  String get familyPlanParentOnly => 'Only a family parent can create plans.';

  @override
  String get familyPlanOwnerOnly => 'Only the plan owner can make changes.';

  @override
  String get familyPlanUnavailable => 'This quest is no longer available.';

  @override
  String get familyPlanInactive =>
      'This plan is no longer active. You can view its progress.';

  @override
  String get familyPlanSaved => 'Plan saved.';

  @override
  String get familyPlanDraft => 'Draft';

  @override
  String get familyPlanActive => 'Active';

  @override
  String get familyPlanCompleted => 'Completed';

  @override
  String get familyPlanCancelled => 'Canceled';

  @override
  String get familyPlanDeleteWarning =>
      'This draft and its quest selection will be deleted.';

  @override
  String get familyPlanCancelWarning =>
      'The active plan will be canceled for the whole family. Recorded progress will be preserved.';

  @override
  String get familyPlanCompletedTitle => 'Plan completed!';

  @override
  String get familyPlanCompletedMessage =>
      'Your family has completed all the quests in this plan.';

  @override
  String get familyPlanReturn => 'Return to plan';

  @override
  String get familyPlanViewActivities => 'View activities';

  @override
  String familyPlanProgress(int completed, int total) {
    return '$completed of $total quests completed';
  }

  @override
  String get familyPlanSearch => 'Search family quests';

  @override
  String get familyPlanNoResults => 'No family quests found.';

  @override
  String get familyPlanError =>
      'Could not load or update the plan. Swipe to try again.';

  @override
  String get familyPlanList => 'My family plans';

  @override
  String get familyPlanViewQuest => 'View Quest';

  @override
  String familyPlanQuestCount(int count) {
    return '$count planned quests';
  }

  @override
  String get familyPlanStart => 'Start';

  @override
  String get familyPlanLoadTitle => 'Saved family plans';

  @override
  String get familyPlanNo => 'No';

  @override
  String get familyPlanYes => 'Yes';

  @override
  String get familyPlanView => 'View family plan';

  @override
  String get familyPlanContinue => 'Continue plan';

  @override
  String get familyPlanStarted => 'Family quest started!';

  @override
  String get minigameTitle => 'Collect waste';

  @override
  String get minigamePlay => 'Start Minigame';

  @override
  String get minigameReplay => 'Play again';

  @override
  String minigameInstructions(int minScore) {
    return 'Tap the waste as it appears. Target score: $minScore.';
  }

  @override
  String get minigameUnavailable => 'This minigame is currently unavailable.';

  @override
  String minigameTime(int seconds) {
    return '$seconds s remaining';
  }

  @override
  String minigameScore(int score) {
    return 'Game score: $score';
  }

  @override
  String get minigameBottle => 'Collect bottle';

  @override
  String get minigameCan => 'Collect can';

  @override
  String get minigamePaper => 'Collect newspaper';

  @override
  String get minigameResult => 'Round result';

  @override
  String get minigameZeroReward =>
      'Try other minigames to keep earning ecopoints.';

  @override
  String get minigameUnsuccessful =>
      'You missed the target score. No reward was awarded for this round.';

  @override
  String get minigameRewardPending =>
      'Your score was recorded. The ecopoints are awaiting confirmation.';

  @override
  String get minigameCheckReward => 'Check reward again';

  @override
  String get minigameStartError => 'Couldn’t start the round.';

  @override
  String get minigameActiveAttempt =>
      'You already have an active round. Open that challenge to play or cancel it.';

  @override
  String get minigameFinishError => 'Couldn’t confirm the round result.';

  @override
  String get minigameCancelError => 'Couldn’t cancel the round.';

  @override
  String get minigameSessionExpired => 'Your session expired. Sign in again.';

  @override
  String minigameConfirmedReward(int count) {
    return '+$count ecoPoints';
  }

  @override
  String get questsOfflineRejected =>
      'The server could not accept these changes. Your saved answers remain on this device.';

  @override
  String get questsOfflinePending =>
      'Completion pending sync. Rewards will be available after server confirmation.';

  @override
  String get questsOfflineEdited =>
      'Changes saved on this device. They will sync when a connection is available.';

  @override
  String get gamificationProgressLink => 'Gamification progress';

  @override
  String get gamificationRewardLink => 'Reward history';

  @override
  String get gamificationGroupsLink => 'Group achievements';

  @override
  String get shareAchievement => 'Share achievement';

  @override
  String get confirmAchievementShare => 'Share this achievement?';

  @override
  String get confirmAchievementShareBody =>
      'Members of the selected community will be able to see it.';

  @override
  String get achievementSharePublished => 'Achievement published';

  @override
  String get achievementSharePending => 'Publication pending';

  @override
  String get achievementSharePendingBody =>
      'We received your request. Refresh for the latest status.';

  @override
  String get refreshAchievementShare => 'Check publication status';

  @override
  String get achievementShareNoCommunities =>
      'Join a community to share your achievement.';

  @override
  String get achievementShareSelectCommunity => 'Choose a community';

  @override
  String get previousAchievementDestination =>
      'Retrying uses the community selected for the original request.';

  @override
  String get gamificationNextWeeklyBonus => 'Next weekly streak bonus';

  @override
  String gamificationWeeklyBonusProgress(int goal, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining more active days',
      one: '1 more active day',
    );
    return 'Reach a $goal-day streak. $_temp0.';
  }

  @override
  String gamificationWeeklyBonusAmount(int points) {
    return '+$points EcoPoints';
  }

  @override
  String get gamificationWeeklyBonusPending => 'Awaiting streak update';

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends',
      one: '1 friend',
    );
    return '$_temp0';
  }

  @override
  String get friendsEmptyTitle => 'No friends yet';

  @override
  String get friendsEmptyMessage => 'Find a friend or send an invitation.';

  @override
  String get findFriendsTitle => 'Find friends';

  @override
  String get findFriendsSearchLabel => 'Search by name';

  @override
  String get findFriendsSearchHint => 'Enter a name';

  @override
  String get findFriendsFriends => 'Friends';

  @override
  String get findFriendsSent => 'Sent';

  @override
  String get findFriendsReply => 'Reply';

  @override
  String get findFriendsAdd => 'Add';

  @override
  String findFriendsReplyDescription(String name) {
    return 'Reply to the request of $name';
  }

  @override
  String findFriendsAddDescription(String name) {
    return 'Send a friend request to $name';
  }

  @override
  String get findFriendsEmptyTitle => 'No users found';

  @override
  String get findFriendsEmptyMessage => 'Try another name.';

  @override
  String get friendRequestsTitle => 'Friend requests';

  @override
  String friendRequestsRowDescription(int count) {
    return 'Friend requests, $count pending';
  }

  @override
  String friendRequestsReceived(int count) {
    return 'Received · $count';
  }

  @override
  String friendRequestsSent(int count) {
    return 'Sent · $count';
  }

  @override
  String get friendRequestsReceivedEmpty => 'No new requests.';

  @override
  String get friendRequestsSentEmpty => 'No pending invitations.';

  @override
  String get friendRequestsAccept => 'Accept';

  @override
  String get friendRequestsDecline => 'Decline';

  @override
  String friendRequestsAcceptDescription(String name) {
    return 'Accept the request of $name';
  }

  @override
  String friendRequestsDeclineDescription(String name) {
    return 'Decline the request of $name';
  }

  @override
  String get friendRequestsStatusPending => 'Pending';

  @override
  String get friendRequestsStatusDeclined => 'Declined';

  @override
  String get friendRequestsDeclinedNotice => 'This request was declined.';

  @override
  String get friendRequestsRetryNotice =>
      'A new invitation is available after 7 days.';

  @override
  String get friendErrorAlreadyExists =>
      'There is already a friend request between you and this user.';

  @override
  String get friendErrorAlreadyAnswered => 'This request was already answered.';

  @override
  String get friendErrorFailed => 'Couldn’t complete the request. Try again.';

  @override
  String get friendErrorUnansweredRecently =>
      'Your last request was not answered. You can send a new one 7 days after it expired.';

  @override
  String get friendErrorExpired =>
      'This request expired because it was not answered within 48 hours.';

  @override
  String get friendErrorCodeInvalid =>
      'The code has 8 letters or numbers, without 0, O, 1 and I.';

  @override
  String get friendErrorCodeNotFound => 'Nobody has this invitation code.';

  @override
  String get friendErrorOwnCode => 'This is your own invitation code.';

  @override
  String get friendErrorForbidden =>
      'Only the two friends can remove this friendship.';

  @override
  String get friendErrorWaitingPeriod =>
      'This request cannot be removed until its 7-day waiting period ends.';

  @override
  String get friendProfileTitle => 'Profile';

  @override
  String get friendProfileYouAreFriends => 'You are friends';

  @override
  String get friendProfileRemove => 'Remove friend';

  @override
  String friendProfileRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String friendProfileRemoveDescription(String name) {
    return 'Remove $name from your friends';
  }

  @override
  String get friendProfileRemoveMessage =>
      'You will no longer appear in each other’s friends list.';

  @override
  String get friendProfileRemoveFailed =>
      'Couldn’t remove your friend. Try again.';

  @override
  String friendProfileRemoved(String name) {
    return '$name is no longer your friend.';
  }

  @override
  String get inviteFriendsTitle => 'Invite friends';

  @override
  String get inviteFriendsSubtitle => 'Choose how to invite a friend.';

  @override
  String get inviteFriendsContacts => 'Choose contacts';

  @override
  String get inviteFriendsContactsHint => 'Select a friend to invite';

  @override
  String get inviteFriendsCode => 'Generate invitation code';

  @override
  String get inviteFriendsCodeHint => 'Share a code with your friend';

  @override
  String get inviteCodeRedeemTitle => 'Have a code? Enter it here';

  @override
  String get inviteCodeRedeemLabel => 'Invitation code';

  @override
  String get inviteCodeRedeemHint => 'Write the code of your friend';

  @override
  String get inviteCodeRedeemSend => 'Send friend request';

  @override
  String get chooseContactsTitle => 'Choose contacts';

  @override
  String get chooseContactsSearchLabel => 'Search';

  @override
  String get chooseContactsSearchHint => 'Write search';

  @override
  String chooseContactsSelected(int count) {
    return 'Selected · $count';
  }

  @override
  String get chooseContactsSelectedContact => 'Selected contact';

  @override
  String get chooseContactsContact => 'Contact';

  @override
  String get chooseContactsSelect => 'Select';

  @override
  String get chooseContactsSelectedAction => 'Selected';

  @override
  String chooseContactsSelectDescription(String name) {
    return 'Select $name';
  }

  @override
  String chooseContactsUnselectDescription(String name) {
    return 'Remove $name from the selection';
  }

  @override
  String get chooseContactsSend => 'Send invitation';

  @override
  String get invitationCodeTitle => 'Invitation code';

  @override
  String get invitationCodeSubtitle =>
      'Share this invitation with your friend.';

  @override
  String get invitationCodeLabel => 'Invitation code';

  @override
  String get invitationCodeCopy => 'Copy invitation';

  @override
  String get invitationCodeCopied => 'Invitation copied';

  @override
  String get invitationCodeShare => 'Send to…';

  @override
  String invitationCodeShareText(String code) {
    return 'Join me on EcoMind! My invitation code is $code.';
  }

  @override
  String invitationCodeDescription(String code) {
    return 'Your invitation code is $code';
  }

  @override
  String get invitationStatusSentTitle => 'Invitation sent';

  @override
  String get invitationStatusTitle => 'Invitation status';

  @override
  String get invitationStatusAwaiting => 'Awaiting response';

  @override
  String get invitationStatusSentBox => 'Invitation sent';

  @override
  String get invitationStatusWaiting => 'Waiting for your friend to respond.';

  @override
  String get invitationStatusExpires =>
      'An unanswered invitation expires in 48 hours.';

  @override
  String get invitationStatusNoResponseSubtitle => 'No response after 48 hours';

  @override
  String get invitationStatusNoResponseTitle => 'No response';

  @override
  String get invitationStatusNoResponseMessage =>
      'You can send a new invitation\nafter the 7-day waiting period.';

  @override
  String get invitationStatusJoinedSubtitle => 'Joined EcoMind';

  @override
  String get invitationStatusFriend => 'Friend';

  @override
  String get invitationStatusJoined => 'Your friend joined!';

  @override
  String get profileShareSubject => 'My EcoMind profile';

  @override
  String profileShareText(String name, String role, int streak, int ecopoints) {
    return '$name · $role on EcoMind\nDay streak: $streak · EcoPoints: $ecopoints';
  }

  @override
  String profileShareCode(String code) {
    return 'Add me as a friend with my invitation code $code.';
  }

  @override
  String get eventName => 'Event name';

  @override
  String get eventLimit => 'Limit';

  @override
  String get eventDescription => 'Description';

  @override
  String get eventDate => 'Date';

  @override
  String get eventTime => 'Time';

  @override
  String get eventAddress => 'Address';

  @override
  String get eventIcon => 'Icon';

  @override
  String get eventLatitude => 'Latitude';

  @override
  String get eventLongitude => 'Longitude';

  @override
  String get eventCreate => 'Create event';

  @override
  String get eventCancel => 'Cancel';

  @override
  String get eventSaving => 'Creating…';

  @override
  String get eventParentRequired => 'Only parents can create events.';

  @override
  String get eventInvalidName => 'Enter a name of 1 to 255 characters.';

  @override
  String get eventInvalidCapacity =>
      'Enter a valid limit of at least 1, including you.';

  @override
  String get eventInvalidSchedule => 'Select a valid date and time.';

  @override
  String get eventInvalidCoordinates =>
      'Select a point on the map or enter valid coordinates.';

  @override
  String get eventMapError =>
      'The map could not load. Check your connection. You can enter coordinates manually.';

  @override
  String get eventImageSelected => 'Selected';

  @override
  String get eventRemoveImage => 'Remove image';

  @override
  String get eventCreated => 'Event created. You are already registered.';

  @override
  String get eventActive => 'Active';

  @override
  String get eventEnded => 'Ended';

  @override
  String get eventChat => 'Chat';

  @override
  String get eventLeave => 'Leave';

  @override
  String get eventDelete => 'Delete';

  @override
  String get eventJoin => 'Join';

  @override
  String get eventFull => 'Full';

  @override
  String get eventJoinIndividual => 'Join individually';

  @override
  String get eventJoinFamily => 'Join as family';

  @override
  String get eventCreator => 'Creator';

  @override
  String get eventJoinedIndividual => 'You joined the community\nevent';

  @override
  String get eventJoinedFamily => 'Your family joined the community\nevent';

  @override
  String get eventContinue => 'Continue';

  @override
  String get eventCancelGroup => 'Cancel family registration';

  @override
  String get eventDeleteConfirm =>
      'Deleting your event removes all registrations and its chat. Continue?';

  @override
  String get eventLeaveConfirm =>
      'Leave this event? Your place will be released.';

  @override
  String get eventCancelGroupConfirm =>
      'Cancel the registration of all remaining family members?';

  @override
  String get eventNoMine => 'You have no event registrations.';

  @override
  String eventParticipants(int count, int total) {
    return 'Participants: $count of $total';
  }

  @override
  String get eventChatUnavailable => 'This chat is no longer available.';

  @override
  String get eventMessage => 'Message';

  @override
  String get eventSend => 'Send';

  @override
  String get communityLocalityLoadFailed =>
      'Your saved locality could not be restored. You can select it again.';

  @override
  String get communityLocalitySaveFailed =>
      'Your locality could not be saved. Try again.';

  @override
  String eventParticipantLimit(int count, int total) {
    return 'Limit: $count/$total participants';
  }

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsNotificationPreferences => 'Notification preferences';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsHelp => 'Help';

  @override
  String get settingsLanguageDescription => 'Choose the language of the app.';

  @override
  String get settingsThemeDescription => 'Choose how EcoMind looks.';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSpanish => 'Español (Latinoamérica)';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsSaveFailed => 'Couldn’t save your preference. Try again.';

  @override
  String get settingsSigningOut => 'Signing out…';

  @override
  String get settingsSignOutFailed =>
      'Your session could not be removed from this device. Please try again.';

  @override
  String get settingsHelpSupport => 'Help & support';

  @override
  String get helpSupportTitle => 'Help & support';

  @override
  String get helpContactTitle => 'Contact support';

  @override
  String get helpContactDetails =>
      'For help with your account or with EcoMind, choose a contact method.';

  @override
  String get supportEmail => 'Email';

  @override
  String get supportPhone => 'Phone';

  @override
  String get supportCopy => 'Copy';

  @override
  String get supportAppUnavailable =>
      'No app is available to open this contact.';

  @override
  String get helpSupportQuestion => 'How can we help you?';

  @override
  String get faqTitle => 'Frequently asked questions';

  @override
  String get faqSubtitle => 'Answers organized by category';

  @override
  String get faqEmpty => 'No frequently asked questions available';

  @override
  String get faqBackToQuestions => 'Back to the questions';

  @override
  String get faqCategoryGettingStarted => 'Getting started';

  @override
  String get faqCategoryEcopointsRanking => 'EcoPoints and ranking';

  @override
  String get faqCategoryGemsStore => 'Gems and store';

  @override
  String get faqCategoryFamilyCommunity => 'Family and community';

  @override
  String get faqWhatIsEcoMindQuestion => 'What is EcoMind?';

  @override
  String get faqWhatIsEcoMindAnswer =>
      'EcoMind turns sustainable habits into quests, learning and rewards to help you take care of the planet.';

  @override
  String get faqCompleteQuestQuestion => 'How do I complete a quest?';

  @override
  String get faqCompleteQuestAnswer =>
      'Go to Quests, select an activity, read its instructions and complete each goal. When you finish, confirm the quest to receive your EcoPoints.';

  @override
  String get faqEarnEcopointsQuestion => 'How do I earn EcoPoints?';

  @override
  String get faqEarnEcopointsAnswer =>
      'You earn EcoPoints by completing quests, learning activities and minigames. Try different activities to keep increasing your score.';

  @override
  String get faqRankingQuestion => 'Who appears in the ranking?';

  @override
  String get faqRankingAnswer =>
      'The ranking shows participants by the chosen scope and period: local, global, friends or families; daily, weekly, monthly or all time.';

  @override
  String get faqGetGemsQuestion => 'How do I get gems?';

  @override
  String get faqGetGemsAnswer =>
      'You can get gems through rewards and the packs available in the store. They are used to buy avatars, cosmetics and boosters.';

  @override
  String get faqCommunityEventQuestion =>
      'How do I take part in a community event?';

  @override
  String get faqCommunityEventAnswer =>
      'Open Community, go to Events, select an available one and press Join. There you can see its details and participants.';

  @override
  String get notificationsChannelName => 'EcoMind notifications';

  @override
  String get notificationsChannelDescription =>
      'Quests, materials, achievements and community activity.';
}
