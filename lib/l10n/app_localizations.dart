import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('es', '419'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EcoMind'**
  String get appTitle;

  /// No description provided for @logoDescription.
  ///
  /// In en, this message translates to:
  /// **'EcoMind logo'**
  String get logoDescription;

  /// No description provided for @navStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get navStore;

  /// No description provided for @navRanking.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get navRanking;

  /// No description provided for @rankingLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get rankingLocal;

  /// No description provided for @rankingGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get rankingGlobal;

  /// No description provided for @rankingFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get rankingFriends;

  /// No description provided for @rankingFamilies.
  ///
  /// In en, this message translates to:
  /// **'Families'**
  String get rankingFamilies;

  /// No description provided for @rankingDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get rankingDaily;

  /// No description provided for @rankingWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get rankingWeekly;

  /// No description provided for @rankingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get rankingMonthly;

  /// No description provided for @rankingAllTime.
  ///
  /// In en, this message translates to:
  /// **'All-time'**
  String get rankingAllTime;

  /// No description provided for @rankingLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading rankings…'**
  String get rankingLoading;

  /// No description provided for @rankingLocked.
  ///
  /// In en, this message translates to:
  /// **'Complete an activity to access the ranking'**
  String get rankingLocked;

  /// No description provided for @rankingLockedDescription.
  ///
  /// In en, this message translates to:
  /// **'You need to have completed an activity in the last seven days.'**
  String get rankingLockedDescription;

  /// No description provided for @rankingSessionRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to view the ranking'**
  String get rankingSessionRequired;

  /// No description provided for @rankingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the ranking'**
  String get rankingLoadFailed;

  /// No description provided for @rankingLoadFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get rankingLoadFailedDescription;

  /// No description provided for @rankingRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get rankingRetry;

  /// No description provided for @rankingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No information available'**
  String get rankingEmpty;

  /// No description provided for @rankingLocalityRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your locality to see the local ranking'**
  String get rankingLocalityRequired;

  /// No description provided for @rankingLocalityDescription.
  ///
  /// In en, this message translates to:
  /// **'Join a local community to compare EcoPoints with nearby members.'**
  String get rankingLocalityDescription;

  /// No description provided for @rankingChooseLocality.
  ///
  /// In en, this message translates to:
  /// **'Open Communities'**
  String get rankingChooseLocality;

  /// No description provided for @rankingYourFamily.
  ///
  /// In en, this message translates to:
  /// **'Your family'**
  String get rankingYourFamily;

  /// No description provided for @rankingYourPosition.
  ///
  /// In en, this message translates to:
  /// **'Your position'**
  String get rankingYourPosition;

  /// No description provided for @rankingPosition.
  ///
  /// In en, this message translates to:
  /// **'#{position} · {points} EcoPoints'**
  String rankingPosition(String position, String points);

  /// No description provided for @rankingNoPosition.
  ///
  /// In en, this message translates to:
  /// **'No position in this period'**
  String get rankingNoPosition;

  /// No description provided for @rankingToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rankingToday;

  /// No description provided for @rankingThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rankingThisWeek;

  /// No description provided for @rankingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get rankingThisMonth;

  /// No description provided for @rankingTopForPeriod.
  ///
  /// In en, this message translates to:
  /// **'Top 20 · {period}'**
  String rankingTopForPeriod(String period);

  /// No description provided for @rankingEcopoints.
  ///
  /// In en, this message translates to:
  /// **'EcoPoints'**
  String get rankingEcopoints;

  /// No description provided for @rankingCurrentName.
  ///
  /// In en, this message translates to:
  /// **'{name} (You)'**
  String rankingCurrentName(String name);

  /// No description provided for @navMainMenu.
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get navMainMenu;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @progressActive.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get progressActive;

  /// No description provided for @progressFamily.
  ///
  /// In en, this message translates to:
  /// **'Family Quest'**
  String get progressFamily;

  /// No description provided for @progressFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get progressFinished;

  /// No description provided for @progressSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get progressSeeMore;

  /// No description provided for @progressViewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get progressViewHistory;

  /// No description provided for @progressHistory.
  ///
  /// In en, this message translates to:
  /// **'Quest history'**
  String get progressHistory;

  /// No description provided for @progressEmptyActive.
  ///
  /// In en, this message translates to:
  /// **'You have no active activities.'**
  String get progressEmptyActive;

  /// No description provided for @progressEmptyFamily.
  ///
  /// In en, this message translates to:
  /// **'Create a family plan to start!'**
  String get progressEmptyFamily;

  /// No description provided for @progressEmptyFinished.
  ///
  /// In en, this message translates to:
  /// **'You haven’t completed any activities yet. Start one!'**
  String get progressEmptyFinished;

  /// No description provided for @progressUnavailableQuest.
  ///
  /// In en, this message translates to:
  /// **'Unavailable quest'**
  String get progressUnavailableQuest;

  /// No description provided for @progressMissingDate.
  ///
  /// In en, this message translates to:
  /// **'Completion date unavailable'**
  String get progressMissingDate;

  /// No description provided for @progressCompletedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed on {date}'**
  String progressCompletedOn(String date);

  /// No description provided for @progressLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t update your progress. Pull down or try again.'**
  String get progressLoadError;

  /// No description provided for @progressCreateFamilyPlan.
  ///
  /// In en, this message translates to:
  /// **'Create family plan'**
  String get progressCreateFamilyPlan;

  /// No description provided for @progressShowCompletions.
  ///
  /// In en, this message translates to:
  /// **'Show other completions'**
  String get progressShowCompletions;

  /// No description provided for @progressHideCompletions.
  ///
  /// In en, this message translates to:
  /// **'Hide other completions'**
  String get progressHideCompletions;

  /// No description provided for @navCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get navCommunity;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @topBarNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get topBarNotifications;

  /// No description provided for @topBarSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get topBarSettings;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'This section will be available soon.'**
  String get comingSoonMessage;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @signInEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get signInEmailLabel;

  /// No description provided for @signInPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signInPasswordLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @signInNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get signInNoAccount;

  /// No description provided for @signInSignUpLink.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signInSignUpLink;

  /// No description provided for @signInVerifyEmailHint.
  ///
  /// In en, this message translates to:
  /// **'If you just signed up, verify your email first.'**
  String get signInVerifyEmailHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signUpNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get signUpNameLabel;

  /// No description provided for @signUpConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get signUpConfirmPasswordLabel;

  /// No description provided for @signUpTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get signUpTermsPrefix;

  /// No description provided for @signUpTermsLink.
  ///
  /// In en, this message translates to:
  /// **'terms & policy'**
  String get signUpTermsLink;

  /// No description provided for @signUpTermsCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms and policy'**
  String get signUpTermsCheckbox;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpButton;

  /// No description provided for @signUpHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get signUpHaveAccount;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & policy'**
  String get termsTitle;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'Version 1.2 · Updated November 12, 2026\n\n1. About EcoMind\nEcoMind is an academic sustainability and learning application developed by the GreenMinds project team as part of a UPC university course. These terms cover account access and the activities, family, community, learning and reward features available in this build. Availability may vary while the project is developed.\n\n2. Accounts and acceptance\nRegister with information you are authorized to use. Read these terms and the privacy information below before selecting the acceptance checkbox. Keep your password, email verification codes and recovery links private. Your email is used to verify registration and recover access. Sign out after using a shared device. Stopping use of the app does not delete your account; see section 7. If you do not agree, do not complete registration or stop using the account.\n\n3. Children and responsible adults\nChildren may participate only with the involvement and any legally required authorization of a parent or guardian. School use should be coordinated by a responsible adult. Linking accounts as a family does not verify that a participant is a legal parent or guardian. Selecting Student or Parent is a profile choice; it does not verify age, guardianship or parental authorization. Do not provide information about another child without the necessary authority.\n\n4. Information used by the app\nRegistration uses a name, email, password and profile role. The server stores a password hash; the app keeps session credentials on the device while you are signed in. Depending on the features you use, the server also keeps profile details, family and friendship relationships, commitments, activity and progress records, points and achievements, community participation, learning preferences and purchase or gem transaction records. Only provide information needed for the activity you choose.\n\n5. Purpose and visibility\nThese records support account access, verification and recovery, the features you request, progress and rewards, and project validation. Your name, avatar, posts, reactions, shared achievements or participation may be visible to other participants through the relevant family, friend or community features. Do not treat community content as private. Do not publish passwords, recovery links, precise home locations, sensitive information or images of other people without permission. Accepting these terms does not authorize unrelated marketing or unrestricted use of personal images.\n\n6. Service providers and payments\nAzure hosts the configured backend and database and processes stored app records. Azure Communication Services Email processes the recipient address and verification or recovery message. Resend may be used if configured in another project environment. Cloudinary processes event images uploaded through the community features. Development versions may record verification codes and recovery tokens in server logs visible to the project team; use test accounts for shared demonstrations. The payment screens in this academic build use a sandbox and have not been validated for real purchases. Do not enter real card or bank account details; use only designated payment test data. Minors must involve their responsible adult. Never send payment details through community posts or support messages.\n\n7. Control of your information\nSigning out removes session credentials from this device; it does not erase the server account or shared records. It does not end sessions on other devices or invalidate access credentials already issued by the server before they expire. Contact the project team if you suspect your account or device is compromised. Uninstalling the app also does not erase backend data. This build does not provide a self-service account deletion or data export screen. You may request access, correction or deletion of your information, or object to a use of your information, through the GreenMinds project contact who provided this academic build, using that private course or project channel. Identify the account email, but never send a password, code or recovery link. Requests require manual handling and appropriate identity verification. App data is used for the stated features and academic validation; no fixed automatic deletion schedule for account records is implemented in this build.\n\n8. Participation, content and safety\nTreat other participants respectfully. Do not harass, impersonate others, manipulate activity results, misuse accounts or attempt unauthorized access. Complete activities honestly and choose actions that are safe and appropriate for your age and surroundings. Respect the authors, sources and licenses of educational materials and content you share. Activities are educational guidance and do not replace professional safety advice or emergency services.\n\n9. Points, rewards and environmental claims\nEcoPoints, gems, streaks, rankings and achievements describe participation within EcoMind. They are not cash, investments or proof of measured environmental savings. Completing an activity does not by itself certify a reduction in water, energy, emissions or waste. Any stated estimate must be interpreted with its source and limitations.\n\n10. Project availability and updates\nEcoMind is an academic project and may contain incomplete features, interruptions or errors. Do not use it as the only record of essential information. Updates to these terms will identify their version and date and can be read from registration or your account. Nothing in these terms removes rights that cannot be waived under applicable law. Contact the GreenMinds team through the private project channel used to receive this build for account, privacy or content concerns.'**
  String get termsBody;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re almost there!'**
  String get verifyEmailSubtitle;

  /// No description provided for @verifyEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent an email to {email}. Please check your inbox and enter the code.'**
  String verifyEmailMessage(String email);

  /// No description provided for @verifyEmailCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirmation code'**
  String get verifyEmailCodeLabel;

  /// No description provided for @verifyEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm email'**
  String get verifyEmailButton;

  /// No description provided for @verifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailCodeResent.
  ///
  /// In en, this message translates to:
  /// **'We sent you a new code.'**
  String get verifyEmailCodeResent;

  /// No description provided for @verifyEmailGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get verifyEmailGoBack;

  /// No description provided for @errorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get errorEmailRequired;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get errorPasswordRequired;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter your name (2 to 120 characters).'**
  String get errorNameInvalid;

  /// No description provided for @errorPasswordPolicy.
  ///
  /// In en, this message translates to:
  /// **'The password must have 8 to 72 characters, with at least one letter and one digit.'**
  String get errorPasswordPolicy;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get errorPasswordMismatch;

  /// No description provided for @errorTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the terms and policy.'**
  String get errorTermsRequired;

  /// No description provided for @errorEmailConflict.
  ///
  /// In en, this message translates to:
  /// **'This email address is already registered.'**
  String get errorEmailConflict;

  /// No description provided for @errorCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get errorCodeFormat;

  /// No description provided for @errorCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The verification code is not valid.'**
  String get errorCodeInvalid;

  /// No description provided for @errorCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'The verification code has expired. Request a new one.'**
  String get errorCodeExpired;

  /// No description provided for @errorCodeAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Request a new code.'**
  String get errorCodeAttempts;

  /// No description provided for @signUpRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get signUpRoleLabel;

  /// No description provided for @errorRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a role.'**
  String get errorRoleRequired;

  /// No description provided for @commitmentTitle.
  ///
  /// In en, this message translates to:
  /// **'My commitment'**
  String get commitmentTitle;

  /// No description provided for @commitmentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Set a personal commitment to keep you going.'**
  String get commitmentEmpty;

  /// No description provided for @commitmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add commitment'**
  String get commitmentAdd;

  /// No description provided for @commitmentAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add commitment'**
  String get commitmentAddTitle;

  /// No description provided for @commitmentEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit commitment'**
  String get commitmentEditTitle;

  /// No description provided for @commitmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What sustainable habit do you want to keep?'**
  String get commitmentSubtitle;

  /// No description provided for @commitmentLabel.
  ///
  /// In en, this message translates to:
  /// **'My commitment'**
  String get commitmentLabel;

  /// No description provided for @commitmentPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write your commitment'**
  String get commitmentPlaceholder;

  /// No description provided for @commitmentSave.
  ///
  /// In en, this message translates to:
  /// **'Save commitment'**
  String get commitmentSave;

  /// No description provided for @commitmentRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commitmentRetry;

  /// No description provided for @commitmentCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commitmentCancel;

  /// No description provided for @commitmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a commitment before saving.'**
  String get commitmentRequired;

  /// No description provided for @commitmentLength.
  ///
  /// In en, this message translates to:
  /// **'Your commitment can have up to {max} characters.'**
  String commitmentLength(int max);

  /// No description provided for @commitmentCounter.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String commitmentCounter(int count, int max);

  /// No description provided for @commitmentCounterDescription.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} characters'**
  String commitmentCounterDescription(int count, int max);

  /// No description provided for @commitmentSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your commitment.'**
  String get commitmentSaveFailed;

  /// No description provided for @commitmentSaveFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Your text is still here. Try again.'**
  String get commitmentSaveFailedHint;

  /// No description provided for @medalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medals and achievements'**
  String get medalsTitle;

  /// No description provided for @medalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no medals yet.'**
  String get medalsEmpty;

  /// No description provided for @achievementViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get achievementViewAll;

  /// No description provided for @achievementViewAllLabel.
  ///
  /// In en, this message translates to:
  /// **'View all medals and achievements'**
  String get achievementViewAllLabel;

  /// No description provided for @achievementDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievement details'**
  String get achievementDetailTitle;

  /// No description provided for @achievementEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get achievementEarned;

  /// No description provided for @achievementPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get achievementPending;

  /// No description provided for @achievementArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get achievementArchived;

  /// No description provided for @achievementEarnedCount.
  ///
  /// In en, this message translates to:
  /// **'Earned · {count}'**
  String achievementEarnedCount(int count);

  /// No description provided for @achievementPendingCount.
  ///
  /// In en, this message translates to:
  /// **'Pending · {count}'**
  String achievementPendingCount(int count);

  /// No description provided for @achievementPendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no pending achievements.'**
  String get achievementPendingEmpty;

  /// No description provided for @achievementLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load achievements. Try again.'**
  String get achievementLoadFailed;

  /// No description provided for @achievementNotFound.
  ///
  /// In en, this message translates to:
  /// **'This achievement is no longer available.'**
  String get achievementNotFound;

  /// No description provided for @achievementSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get achievementSessionExpired;

  /// No description provided for @achievementUntitled.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get achievementUntitled;

  /// No description provided for @achievementRequirement.
  ///
  /// In en, this message translates to:
  /// **'Requirement'**
  String get achievementRequirement;

  /// No description provided for @achievementAwardDate.
  ///
  /// In en, this message translates to:
  /// **'Date earned'**
  String get achievementAwardDate;

  /// No description provided for @achievementQuestTarget.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Complete 1 quest} other{Complete {count} quests}}'**
  String achievementQuestTarget(int count);

  /// No description provided for @achievementStreakTarget.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reach a streak of 1 day} other{Reach a streak of {count} days}}'**
  String achievementStreakTarget(int count);

  /// No description provided for @achievementEcoPointsTarget.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Earn 1 EcoPoint} other{Earn {count} EcoPoints}}'**
  String achievementEcoPointsTarget(int count);

  /// No description provided for @achievementMetricTarget.
  ///
  /// In en, this message translates to:
  /// **'{metric} · Target: {count}'**
  String achievementMetricTarget(String metric, int count);

  /// No description provided for @familyEmptyStudentMessage.
  ///
  /// In en, this message translates to:
  /// **'A parent can create a family and add you as a member.'**
  String get familyEmptyStudentMessage;

  /// No description provided for @preferencesQuests.
  ///
  /// In en, this message translates to:
  /// **'New and daily quests'**
  String get preferencesQuests;

  /// No description provided for @preferencesQuestsDescription.
  ///
  /// In en, this message translates to:
  /// **'New quests available and daily quests'**
  String get preferencesQuestsDescription;

  /// No description provided for @preferencesLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning reminders'**
  String get preferencesLearning;

  /// No description provided for @preferencesLearningDescription.
  ///
  /// In en, this message translates to:
  /// **'Pending materials you haven’t reviewed'**
  String get preferencesLearningDescription;

  /// No description provided for @errorResetOutcomeUnknown.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm the password change. Try signing in with your new password, or retry without changing it.'**
  String get errorResetOutcomeUnknown;

  /// No description provided for @errorConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server. Try again.'**
  String get errorConnection;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @topBarGems.
  ///
  /// In en, this message translates to:
  /// **'{count} gems'**
  String topBarGems(int count);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEdit;

  /// No description provided for @roleParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get roleParent;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get roleStudent;

  /// No description provided for @profileStatStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get profileStatStreak;

  /// No description provided for @profileStatEcopoints.
  ///
  /// In en, this message translates to:
  /// **'EcoPoints'**
  String get profileStatEcopoints;

  /// No description provided for @profileStatGems.
  ///
  /// In en, this message translates to:
  /// **'Gems'**
  String get profileStatGems;

  /// No description provided for @profileStatDescription.
  ///
  /// In en, this message translates to:
  /// **'{value}, {label}'**
  String profileStatDescription(int value, String label);

  /// No description provided for @profileShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get profileShare;

  /// No description provided for @profileFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get profileFavorites;

  /// No description provided for @profileTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTabProfile;

  /// No description provided for @profileTabFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get profileTabFriends;

  /// No description provided for @profileTabFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get profileTabFamily;

  /// No description provided for @profileTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get profileTryAgain;

  /// No description provided for @profileErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your profile'**
  String get profileErrorTitle;

  /// No description provided for @profileErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Your information is currently unavailable.\nTry again to reload it.'**
  String get profileErrorMessage;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editProfileNameLabel;

  /// No description provided for @editProfileNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write name'**
  String get editProfileNamePlaceholder;

  /// No description provided for @editProfileRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get editProfileRoleLabel;

  /// No description provided for @editProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editProfileSave;

  /// No description provided for @editProfileCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get editProfileCancel;

  /// No description provided for @editProfileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get editProfileNameRequired;

  /// No description provided for @editProfileNameLength.
  ///
  /// In en, this message translates to:
  /// **'The name must have 2 to 120 characters.'**
  String get editProfileNameLength;

  /// No description provided for @editProfileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your changes.'**
  String get editProfileSaveFailed;

  /// No description provided for @editProfileSaveFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Your text is still here. Try again.'**
  String get editProfileSaveFailedHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @tabError.
  ///
  /// In en, this message translates to:
  /// **'This information could not be loaded.'**
  String get tabError;

  /// No description provided for @familyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No family yet'**
  String get familyEmptyTitle;

  /// No description provided for @familyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your family to bring everyone together.'**
  String get familyEmptyMessage;

  /// No description provided for @familyCreate.
  ///
  /// In en, this message translates to:
  /// **'Create family'**
  String get familyCreate;

  /// No description provided for @familyManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get familyManage;

  /// No description provided for @familyMembersCount.
  ///
  /// In en, this message translates to:
  /// **'Members · {count}'**
  String familyMembersCount(int count);

  /// No description provided for @familyManagerRole.
  ///
  /// In en, this message translates to:
  /// **'Parent · family manager'**
  String get familyManagerRole;

  /// No description provided for @familyRoleParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get familyRoleParent;

  /// No description provided for @familyRoleChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get familyRoleChild;

  /// No description provided for @familyYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get familyYou;

  /// No description provided for @createFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Create family'**
  String get createFamilyTitle;

  /// No description provided for @familyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Family name'**
  String get familyNameLabel;

  /// No description provided for @familyNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write family name'**
  String get familyNamePlaceholder;

  /// No description provided for @familyCommitmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Family commitment'**
  String get familyCommitmentLabel;

  /// No description provided for @familyCommitmentPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write family commitment'**
  String get familyCommitmentPlaceholder;

  /// No description provided for @familyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a family name.'**
  String get familyNameRequired;

  /// No description provided for @familyCommitmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a family commitment.'**
  String get familyCommitmentRequired;

  /// No description provided for @familyRequiredInfo.
  ///
  /// In en, this message translates to:
  /// **'Complete the required information.'**
  String get familyRequiredInfo;

  /// No description provided for @createFamilySave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get createFamilySave;

  /// No description provided for @errorCreatorNotParent.
  ///
  /// In en, this message translates to:
  /// **'Only a parent account can create a family.'**
  String get errorCreatorNotParent;

  /// No description provided for @errorAlreadyInFamily.
  ///
  /// In en, this message translates to:
  /// **'You already belong to a family.'**
  String get errorAlreadyInFamily;

  /// No description provided for @errorFamilyFull.
  ///
  /// In en, this message translates to:
  /// **'A family can have up to 5 members.'**
  String get errorFamilyFull;

  /// No description provided for @manageFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage family'**
  String get manageFamilyTitle;

  /// No description provided for @manageMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get manageMembersTitle;

  /// No description provided for @manageAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get manageAddMember;

  /// No description provided for @manageEditMember.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get manageEditMember;

  /// No description provided for @manageEditMemberDescription.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String manageEditMemberDescription(String name);

  /// No description provided for @manageNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No other members yet.'**
  String get manageNoMembers;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get inviteTitle;

  /// No description provided for @inviteChooseFriend.
  ///
  /// In en, this message translates to:
  /// **'Choose a friend'**
  String get inviteChooseFriend;

  /// No description provided for @inviteSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your friends'**
  String get inviteSearchHint;

  /// No description provided for @inviteFriendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get inviteFriendSubtitle;

  /// No description provided for @inviteButton.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get inviteButton;

  /// No description provided for @inviteButtonDescription.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to the family'**
  String inviteButtonDescription(String name);

  /// No description provided for @inviteEmpty.
  ///
  /// In en, this message translates to:
  /// **'None of your friends can join right now. Friends who already belong to a family are not shown.'**
  String get inviteEmpty;

  /// No description provided for @inviteAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} was added to the family.'**
  String inviteAdded(String name);

  /// No description provided for @memberTitle.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get memberTitle;

  /// No description provided for @memberRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role in the family'**
  String get memberRoleLabel;

  /// No description provided for @memberRoleHelp.
  ///
  /// In en, this message translates to:
  /// **'This describes their place in the family.\nIt does not change their account role.'**
  String get memberRoleHelp;

  /// No description provided for @removeMemberAction.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMemberAction;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMemberTitle;

  /// No description provided for @removeMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from {family}?\nThey will no longer belong to this family.'**
  String removeMemberMessage(String name, String family);

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Add family member'**
  String get conflictTitle;

  /// No description provided for @conflictHeading.
  ///
  /// In en, this message translates to:
  /// **'Already in a family'**
  String get conflictHeading;

  /// No description provided for @conflictMessage.
  ///
  /// In en, this message translates to:
  /// **'A user can belong to only one active family at a time.'**
  String get conflictMessage;

  /// No description provided for @conflictBack.
  ///
  /// In en, this message translates to:
  /// **'Back to members'**
  String get conflictBack;

  /// No description provided for @weeklyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Family weekly report'**
  String get weeklyReportTitle;

  /// No description provided for @weeklyReportView.
  ///
  /// In en, this message translates to:
  /// **'View report'**
  String get weeklyReportView;

  /// No description provided for @weeklyReportLink.
  ///
  /// In en, this message translates to:
  /// **'Weekly report'**
  String get weeklyReportLink;

  /// No description provided for @weeklyReportThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weeklyReportThisWeek;

  /// No description provided for @weeklyReportProgress.
  ///
  /// In en, this message translates to:
  /// **'Weekly progress'**
  String get weeklyReportProgress;

  /// No description provided for @weeklyReportQuests.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} quests completed'**
  String weeklyReportQuests(int completed, int total);

  /// No description provided for @weeklyReportAchievements.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 achievement earned this week} other{{count} achievements earned this week}}'**
  String weeklyReportAchievements(int count);

  /// No description provided for @weeklyReportNoData.
  ///
  /// In en, this message translates to:
  /// **'There is not enough data to generate a report this week.'**
  String get weeklyReportNoData;

  /// No description provided for @weeklyReportNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Create your family to see its weekly report.'**
  String get weeklyReportNoFamily;

  /// No description provided for @topBarNotificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Notifications, 1 unread} other{Notifications, {count} unread}}'**
  String topBarNotificationsUnread(int count);

  /// No description provided for @topBarNotificationsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Notifications. You are already in Notifications.'**
  String get topBarNotificationsCurrent;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread} other{{count} unread}}'**
  String notificationsUnread(int count);

  /// No description provided for @notificationsAllRead.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get notificationsAllRead;

  /// No description provided for @notificationsMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAll;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'You’ll be notified about family achievements, weekly reports and community events.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your notifications'**
  String get notificationsErrorTitle;

  /// No description provided for @notificationsErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Your notifications are currently unavailable. Try again to reload them.'**
  String get notificationsErrorMessage;

  /// No description provided for @notificationsActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update your notifications. Try again.'**
  String get notificationsActionFailed;

  /// No description provided for @notificationsLabelAchievements.
  ///
  /// In en, this message translates to:
  /// **'ACHIEVEMENTS'**
  String get notificationsLabelAchievements;

  /// No description provided for @notificationsLabelProgress.
  ///
  /// In en, this message translates to:
  /// **'PROGRESS'**
  String get notificationsLabelProgress;

  /// No description provided for @notificationsLabelEvents.
  ///
  /// In en, this message translates to:
  /// **'EVENTS'**
  String get notificationsLabelEvents;

  /// No description provided for @notificationsLabelCommunity.
  ///
  /// In en, this message translates to:
  /// **'COMMUNITY'**
  String get notificationsLabelCommunity;

  /// No description provided for @notificationsLabelQuests.
  ///
  /// In en, this message translates to:
  /// **'QUESTS'**
  String get notificationsLabelQuests;

  /// No description provided for @notificationsLabelLearning.
  ///
  /// In en, this message translates to:
  /// **'LEARNING'**
  String get notificationsLabelLearning;

  /// No description provided for @notificationsTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String notificationsTimeMinutes(int minutes);

  /// No description provided for @notificationsTimeHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String notificationsTimeHours(int hours);

  /// No description provided for @notificationsTimeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsTimeYesterday;

  /// No description provided for @notificationsTimeDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String notificationsTimeDays(int days);

  /// No description provided for @notificationsRowUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread. {category}. {title}. {message}. {time}'**
  String notificationsRowUnread(
    String category,
    String title,
    String message,
    String time,
  );

  /// No description provided for @notificationsRowRead.
  ///
  /// In en, this message translates to:
  /// **'{category}. {title}. {message}. {time}'**
  String notificationsRowRead(
    String category,
    String title,
    String message,
    String time,
  );

  /// No description provided for @preferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get preferencesTitle;

  /// No description provided for @preferencesDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose which notifications you want to receive.'**
  String get preferencesDescription;

  /// No description provided for @preferencesAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements and badges'**
  String get preferencesAchievements;

  /// No description provided for @preferencesAchievementsDescription.
  ///
  /// In en, this message translates to:
  /// **'Family badges and achievements'**
  String get preferencesAchievementsDescription;

  /// No description provided for @preferencesWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly progress summary'**
  String get preferencesWeekly;

  /// No description provided for @preferencesWeeklyDescription.
  ///
  /// In en, this message translates to:
  /// **'Your family weekly report'**
  String get preferencesWeeklyDescription;

  /// No description provided for @preferencesEvents.
  ///
  /// In en, this message translates to:
  /// **'Family community events'**
  String get preferencesEvents;

  /// No description provided for @preferencesEventsDescription.
  ///
  /// In en, this message translates to:
  /// **'Events for families published in your community'**
  String get preferencesEventsDescription;

  /// No description provided for @preferencesActivity.
  ///
  /// In en, this message translates to:
  /// **'Community activity'**
  String get preferencesActivity;

  /// No description provided for @preferencesActivityDescription.
  ///
  /// In en, this message translates to:
  /// **'Reactions, shared achievements and community goals'**
  String get preferencesActivityDescription;

  /// No description provided for @preferencesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your preference. Try again.'**
  String get preferencesSaveFailed;

  /// No description provided for @errorResetTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'This reset link has expired or was already used. Request a new link to reset your password.'**
  String get errorResetTokenInvalid;

  /// No description provided for @errorEmailDelivery.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the email right now. Try again in a few minutes.'**
  String get errorEmailDelivery;

  /// No description provided for @signInForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get signInForgotPassword;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get recoveryTitle;

  /// No description provided for @recoveryMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the email of your parent account and we\'ll send you a link to create a new password.'**
  String get recoveryMessage;

  /// No description provided for @recoveryButton.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get recoveryButton;

  /// No description provided for @recoveryBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get recoveryBackToSignIn;

  /// No description provided for @recoverySentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get recoverySentTitle;

  /// No description provided for @recoverySentMessage.
  ///
  /// In en, this message translates to:
  /// **'If {email} belongs to an EcoMind parent account, you\'ll receive a link to reset your password. Open it on this device. If you don\'t see it, check your spam folder.'**
  String recoverySentMessage(String email);

  /// No description provided for @recoveryResend.
  ///
  /// In en, this message translates to:
  /// **'Send the link again'**
  String get recoveryResend;

  /// No description provided for @recoveryLinkResent.
  ///
  /// In en, this message translates to:
  /// **'If the account exists, we sent a new link.'**
  String get recoveryLinkResent;

  /// No description provided for @recoveryChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get recoveryChangeEmail;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get resetTitle;

  /// No description provided for @resetMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password for your EcoMind account.'**
  String get resetMessage;

  /// No description provided for @resetPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetPasswordLabel;

  /// No description provided for @resetConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get resetConfirmPasswordLabel;

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get resetButton;

  /// No description provided for @resetInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This link isn\'t valid'**
  String get resetInvalidTitle;

  /// No description provided for @resetInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'The link is incomplete or damaged. Request a new link to reset your password.'**
  String get resetInvalidMessage;

  /// No description provided for @resetRequestNewLink.
  ///
  /// In en, this message translates to:
  /// **'Request a new link'**
  String get resetRequestNewLink;

  /// No description provided for @resetSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get resetSuccessTitle;

  /// No description provided for @resetSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed. Sign in with your new password.'**
  String get resetSuccessMessage;

  /// No description provided for @questsWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get questsWelcome;

  /// No description provided for @questsWelcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String questsWelcomeName(String name);

  /// No description provided for @questsPickUp.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off'**
  String get questsPickUp;

  /// No description provided for @questsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue quest'**
  String get questsContinue;

  /// No description provided for @questsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended quests'**
  String get questsRecommended;

  /// No description provided for @questsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get questsSearch;

  /// No description provided for @questsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by title'**
  String get questsSearchHint;

  /// No description provided for @questsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String questsMinutes(int minutes);

  /// No description provided for @questsAge.
  ///
  /// In en, this message translates to:
  /// **'Ages {age}+'**
  String questsAge(int age);

  /// No description provided for @questsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get questsRetry;

  /// No description provided for @questsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no recommendations right now.'**
  String get questsEmpty;

  /// No description provided for @questsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No quests found.'**
  String get questsNoResults;

  /// No description provided for @questsPendingError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your pending quest.'**
  String get questsPendingError;

  /// No description provided for @questsCatalogError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the recommendations.'**
  String get questsCatalogError;

  /// No description provided for @questsResponse.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get questsResponse;

  /// No description provided for @questsMinCharacters.
  ///
  /// In en, this message translates to:
  /// **'Minimum {count} characters'**
  String questsMinCharacters(int count);

  /// No description provided for @questsStart.
  ///
  /// In en, this message translates to:
  /// **'Start quest'**
  String get questsStart;

  /// No description provided for @questsFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish quest'**
  String get questsFinish;

  /// No description provided for @questsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Quest completed'**
  String get questsCompleted;

  /// No description provided for @questsDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'QUEST'**
  String get questsDetailLabel;

  /// No description provided for @questsEnergy.
  ///
  /// In en, this message translates to:
  /// **'energy'**
  String get questsEnergy;

  /// No description provided for @questsWater.
  ///
  /// In en, this message translates to:
  /// **'water'**
  String get questsWater;

  /// No description provided for @questsRecycle.
  ///
  /// In en, this message translates to:
  /// **'recycling'**
  String get questsRecycle;

  /// No description provided for @questsCollaborative.
  ///
  /// In en, this message translates to:
  /// **'collaborative'**
  String get questsCollaborative;

  /// No description provided for @questsRewardPoints.
  ///
  /// In en, this message translates to:
  /// **'{count} EcoPoints'**
  String questsRewardPoints(int count);

  /// No description provided for @questsRewardGems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 gem} other{{count} gems}}'**
  String questsRewardGems(int count);

  /// No description provided for @questsPercentCompleted.
  ///
  /// In en, this message translates to:
  /// **'{percent}% completed'**
  String questsPercentCompleted(int percent);

  /// No description provided for @questsAnswerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {minimum} characters minimum'**
  String questsAnswerCount(int count, int minimum);

  /// No description provided for @questsAnswerSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get questsAnswerSaved;

  /// No description provided for @questsViewSaved.
  ///
  /// In en, this message translates to:
  /// **'View saved answers'**
  String get questsViewSaved;

  /// No description provided for @questsRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart quest'**
  String get questsRestart;

  /// No description provided for @questsActivitiesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'These activities are unavailable here.'**
  String get questsActivitiesUnavailable;

  /// No description provided for @questsStarting.
  ///
  /// In en, this message translates to:
  /// **'Ready... set...\nQuest started!'**
  String get questsStarting;

  /// No description provided for @questsCelebration.
  ///
  /// In en, this message translates to:
  /// **'Quest completed!\nGood job!'**
  String get questsCelebration;

  /// No description provided for @questsNice.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get questsNice;

  /// No description provided for @questsDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily quest'**
  String get questsDaily;

  /// No description provided for @questsPending.
  ///
  /// In en, this message translates to:
  /// **'Quest in progress'**
  String get questsPending;

  /// No description provided for @questsFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get questsFilters;

  /// No description provided for @questsFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get questsFilterCategory;

  /// No description provided for @questsFilterType.
  ///
  /// In en, this message translates to:
  /// **'Quest type'**
  String get questsFilterType;

  /// No description provided for @questsFilterAge.
  ///
  /// In en, this message translates to:
  /// **'Recommended age'**
  String get questsFilterAge;

  /// No description provided for @questsFilterTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get questsFilterTime;

  /// No description provided for @questsFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get questsFilterApply;

  /// No description provided for @questsFilterMinigame.
  ///
  /// In en, this message translates to:
  /// **'Minigame'**
  String get questsFilterMinigame;

  /// No description provided for @questsFilterActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get questsFilterActivities;

  /// No description provided for @questsFilterAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Ages {range}'**
  String questsFilterAgeRange(String range);

  /// No description provided for @questsFilterUpTo15.
  ///
  /// In en, this message translates to:
  /// **'Up to 15 min'**
  String get questsFilterUpTo15;

  /// No description provided for @questsFilterOver60.
  ///
  /// In en, this message translates to:
  /// **'More than 60 min'**
  String get questsFilterOver60;

  /// No description provided for @communityFormTitle.
  ///
  /// In en, this message translates to:
  /// **'New Community'**
  String get communityFormTitle;

  /// No description provided for @communityFormName.
  ///
  /// In en, this message translates to:
  /// **'Community name'**
  String get communityFormName;

  /// No description provided for @communityFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get communityFormDescription;

  /// No description provided for @communityFormTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get communityFormTopic;

  /// No description provided for @communityFormLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get communityFormLimit;

  /// No description provided for @communityFormIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get communityFormIcon;

  /// No description provided for @communityFormIconHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. JPG or PNG, up to 5 MiB.'**
  String get communityFormIconHint;

  /// No description provided for @communityFormChooseIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose icon'**
  String get communityFormChooseIcon;

  /// No description provided for @communityFormRemoveIcon.
  ///
  /// In en, this message translates to:
  /// **'Remove icon'**
  String get communityFormRemoveIcon;

  /// No description provided for @communityFormImageError.
  ///
  /// In en, this message translates to:
  /// **'The image could not be displayed.'**
  String get communityFormImageError;

  /// No description provided for @communityFormParentOnly.
  ///
  /// In en, this message translates to:
  /// **'Only users with the parent role can create communities.'**
  String get communityFormParentOnly;

  /// No description provided for @communityFormSaving.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get communityFormSaving;

  /// No description provided for @communityFormCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get communityFormCancel;

  /// No description provided for @communityDirectoryLocality.
  ///
  /// In en, this message translates to:
  /// **'Locality: {locality}'**
  String communityDirectoryLocality(String locality);

  /// No description provided for @communityChangeLocality.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get communityChangeLocality;

  /// No description provided for @communityDetectLocation.
  ///
  /// In en, this message translates to:
  /// **'Detect location'**
  String get communityDetectLocation;

  /// No description provided for @communityLocationPrecisionRequired.
  ///
  /// In en, this message translates to:
  /// **'No location was received with approximate access. Enable precise location in app settings and try again, or enter your locality manually.'**
  String get communityLocationPrecisionRequired;

  /// No description provided for @communityDetectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Detecting locality...'**
  String get communityDetectingLocation;

  /// No description provided for @communityLocationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. Try again or enter your locality manually.'**
  String get communityLocationPermissionDenied;

  /// No description provided for @communityLocationPermissionPermanent.
  ///
  /// In en, this message translates to:
  /// **'Enable location permission in app settings, then try again. You can also enter your locality manually.'**
  String get communityLocationPermissionPermanent;

  /// No description provided for @communityLocationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services, then try again, or enter your locality manually.'**
  String get communityLocationDisabled;

  /// No description provided for @communityLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not obtain your location. Try again or enter your locality manually.'**
  String get communityLocationUnavailable;

  /// No description provided for @communityGeocodingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not identify your locality. Try again or enter it manually.'**
  String get communityGeocodingUnavailable;

  /// No description provided for @communityLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get communityLocationSettings;

  /// No description provided for @communityLocationSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not open settings. Open your device settings manually.'**
  String get communityLocationSettingsError;

  /// No description provided for @communityJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get communityJoin;

  /// No description provided for @communityNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get communityNoDescription;

  /// No description provided for @communityJoinLocality.
  ///
  /// In en, this message translates to:
  /// **'Locality'**
  String get communityJoinLocality;

  /// No description provided for @communityJoinCreator.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get communityJoinCreator;

  /// No description provided for @communityCreatorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get communityCreatorUnavailable;

  /// No description provided for @communityCreatorRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry creator lookup'**
  String get communityCreatorRetry;

  /// No description provided for @communityEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get communityEnter;

  /// No description provided for @communityDirectoryCommunities.
  ///
  /// In en, this message translates to:
  /// **'Communities'**
  String get communityDirectoryCommunities;

  /// No description provided for @communityDirectoryDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get communityDirectoryDiscover;

  /// No description provided for @communityDirectoryLocalEmpty.
  ///
  /// In en, this message translates to:
  /// **'No communities found. Try another search or change the locality.'**
  String get communityDirectoryLocalEmpty;

  /// No description provided for @communityDirectoryTopicEmpty.
  ///
  /// In en, this message translates to:
  /// **'No communities found in this view.'**
  String get communityDirectoryTopicEmpty;

  /// No description provided for @communityLocal.
  ///
  /// In en, this message translates to:
  /// **'Local Community'**
  String get communityLocal;

  /// No description provided for @communityMore.
  ///
  /// In en, this message translates to:
  /// **'More Communities'**
  String get communityMore;

  /// No description provided for @communityAwards.
  ///
  /// In en, this message translates to:
  /// **'Awards'**
  String get communityAwards;

  /// No description provided for @communityEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get communityEvents;

  /// No description provided for @communityNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get communityNews;

  /// No description provided for @communitySearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get communitySearch;

  /// No description provided for @communityCreate.
  ///
  /// In en, this message translates to:
  /// **'+ Create'**
  String get communityCreate;

  /// No description provided for @communityMyEvents.
  ///
  /// In en, this message translates to:
  /// **'My Events'**
  String get communityMyEvents;

  /// No description provided for @communityNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events to show.'**
  String get communityNoEvents;

  /// No description provided for @goalFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Goal: Complete {target} {topic} Quests'**
  String goalFlowTitle(int target, String topic);

  /// No description provided for @goalFlowLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading community goal...'**
  String get goalFlowLoading;

  /// No description provided for @goalFlowProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get goalFlowProgress;

  /// No description provided for @goalFlowCount.
  ///
  /// In en, this message translates to:
  /// **'{progress} out of {target}'**
  String goalFlowCount(int progress, int target);

  /// No description provided for @goalFlowParticipants.
  ///
  /// In en, this message translates to:
  /// **'{count} participants'**
  String goalFlowParticipants(int count);

  /// No description provided for @goalFlowExpand.
  ///
  /// In en, this message translates to:
  /// **'Show goal details'**
  String get goalFlowExpand;

  /// No description provided for @goalFlowCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide goal details'**
  String get goalFlowCollapse;

  /// No description provided for @goalFlowCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get goalFlowCreate;

  /// No description provided for @goalFlowJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get goalFlowJoin;

  /// No description provided for @goalFlowJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined this goal'**
  String get goalFlowJoined;

  /// No description provided for @goalFlowOtherActive.
  ///
  /// In en, this message translates to:
  /// **'You already participate in another active goal.'**
  String get goalFlowOtherActive;

  /// No description provided for @goalFlowRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get goalFlowRefresh;

  /// No description provided for @goalFlowCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create community goal'**
  String get goalFlowCreateTitle;

  /// No description provided for @goalFlowChooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get goalFlowChooseTopic;

  /// No description provided for @goalFlowTargetPreview.
  ///
  /// In en, this message translates to:
  /// **'{members} members × 10 = {target} Quests. The final target is calculated when the goal is created.'**
  String goalFlowTargetPreview(int members, int target);

  /// No description provided for @goalFlowAutoJoin.
  ///
  /// In en, this message translates to:
  /// **'You will join automatically. The target stays fixed after creation.'**
  String get goalFlowAutoJoin;

  /// No description provided for @goalFlowError.
  ///
  /// In en, this message translates to:
  /// **'Could not update the goal. Refresh to check its current state.'**
  String get goalFlowError;

  /// No description provided for @goalFlowWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get goalFlowWater;

  /// No description provided for @goalFlowEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get goalFlowEnergy;

  /// No description provided for @goalFlowRecycle.
  ///
  /// In en, this message translates to:
  /// **'Recycling'**
  String get goalFlowRecycle;

  /// No description provided for @goalFlowCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get goalFlowCancel;

  /// No description provided for @communityNoGoal.
  ///
  /// In en, this message translates to:
  /// **'No active community goal.'**
  String get communityNoGoal;

  /// No description provided for @communityNoAwards.
  ///
  /// In en, this message translates to:
  /// **'No community awards to show.'**
  String get communityNoAwards;

  /// No description provided for @communityNoNews.
  ///
  /// In en, this message translates to:
  /// **'No news to show.'**
  String get communityNoNews;

  /// No description provided for @communityGoalHint.
  ///
  /// In en, this message translates to:
  /// **'When a community goal is available, it will appear here.'**
  String get communityGoalHint;

  /// No description provided for @communityGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress: {progress} / {target}'**
  String communityGoalProgress(int progress, int target);

  /// No description provided for @communityOptions.
  ///
  /// In en, this message translates to:
  /// **'Community options'**
  String get communityOptions;

  /// No description provided for @communityViewLocal.
  ///
  /// In en, this message translates to:
  /// **'View local communities'**
  String get communityViewLocal;

  /// No description provided for @communityLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave community'**
  String get communityLeaveTitle;

  /// No description provided for @communityLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get communityLeaveConfirm;

  /// No description provided for @communityLeaveConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Leave {name}? Your participation in community goals and event registrations, including family registrations you made, will be cancelled. Events you created and their chats will be deleted.'**
  String communityLeaveConfirmation(String name);

  /// No description provided for @communityBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to communities'**
  String get communityBackToList;

  /// No description provided for @communityViewTopics.
  ///
  /// In en, this message translates to:
  /// **'View topic communities'**
  String get communityViewTopics;

  /// No description provided for @communityFiltersPending.
  ///
  /// In en, this message translates to:
  /// **'Event filters are not available yet.'**
  String get communityFiltersPending;

  /// No description provided for @communitySystemAuthor.
  ///
  /// In en, this message translates to:
  /// **'EcoMind'**
  String get communitySystemAuthor;

  /// No description provided for @communityChooseReaction.
  ///
  /// In en, this message translates to:
  /// **'Choose your reaction'**
  String get communityChooseReaction;

  /// No description provided for @communityReactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get communityReactionsTitle;

  /// No description provided for @communityYourReaction.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get communityYourReaction;

  /// No description provided for @communityRemoveReaction.
  ///
  /// In en, this message translates to:
  /// **'Remove my reaction'**
  String get communityRemoveReaction;

  /// No description provided for @communityReactionsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get communityReactionsRetry;

  /// No description provided for @communityReactionsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get communityReactionsClose;

  /// No description provided for @communityReactionsError.
  ///
  /// In en, this message translates to:
  /// **'Could not synchronize reactions. Reload to check their current state.'**
  String get communityReactionsError;

  /// No description provided for @communityReactionLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get communityReactionLike;

  /// No description provided for @communityReactionLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get communityReactionLove;

  /// No description provided for @communityReactionFunny.
  ///
  /// In en, this message translates to:
  /// **'Funny'**
  String get communityReactionFunny;

  /// No description provided for @communityReactionSurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise'**
  String get communityReactionSurprise;

  /// No description provided for @communityReactionSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get communityReactionSad;

  /// No description provided for @communityReactionAngry.
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get communityReactionAngry;

  /// No description provided for @communityMemberAuthor.
  ///
  /// In en, this message translates to:
  /// **'Community member'**
  String get communityMemberAuthor;

  /// No description provided for @communityReactions.
  ///
  /// In en, this message translates to:
  /// **'{count} reactions'**
  String communityReactions(int count);

  /// No description provided for @topBarStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak: {count} days'**
  String topBarStreak(int count);

  /// No description provided for @partyInvitations.
  ///
  /// In en, this message translates to:
  /// **'Quest invitations'**
  String get partyInvitations;

  /// No description provided for @partyEmptyInvitations.
  ///
  /// In en, this message translates to:
  /// **'You have no pending invitations.'**
  String get partyEmptyInvitations;

  /// No description provided for @partyParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get partyParticipants;

  /// No description provided for @partyInviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get partyInviteFriends;

  /// No description provided for @partyAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get partyAccept;

  /// No description provided for @partyDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get partyDecline;

  /// No description provided for @partyInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get partyInvite;

  /// No description provided for @partyInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get partyInvited;

  /// No description provided for @partyJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get partyJoined;

  /// No description provided for @partyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get partyUnavailable;

  /// No description provided for @partyNoFriends.
  ///
  /// In en, this message translates to:
  /// **'You have no friends available to invite.'**
  String get partyNoFriends;

  /// No description provided for @partySearch.
  ///
  /// In en, this message translates to:
  /// **'Search friends'**
  String get partySearch;

  /// No description provided for @partyNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No friends found.'**
  String get partyNoMatches;

  /// No description provided for @partyStart.
  ///
  /// In en, this message translates to:
  /// **'Start quest'**
  String get partyStart;

  /// No description provided for @partyLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave session'**
  String get partyLeave;

  /// No description provided for @partyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get partyRemove;

  /// No description provided for @partyCancelSession.
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get partyCancelSession;

  /// No description provided for @partyOwner.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get partyOwner;

  /// No description provided for @partyPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get partyPending;

  /// No description provided for @partyAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get partyAccepted;

  /// No description provided for @partyUser.
  ///
  /// In en, this message translates to:
  /// **'User {id}'**
  String partyUser(int id);

  /// No description provided for @partyError.
  ///
  /// In en, this message translates to:
  /// **'Could not update the session. Try again.'**
  String get partyError;

  /// No description provided for @partyWaiting.
  ///
  /// In en, this message translates to:
  /// **'The organizer must start the session.'**
  String get partyWaiting;

  /// No description provided for @partyAcceptBlocked.
  ///
  /// In en, this message translates to:
  /// **'You already have an active session or quest. You cannot accept another invitation for this quest.'**
  String get partyAcceptBlocked;

  /// No description provided for @partyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you want to continue?'**
  String get partyConfirmTitle;

  /// No description provided for @partyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get partyConfirm;

  /// No description provided for @partyDismiss.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get partyDismiss;

  /// No description provided for @partyLeaveWarning.
  ///
  /// In en, this message translates to:
  /// **'You will leave the collaborative session.'**
  String get partyLeaveWarning;

  /// No description provided for @partyRemoveWarning.
  ///
  /// In en, this message translates to:
  /// **'This participant will be removed from the session.'**
  String get partyRemoveWarning;

  /// No description provided for @partyCancelWarning.
  ///
  /// In en, this message translates to:
  /// **'The session will be canceled for all participants.'**
  String get partyCancelWarning;

  /// No description provided for @partyStartWarning.
  ///
  /// In en, this message translates to:
  /// **'Starting will close pending invitations.'**
  String get partyStartWarning;

  /// No description provided for @partyReceivedWarning.
  ///
  /// In en, this message translates to:
  /// **'Your pending invitations for this quest will become unavailable.'**
  String get partyReceivedWarning;

  /// No description provided for @questsSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get questsSessionExpired;

  /// No description provided for @familyPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Family plans'**
  String get familyPlansTitle;

  /// No description provided for @familyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Family plan #{id}'**
  String familyPlanTitle(int id);

  /// No description provided for @familyPlanCreate.
  ///
  /// In en, this message translates to:
  /// **'Create plan'**
  String get familyPlanCreate;

  /// No description provided for @familyPlanLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get familyPlanLoad;

  /// No description provided for @familyPlanSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get familyPlanSave;

  /// No description provided for @familyPlanActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate plan'**
  String get familyPlanActivate;

  /// No description provided for @familyPlanComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete plan'**
  String get familyPlanComplete;

  /// No description provided for @familyPlanEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get familyPlanEdit;

  /// No description provided for @familyPlanDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete plan'**
  String get familyPlanDelete;

  /// No description provided for @familyPlanCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel plan'**
  String get familyPlanCancel;

  /// No description provided for @familyPlanAddTab.
  ///
  /// In en, this message translates to:
  /// **'Add quests'**
  String get familyPlanAddTab;

  /// No description provided for @familyPlanManageTab.
  ///
  /// In en, this message translates to:
  /// **'Manage plan'**
  String get familyPlanManageTab;

  /// No description provided for @familyPlanAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get familyPlanAdd;

  /// No description provided for @familyPlanAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get familyPlanAdded;

  /// No description provided for @familyPlanRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get familyPlanRemove;

  /// No description provided for @familyPlanMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move quest up'**
  String get familyPlanMoveUp;

  /// No description provided for @familyPlanMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move quest down'**
  String get familyPlanMoveDown;

  /// No description provided for @familyPlanSelection.
  ///
  /// In en, this message translates to:
  /// **'Selected quests: {count}'**
  String familyPlanSelection(int count);

  /// No description provided for @familyPlanEmptySelection.
  ///
  /// In en, this message translates to:
  /// **'Add at least one quest to activate the plan.'**
  String get familyPlanEmptySelection;

  /// No description provided for @familyPlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no family plans yet.'**
  String get familyPlanEmpty;

  /// No description provided for @familyPlanNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Join or create a family from the Family tab to access its plans.'**
  String get familyPlanNoFamily;

  /// No description provided for @familyPlanParentOnly.
  ///
  /// In en, this message translates to:
  /// **'Only a family parent can create plans.'**
  String get familyPlanParentOnly;

  /// No description provided for @familyPlanOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the plan owner can make changes.'**
  String get familyPlanOwnerOnly;

  /// No description provided for @familyPlanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This quest is no longer available.'**
  String get familyPlanUnavailable;

  /// No description provided for @familyPlanInactive.
  ///
  /// In en, this message translates to:
  /// **'This plan is no longer active. You can view its progress.'**
  String get familyPlanInactive;

  /// No description provided for @familyPlanSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved.'**
  String get familyPlanSaved;

  /// No description provided for @familyPlanDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get familyPlanDraft;

  /// No description provided for @familyPlanActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get familyPlanActive;

  /// No description provided for @familyPlanCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get familyPlanCompleted;

  /// No description provided for @familyPlanCancelled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get familyPlanCancelled;

  /// No description provided for @familyPlanDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This draft and its quest selection will be deleted.'**
  String get familyPlanDeleteWarning;

  /// No description provided for @familyPlanCancelWarning.
  ///
  /// In en, this message translates to:
  /// **'The active plan will be canceled for the whole family. Recorded progress will be preserved.'**
  String get familyPlanCancelWarning;

  /// No description provided for @familyPlanCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan completed!'**
  String get familyPlanCompletedTitle;

  /// No description provided for @familyPlanCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your family has completed all the quests in this plan.'**
  String get familyPlanCompletedMessage;

  /// No description provided for @familyPlanReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to plan'**
  String get familyPlanReturn;

  /// No description provided for @familyPlanViewActivities.
  ///
  /// In en, this message translates to:
  /// **'View activities'**
  String get familyPlanViewActivities;

  /// No description provided for @familyPlanProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} quests completed'**
  String familyPlanProgress(int completed, int total);

  /// No description provided for @familyPlanSearch.
  ///
  /// In en, this message translates to:
  /// **'Search family quests'**
  String get familyPlanSearch;

  /// No description provided for @familyPlanNoResults.
  ///
  /// In en, this message translates to:
  /// **'No family quests found.'**
  String get familyPlanNoResults;

  /// No description provided for @familyPlanError.
  ///
  /// In en, this message translates to:
  /// **'Could not load or update the plan. Swipe to try again.'**
  String get familyPlanError;

  /// No description provided for @familyPlanList.
  ///
  /// In en, this message translates to:
  /// **'My family plans'**
  String get familyPlanList;

  /// No description provided for @familyPlanViewQuest.
  ///
  /// In en, this message translates to:
  /// **'View Quest'**
  String get familyPlanViewQuest;

  /// No description provided for @familyPlanQuestCount.
  ///
  /// In en, this message translates to:
  /// **'{count} planned quests'**
  String familyPlanQuestCount(int count);

  /// No description provided for @familyPlanStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get familyPlanStart;

  /// No description provided for @familyPlanLoadTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved family plans'**
  String get familyPlanLoadTitle;

  /// No description provided for @familyPlanNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get familyPlanNo;

  /// No description provided for @familyPlanYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get familyPlanYes;

  /// No description provided for @familyPlanView.
  ///
  /// In en, this message translates to:
  /// **'View family plan'**
  String get familyPlanView;

  /// No description provided for @familyPlanContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue plan'**
  String get familyPlanContinue;

  /// No description provided for @familyPlanStarted.
  ///
  /// In en, this message translates to:
  /// **'Family quest started!'**
  String get familyPlanStarted;

  /// No description provided for @minigameTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect waste'**
  String get minigameTitle;

  /// No description provided for @minigamePlay.
  ///
  /// In en, this message translates to:
  /// **'Start Minigame'**
  String get minigamePlay;

  /// No description provided for @minigameReplay.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get minigameReplay;

  /// No description provided for @minigameInstructions.
  ///
  /// In en, this message translates to:
  /// **'Tap the waste as it appears. Target score: {minScore}.'**
  String minigameInstructions(int minScore);

  /// No description provided for @minigameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This minigame is currently unavailable.'**
  String get minigameUnavailable;

  /// No description provided for @minigameTime.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s remaining'**
  String minigameTime(int seconds);

  /// No description provided for @minigameScore.
  ///
  /// In en, this message translates to:
  /// **'Game score: {score}'**
  String minigameScore(int score);

  /// No description provided for @minigameBottle.
  ///
  /// In en, this message translates to:
  /// **'Collect bottle'**
  String get minigameBottle;

  /// No description provided for @minigameCan.
  ///
  /// In en, this message translates to:
  /// **'Collect can'**
  String get minigameCan;

  /// No description provided for @minigamePaper.
  ///
  /// In en, this message translates to:
  /// **'Collect newspaper'**
  String get minigamePaper;

  /// No description provided for @minigameResult.
  ///
  /// In en, this message translates to:
  /// **'Round result'**
  String get minigameResult;

  /// No description provided for @minigameZeroReward.
  ///
  /// In en, this message translates to:
  /// **'Try other minigames to keep earning ecopoints.'**
  String get minigameZeroReward;

  /// No description provided for @minigameUnsuccessful.
  ///
  /// In en, this message translates to:
  /// **'You missed the target score. No reward was awarded for this round.'**
  String get minigameUnsuccessful;

  /// No description provided for @minigameRewardPending.
  ///
  /// In en, this message translates to:
  /// **'Your score was recorded. The ecopoints are awaiting confirmation.'**
  String get minigameRewardPending;

  /// No description provided for @minigameCheckReward.
  ///
  /// In en, this message translates to:
  /// **'Check reward again'**
  String get minigameCheckReward;

  /// No description provided for @minigameStartError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start the round.'**
  String get minigameStartError;

  /// No description provided for @minigameActiveAttempt.
  ///
  /// In en, this message translates to:
  /// **'You already have an active round. Open that challenge to play or cancel it.'**
  String get minigameActiveAttempt;

  /// No description provided for @minigameFinishError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t confirm the round result.'**
  String get minigameFinishError;

  /// No description provided for @minigameCancelError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t cancel the round.'**
  String get minigameCancelError;

  /// No description provided for @minigameSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again.'**
  String get minigameSessionExpired;

  /// No description provided for @minigameConfirmedReward.
  ///
  /// In en, this message translates to:
  /// **'+{count} ecoPoints'**
  String minigameConfirmedReward(int count);

  /// No description provided for @questsOfflineRejected.
  ///
  /// In en, this message translates to:
  /// **'The server could not accept these changes. Your saved answers remain on this device.'**
  String get questsOfflineRejected;

  /// No description provided for @questsOfflinePending.
  ///
  /// In en, this message translates to:
  /// **'Completion pending sync. Rewards will be available after server confirmation.'**
  String get questsOfflinePending;

  /// No description provided for @questsOfflineEdited.
  ///
  /// In en, this message translates to:
  /// **'Changes saved on this device. They will sync when a connection is available.'**
  String get questsOfflineEdited;

  /// No description provided for @gamificationProgressLink.
  ///
  /// In en, this message translates to:
  /// **'Gamification progress'**
  String get gamificationProgressLink;

  /// No description provided for @gamificationRewardLink.
  ///
  /// In en, this message translates to:
  /// **'Reward history'**
  String get gamificationRewardLink;

  /// No description provided for @gamificationGroupsLink.
  ///
  /// In en, this message translates to:
  /// **'Group achievements'**
  String get gamificationGroupsLink;

  /// No description provided for @shareAchievement.
  ///
  /// In en, this message translates to:
  /// **'Share achievement'**
  String get shareAchievement;

  /// No description provided for @confirmAchievementShare.
  ///
  /// In en, this message translates to:
  /// **'Share this achievement?'**
  String get confirmAchievementShare;

  /// No description provided for @confirmAchievementShareBody.
  ///
  /// In en, this message translates to:
  /// **'Members of the selected community will be able to see it.'**
  String get confirmAchievementShareBody;

  /// No description provided for @achievementSharePublished.
  ///
  /// In en, this message translates to:
  /// **'Achievement published'**
  String get achievementSharePublished;

  /// No description provided for @achievementSharePending.
  ///
  /// In en, this message translates to:
  /// **'Publication pending'**
  String get achievementSharePending;

  /// No description provided for @achievementSharePendingBody.
  ///
  /// In en, this message translates to:
  /// **'We received your request. Refresh for the latest status.'**
  String get achievementSharePendingBody;

  /// No description provided for @refreshAchievementShare.
  ///
  /// In en, this message translates to:
  /// **'Check publication status'**
  String get refreshAchievementShare;

  /// No description provided for @achievementShareNoCommunities.
  ///
  /// In en, this message translates to:
  /// **'Join a community to share your achievement.'**
  String get achievementShareNoCommunities;

  /// No description provided for @achievementShareSelectCommunity.
  ///
  /// In en, this message translates to:
  /// **'Choose a community'**
  String get achievementShareSelectCommunity;

  /// No description provided for @previousAchievementDestination.
  ///
  /// In en, this message translates to:
  /// **'Retrying uses the community selected for the original request.'**
  String get previousAchievementDestination;

  /// No description provided for @gamificationNextWeeklyBonus.
  ///
  /// In en, this message translates to:
  /// **'Next weekly streak bonus'**
  String get gamificationNextWeeklyBonus;

  /// No description provided for @gamificationWeeklyBonusProgress.
  ///
  /// In en, this message translates to:
  /// **'Reach a {goal}-day streak. {remaining, plural, =1{1 more active day} other{{remaining} more active days}}.'**
  String gamificationWeeklyBonusProgress(int goal, int remaining);

  /// No description provided for @gamificationWeeklyBonusAmount.
  ///
  /// In en, this message translates to:
  /// **'+{points} EcoPoints'**
  String gamificationWeeklyBonusAmount(int points);

  /// No description provided for @gamificationWeeklyBonusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting streak update'**
  String get gamificationWeeklyBonusPending;

  /// No description provided for @friendsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend} other{{count} friends}}'**
  String friendsCount(int count);

  /// No description provided for @friendsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No friends yet'**
  String get friendsEmptyTitle;

  /// No description provided for @friendsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Find a friend or send an invitation.'**
  String get friendsEmptyMessage;

  /// No description provided for @findFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find friends'**
  String get findFriendsTitle;

  /// No description provided for @findFriendsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get findFriendsSearchLabel;

  /// No description provided for @findFriendsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get findFriendsSearchHint;

  /// No description provided for @findFriendsFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get findFriendsFriends;

  /// No description provided for @findFriendsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get findFriendsSent;

  /// No description provided for @findFriendsReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get findFriendsReply;

  /// No description provided for @findFriendsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get findFriendsAdd;

  /// No description provided for @findFriendsReplyDescription.
  ///
  /// In en, this message translates to:
  /// **'Reply to the request of {name}'**
  String findFriendsReplyDescription(String name);

  /// No description provided for @findFriendsAddDescription.
  ///
  /// In en, this message translates to:
  /// **'Send a friend request to {name}'**
  String findFriendsAddDescription(String name);

  /// No description provided for @findFriendsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get findFriendsEmptyTitle;

  /// No description provided for @findFriendsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another name.'**
  String get findFriendsEmptyMessage;

  /// No description provided for @friendRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friend requests'**
  String get friendRequestsTitle;

  /// No description provided for @friendRequestsRowDescription.
  ///
  /// In en, this message translates to:
  /// **'Friend requests, {count} pending'**
  String friendRequestsRowDescription(int count);

  /// No description provided for @friendRequestsReceived.
  ///
  /// In en, this message translates to:
  /// **'Received · {count}'**
  String friendRequestsReceived(int count);

  /// No description provided for @friendRequestsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent · {count}'**
  String friendRequestsSent(int count);

  /// No description provided for @friendRequestsReceivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No new requests.'**
  String get friendRequestsReceivedEmpty;

  /// No description provided for @friendRequestsSentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending invitations.'**
  String get friendRequestsSentEmpty;

  /// No description provided for @friendRequestsAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get friendRequestsAccept;

  /// No description provided for @friendRequestsDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get friendRequestsDecline;

  /// No description provided for @friendRequestsAcceptDescription.
  ///
  /// In en, this message translates to:
  /// **'Accept the request of {name}'**
  String friendRequestsAcceptDescription(String name);

  /// No description provided for @friendRequestsDeclineDescription.
  ///
  /// In en, this message translates to:
  /// **'Decline the request of {name}'**
  String friendRequestsDeclineDescription(String name);

  /// No description provided for @friendRequestsStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get friendRequestsStatusPending;

  /// No description provided for @friendRequestsStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get friendRequestsStatusDeclined;

  /// No description provided for @friendRequestsDeclinedNotice.
  ///
  /// In en, this message translates to:
  /// **'This request was declined.'**
  String get friendRequestsDeclinedNotice;

  /// No description provided for @friendRequestsRetryNotice.
  ///
  /// In en, this message translates to:
  /// **'A new invitation is available after 7 days.'**
  String get friendRequestsRetryNotice;

  /// No description provided for @friendErrorAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'There is already a friend request between you and this user.'**
  String get friendErrorAlreadyExists;

  /// No description provided for @friendErrorAlreadyAnswered.
  ///
  /// In en, this message translates to:
  /// **'This request was already answered.'**
  String get friendErrorAlreadyAnswered;

  /// No description provided for @friendErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t complete the request. Try again.'**
  String get friendErrorFailed;

  /// No description provided for @friendErrorUnansweredRecently.
  ///
  /// In en, this message translates to:
  /// **'Your last request was not answered. You can send a new one 7 days after it expired.'**
  String get friendErrorUnansweredRecently;

  /// No description provided for @friendErrorExpired.
  ///
  /// In en, this message translates to:
  /// **'This request expired because it was not answered within 48 hours.'**
  String get friendErrorExpired;

  /// No description provided for @friendErrorCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code has 8 letters or numbers, without 0, O, 1 and I.'**
  String get friendErrorCodeInvalid;

  /// No description provided for @friendErrorCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Nobody has this invitation code.'**
  String get friendErrorCodeNotFound;

  /// No description provided for @friendErrorOwnCode.
  ///
  /// In en, this message translates to:
  /// **'This is your own invitation code.'**
  String get friendErrorOwnCode;

  /// No description provided for @friendErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the two friends can remove this friendship.'**
  String get friendErrorForbidden;

  /// No description provided for @friendErrorWaitingPeriod.
  ///
  /// In en, this message translates to:
  /// **'This request cannot be removed until its 7-day waiting period ends.'**
  String get friendErrorWaitingPeriod;

  /// No description provided for @friendProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get friendProfileTitle;

  /// No description provided for @friendProfileYouAreFriends.
  ///
  /// In en, this message translates to:
  /// **'You are friends'**
  String get friendProfileYouAreFriends;

  /// No description provided for @friendProfileRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get friendProfileRemove;

  /// No description provided for @friendProfileRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String friendProfileRemoveTitle(String name);

  /// No description provided for @friendProfileRemoveDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your friends'**
  String friendProfileRemoveDescription(String name);

  /// No description provided for @friendProfileRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'You will no longer appear in each other’s friends list.'**
  String get friendProfileRemoveMessage;

  /// No description provided for @friendProfileRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t remove your friend. Try again.'**
  String get friendProfileRemoveFailed;

  /// No description provided for @friendProfileRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer your friend.'**
  String friendProfileRemoved(String name);

  /// No description provided for @inviteFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriendsTitle;

  /// No description provided for @inviteFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to invite a friend.'**
  String get inviteFriendsSubtitle;

  /// No description provided for @inviteFriendsContacts.
  ///
  /// In en, this message translates to:
  /// **'Choose contacts'**
  String get inviteFriendsContacts;

  /// No description provided for @inviteFriendsContactsHint.
  ///
  /// In en, this message translates to:
  /// **'Select a friend to invite'**
  String get inviteFriendsContactsHint;

  /// No description provided for @inviteFriendsCode.
  ///
  /// In en, this message translates to:
  /// **'Generate invitation code'**
  String get inviteFriendsCode;

  /// No description provided for @inviteFriendsCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Share a code with your friend'**
  String get inviteFriendsCodeHint;

  /// No description provided for @inviteCodeRedeemTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a code? Enter it here'**
  String get inviteCodeRedeemTitle;

  /// No description provided for @inviteCodeRedeemLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get inviteCodeRedeemLabel;

  /// No description provided for @inviteCodeRedeemHint.
  ///
  /// In en, this message translates to:
  /// **'Write the code of your friend'**
  String get inviteCodeRedeemHint;

  /// No description provided for @inviteCodeRedeemSend.
  ///
  /// In en, this message translates to:
  /// **'Send friend request'**
  String get inviteCodeRedeemSend;

  /// No description provided for @chooseContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose contacts'**
  String get chooseContactsTitle;

  /// No description provided for @chooseContactsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get chooseContactsSearchLabel;

  /// No description provided for @chooseContactsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Write search'**
  String get chooseContactsSearchHint;

  /// No description provided for @chooseContactsSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected · {count}'**
  String chooseContactsSelected(int count);

  /// No description provided for @chooseContactsSelectedContact.
  ///
  /// In en, this message translates to:
  /// **'Selected contact'**
  String get chooseContactsSelectedContact;

  /// No description provided for @chooseContactsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get chooseContactsContact;

  /// No description provided for @chooseContactsSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get chooseContactsSelect;

  /// No description provided for @chooseContactsSelectedAction.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get chooseContactsSelectedAction;

  /// No description provided for @chooseContactsSelectDescription.
  ///
  /// In en, this message translates to:
  /// **'Select {name}'**
  String chooseContactsSelectDescription(String name);

  /// No description provided for @chooseContactsUnselectDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the selection'**
  String chooseContactsUnselectDescription(String name);

  /// No description provided for @chooseContactsSend.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get chooseContactsSend;

  /// No description provided for @invitationCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get invitationCodeTitle;

  /// No description provided for @invitationCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share this invitation with your friend.'**
  String get invitationCodeSubtitle;

  /// No description provided for @invitationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get invitationCodeLabel;

  /// No description provided for @invitationCodeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy invitation'**
  String get invitationCodeCopy;

  /// No description provided for @invitationCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invitation copied'**
  String get invitationCodeCopied;

  /// No description provided for @invitationCodeShare.
  ///
  /// In en, this message translates to:
  /// **'Send to…'**
  String get invitationCodeShare;

  /// No description provided for @invitationCodeShareText.
  ///
  /// In en, this message translates to:
  /// **'Join me on EcoMind! My invitation code is {code}.'**
  String invitationCodeShareText(String code);

  /// No description provided for @invitationCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Your invitation code is {code}'**
  String invitationCodeDescription(String code);

  /// No description provided for @invitationStatusSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get invitationStatusSentTitle;

  /// No description provided for @invitationStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation status'**
  String get invitationStatusTitle;

  /// No description provided for @invitationStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting response'**
  String get invitationStatusAwaiting;

  /// No description provided for @invitationStatusSentBox.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get invitationStatusSentBox;

  /// No description provided for @invitationStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your friend to respond.'**
  String get invitationStatusWaiting;

  /// No description provided for @invitationStatusExpires.
  ///
  /// In en, this message translates to:
  /// **'An unanswered invitation expires in 48 hours.'**
  String get invitationStatusExpires;

  /// No description provided for @invitationStatusNoResponseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No response after 48 hours'**
  String get invitationStatusNoResponseSubtitle;

  /// No description provided for @invitationStatusNoResponseTitle.
  ///
  /// In en, this message translates to:
  /// **'No response'**
  String get invitationStatusNoResponseTitle;

  /// No description provided for @invitationStatusNoResponseMessage.
  ///
  /// In en, this message translates to:
  /// **'You can send a new invitation\nafter the 7-day waiting period.'**
  String get invitationStatusNoResponseMessage;

  /// No description provided for @invitationStatusJoinedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Joined EcoMind'**
  String get invitationStatusJoinedSubtitle;

  /// No description provided for @invitationStatusFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get invitationStatusFriend;

  /// No description provided for @invitationStatusJoined.
  ///
  /// In en, this message translates to:
  /// **'Your friend joined!'**
  String get invitationStatusJoined;

  /// No description provided for @profileShareSubject.
  ///
  /// In en, this message translates to:
  /// **'My EcoMind profile'**
  String get profileShareSubject;

  /// No description provided for @profileShareText.
  ///
  /// In en, this message translates to:
  /// **'{name} · {role} on EcoMind\nDay streak: {streak} · EcoPoints: {ecopoints}'**
  String profileShareText(String name, String role, int streak, int ecopoints);

  /// No description provided for @profileShareCode.
  ///
  /// In en, this message translates to:
  /// **'Add me as a friend with my invitation code {code}.'**
  String profileShareCode(String code);

  /// No description provided for @eventName.
  ///
  /// In en, this message translates to:
  /// **'Event name'**
  String get eventName;

  /// No description provided for @eventLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get eventLimit;

  /// No description provided for @eventDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventDescription;

  /// No description provided for @eventDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventDate;

  /// No description provided for @eventTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get eventTime;

  /// No description provided for @eventAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get eventAddress;

  /// No description provided for @eventIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get eventIcon;

  /// No description provided for @eventLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get eventLatitude;

  /// No description provided for @eventLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get eventLongitude;

  /// No description provided for @eventCreate.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get eventCreate;

  /// No description provided for @eventCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get eventCancel;

  /// No description provided for @eventSaving.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get eventSaving;

  /// No description provided for @eventParentRequired.
  ///
  /// In en, this message translates to:
  /// **'Only parents can create events.'**
  String get eventParentRequired;

  /// No description provided for @eventInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of 1 to 255 characters.'**
  String get eventInvalidName;

  /// No description provided for @eventInvalidCapacity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid limit of at least 1, including you.'**
  String get eventInvalidCapacity;

  /// No description provided for @eventInvalidSchedule.
  ///
  /// In en, this message translates to:
  /// **'Select a valid date and time.'**
  String get eventInvalidSchedule;

  /// No description provided for @eventInvalidCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Select a point on the map or enter valid coordinates.'**
  String get eventInvalidCoordinates;

  /// No description provided for @eventMapError.
  ///
  /// In en, this message translates to:
  /// **'The map could not load. Check your connection. You can enter coordinates manually.'**
  String get eventMapError;

  /// No description provided for @eventImageSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get eventImageSelected;

  /// No description provided for @eventRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get eventRemoveImage;

  /// No description provided for @eventCreated.
  ///
  /// In en, this message translates to:
  /// **'Event created. You are already registered.'**
  String get eventCreated;

  /// No description provided for @eventActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get eventActive;

  /// No description provided for @eventEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get eventEnded;

  /// No description provided for @eventChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get eventChat;

  /// No description provided for @eventLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get eventLeave;

  /// No description provided for @eventDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get eventDelete;

  /// No description provided for @eventJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get eventJoin;

  /// No description provided for @eventFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get eventFull;

  /// No description provided for @eventJoinIndividual.
  ///
  /// In en, this message translates to:
  /// **'Join individually'**
  String get eventJoinIndividual;

  /// No description provided for @eventJoinFamily.
  ///
  /// In en, this message translates to:
  /// **'Join as family'**
  String get eventJoinFamily;

  /// No description provided for @eventCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get eventCreator;

  /// No description provided for @eventJoinedIndividual.
  ///
  /// In en, this message translates to:
  /// **'You joined the community\nevent'**
  String get eventJoinedIndividual;

  /// No description provided for @eventJoinedFamily.
  ///
  /// In en, this message translates to:
  /// **'Your family joined the community\nevent'**
  String get eventJoinedFamily;

  /// No description provided for @eventContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get eventContinue;

  /// No description provided for @eventCancelGroup.
  ///
  /// In en, this message translates to:
  /// **'Cancel family registration'**
  String get eventCancelGroup;

  /// No description provided for @eventDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deleting your event removes all registrations and its chat. Continue?'**
  String get eventDeleteConfirm;

  /// No description provided for @eventLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this event? Your place will be released.'**
  String get eventLeaveConfirm;

  /// No description provided for @eventCancelGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel the registration of all remaining family members?'**
  String get eventCancelGroupConfirm;

  /// No description provided for @eventNoMine.
  ///
  /// In en, this message translates to:
  /// **'You have no event registrations.'**
  String get eventNoMine;

  /// No description provided for @eventParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants: {count} of {total}'**
  String eventParticipants(int count, int total);

  /// No description provided for @eventChatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This chat is no longer available.'**
  String get eventChatUnavailable;

  /// No description provided for @eventMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get eventMessage;

  /// No description provided for @eventSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get eventSend;

  /// No description provided for @communityLocalityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your saved locality could not be restored. You can select it again.'**
  String get communityLocalityLoadFailed;

  /// No description provided for @communityLocalitySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Your locality could not be saved. Try again.'**
  String get communityLocalitySaveFailed;

  /// No description provided for @eventParticipantLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit: {count}/{total} participants'**
  String eventParticipantLimit(int count, int total);

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsNotificationPreferences.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get settingsNotificationPreferences;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the language of the app.'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsThemeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how EcoMind looks.'**
  String get settingsThemeDescription;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español (Latinoamérica)'**
  String get settingsLanguageSpanish;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystem;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your preference. Try again.'**
  String get settingsSaveFailed;

  /// No description provided for @settingsSigningOut.
  ///
  /// In en, this message translates to:
  /// **'Signing out…'**
  String get settingsSigningOut;

  /// No description provided for @settingsSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Your session could not be removed from this device. Please try again.'**
  String get settingsSignOutFailed;

  /// No description provided for @settingsHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get settingsHelpSupport;

  /// No description provided for @helpSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpSupportTitle;

  /// No description provided for @helpContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get helpContactTitle;

  /// No description provided for @helpContactDetails.
  ///
  /// In en, this message translates to:
  /// **'For help with your account or with EcoMind, choose a contact method.'**
  String get helpContactDetails;

  /// No description provided for @supportEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get supportEmail;

  /// No description provided for @supportPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get supportPhone;

  /// No description provided for @supportCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get supportCopy;

  /// No description provided for @supportAppUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No app is available to open this contact.'**
  String get supportAppUnavailable;

  /// No description provided for @helpSupportQuestion.
  ///
  /// In en, this message translates to:
  /// **'How can we help you?'**
  String get helpSupportQuestion;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faqTitle;

  /// No description provided for @faqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers organized by category'**
  String get faqSubtitle;

  /// No description provided for @faqEmpty.
  ///
  /// In en, this message translates to:
  /// **'No frequently asked questions available'**
  String get faqEmpty;

  /// No description provided for @faqBackToQuestions.
  ///
  /// In en, this message translates to:
  /// **'Back to the questions'**
  String get faqBackToQuestions;

  /// No description provided for @faqCategoryGettingStarted.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get faqCategoryGettingStarted;

  /// No description provided for @faqCategoryEcopointsRanking.
  ///
  /// In en, this message translates to:
  /// **'EcoPoints and ranking'**
  String get faqCategoryEcopointsRanking;

  /// No description provided for @faqCategoryGemsStore.
  ///
  /// In en, this message translates to:
  /// **'Gems and store'**
  String get faqCategoryGemsStore;

  /// No description provided for @faqCategoryFamilyCommunity.
  ///
  /// In en, this message translates to:
  /// **'Family and community'**
  String get faqCategoryFamilyCommunity;

  /// No description provided for @faqWhatIsEcoMindQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is EcoMind?'**
  String get faqWhatIsEcoMindQuestion;

  /// No description provided for @faqWhatIsEcoMindAnswer.
  ///
  /// In en, this message translates to:
  /// **'EcoMind turns sustainable habits into quests, learning and rewards to help you take care of the planet.'**
  String get faqWhatIsEcoMindAnswer;

  /// No description provided for @faqCompleteQuestQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I complete a quest?'**
  String get faqCompleteQuestQuestion;

  /// No description provided for @faqCompleteQuestAnswer.
  ///
  /// In en, this message translates to:
  /// **'Go to Quests, select an activity, read its instructions and complete each goal. When you finish, confirm the quest to receive your EcoPoints.'**
  String get faqCompleteQuestAnswer;

  /// No description provided for @faqEarnEcopointsQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I earn EcoPoints?'**
  String get faqEarnEcopointsQuestion;

  /// No description provided for @faqEarnEcopointsAnswer.
  ///
  /// In en, this message translates to:
  /// **'You earn EcoPoints by completing quests, learning activities and minigames. Try different activities to keep increasing your score.'**
  String get faqEarnEcopointsAnswer;

  /// No description provided for @faqRankingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Who appears in the ranking?'**
  String get faqRankingQuestion;

  /// No description provided for @faqRankingAnswer.
  ///
  /// In en, this message translates to:
  /// **'The ranking shows participants by the chosen scope and period: local, global, friends or families; daily, weekly, monthly or all time.'**
  String get faqRankingAnswer;

  /// No description provided for @faqGetGemsQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I get gems?'**
  String get faqGetGemsQuestion;

  /// No description provided for @faqGetGemsAnswer.
  ///
  /// In en, this message translates to:
  /// **'You can get gems through rewards and the packs available in the store. They are used to buy avatars, cosmetics and boosters.'**
  String get faqGetGemsAnswer;

  /// No description provided for @faqCommunityEventQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I take part in a community event?'**
  String get faqCommunityEventQuestion;

  /// No description provided for @faqCommunityEventAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open Community, go to Events, select an available one and press Join. There you can see its details and participants.'**
  String get faqCommunityEventAnswer;

  /// No description provided for @notificationsChannelName.
  ///
  /// In en, this message translates to:
  /// **'EcoMind notifications'**
  String get notificationsChannelName;

  /// No description provided for @notificationsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Quests, materials, achievements and community activity.'**
  String get notificationsChannelDescription;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return AppLocalizationsEs419();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
