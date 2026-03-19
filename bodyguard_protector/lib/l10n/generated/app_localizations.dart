import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_da.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('da'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Localization Demo'**
  String get appTitle;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @emailPhone.
  ///
  /// In en, this message translates to:
  /// **'Email/Phone'**
  String get emailPhone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyAccount;

  /// No description provided for @loginText.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginText;

  /// No description provided for @createOne.
  ///
  /// In en, this message translates to:
  /// **'Create One'**
  String get createOne;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get phone;

  /// No description provided for @selectLang.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLang;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact'**
  String get emergencyContact;

  /// No description provided for @groupId.
  ///
  /// In en, this message translates to:
  /// **'Group Id'**
  String get groupId;

  /// No description provided for @pickContact.
  ///
  /// In en, this message translates to:
  /// **'Tap for pick contact from phone'**
  String get pickContact;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @quickNotification.
  ///
  /// In en, this message translates to:
  /// **'Quick Notifications'**
  String get quickNotification;

  /// No description provided for @alarmWithVibration.
  ///
  /// In en, this message translates to:
  /// **'Alarm with vibration'**
  String get alarmWithVibration;

  /// No description provided for @powerButton.
  ///
  /// In en, this message translates to:
  /// **'Power button SOS activation'**
  String get powerButton;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareProtector.
  ///
  /// In en, this message translates to:
  /// **'Share Protector App'**
  String get shareProtector;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @times3.
  ///
  /// In en, this message translates to:
  /// **'3 Times'**
  String get times3;

  /// No description provided for @times4.
  ///
  /// In en, this message translates to:
  /// **'4 Times'**
  String get times4;

  /// No description provided for @times5.
  ///
  /// In en, this message translates to:
  /// **'5 Times'**
  String get times5;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTime;

  /// No description provided for @customNotification.
  ///
  /// In en, this message translates to:
  /// **'Custom Notification'**
  String get customNotification;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @setQuickNotification.
  ///
  /// In en, this message translates to:
  /// **'Set quick notification'**
  String get setQuickNotification;

  /// No description provided for @receiveNotification.
  ///
  /// In en, this message translates to:
  /// **'Receive notification every'**
  String get receiveNotification;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get start;

  /// No description provided for @mint5.
  ///
  /// In en, this message translates to:
  /// **'5 Minutes'**
  String get mint5;

  /// No description provided for @mint10.
  ///
  /// In en, this message translates to:
  /// **'10 Minutes'**
  String get mint10;

  /// No description provided for @mint20.
  ///
  /// In en, this message translates to:
  /// **'20 Minutes'**
  String get mint20;

  /// No description provided for @mint30.
  ///
  /// In en, this message translates to:
  /// **'30 Minutes'**
  String get mint30;

  /// No description provided for @hour1.
  ///
  /// In en, this message translates to:
  /// **'1 Hour'**
  String get hour1;

  /// No description provided for @customize.
  ///
  /// In en, this message translates to:
  /// **'Customized'**
  String get customize;

  /// No description provided for @areYouOk.
  ///
  /// In en, this message translates to:
  /// **'Are you ok?'**
  String get areYouOk;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @upcomingNotification.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Notifications'**
  String get upcomingNotification;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'STOP'**
  String get stop;

  /// No description provided for @stopNotification.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to stop next notifications?'**
  String get stopNotification;

  /// No description provided for @activateAll.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATE ALL'**
  String get activateAll;

  /// No description provided for @deactivateAll.
  ///
  /// In en, this message translates to:
  /// **'DEACTIVATE ALL'**
  String get deactivateAll;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @plz_enter_name.
  ///
  /// In en, this message translates to:
  /// **'Please enter name'**
  String get plz_enter_name;

  /// No description provided for @plz_enter_email.
  ///
  /// In en, this message translates to:
  /// **'Please enter email'**
  String get plz_enter_email;

  /// No description provided for @plz_enter_valid_email.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid email'**
  String get plz_enter_valid_email;

  /// No description provided for @plz_enter_mobile.
  ///
  /// In en, this message translates to:
  /// **'Please enter phone number'**
  String get plz_enter_mobile;

  /// No description provided for @plz_enter_valid_mobile.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid mobile'**
  String get plz_enter_valid_mobile;

  /// No description provided for @plz_enter_password.
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get plz_enter_password;

  /// No description provided for @alreadyEmail.
  ///
  /// In en, this message translates to:
  /// **'Entered email address is already register with out system'**
  String get alreadyEmail;

  /// No description provided for @alreadyPhone.
  ///
  /// In en, this message translates to:
  /// **'Entered phone number is already register with out system'**
  String get alreadyPhone;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register success'**
  String get register;

  /// No description provided for @emailPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email/phone'**
  String get emailPhoneEmpty;

  /// No description provided for @wrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Your credentials are incorrect.'**
  String get wrongCredentials;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// No description provided for @updateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account updated successfully'**
  String get updateSuccess;

  /// No description provided for @setTime.
  ///
  /// In en, this message translates to:
  /// **'Please set time for notification first'**
  String get setTime;

  /// No description provided for @selectDuration.
  ///
  /// In en, this message translates to:
  /// **'Please select any duration'**
  String get selectDuration;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Please add contact as emergency'**
  String get addContact;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @added_emergency_contact.
  ///
  /// In en, this message translates to:
  /// **'added you as an emergency contact'**
  String get added_emergency_contact;

  /// No description provided for @group_members.
  ///
  /// In en, this message translates to:
  /// **'Group Members'**
  String get group_members;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @need_help.
  ///
  /// In en, this message translates to:
  /// **'Need Help'**
  String get need_help;

  /// No description provided for @can_help.
  ///
  /// In en, this message translates to:
  /// **'I can help'**
  String get can_help;

  /// No description provided for @can_not_help.
  ///
  /// In en, this message translates to:
  /// **'I can\'t help'**
  String get can_not_help;

  /// No description provided for @will_take_care_of.
  ///
  /// In en, this message translates to:
  /// **'will take care of'**
  String get will_take_care_of;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgot;

  /// No description provided for @something_went_wrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get something_went_wrong;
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
      <String>['da', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'da':
      return AppLocalizationsDa();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
