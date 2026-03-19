import 'package:bodyguard_protector/auth/login_screen.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class AppColors {
  static Color gradientStart = const Color(0XFFC65552);
  static Color gradientEnd = const Color(0XFFE2AAA9);
  static Color textFieldBorder = const Color(0xFFd2d2d2);
  static Color buttonColor = const Color(0XFFAB0501);
  static Color activateColor = const Color(0XFF32620E);

  static Color lightBgColor = const Color(0XFFEACDCC);

}

class AppImagesKey {
  static String appIcon = "assets/app_icon.png";
  static String appName = "assets/app_name.png";
}

class AppStrings {
  static String emailPhone = "Email/Phone";
  static String password = "Password";
  static String dontHaveAccount = "Don't have an account?";
  static String alreadyAccount = "Already have an account?";
  static String loginText = "Log In";
  static String createOne = "Create One";
  static String login = "Login";
  static String signUp = "Sign Up";
  static String name = "Name";
  static String email = "Email";
  static String phone = "Mobile";
  static String selectLang = "Select Language";
  static String next = "Next";
  static String emergencyContact = "Emergency Contact";
  static String groupId = "Group Id";
  static String pickContact = "Tap for pick contact from phone";
  static String home = "Home";
  static String accountSettings = "Account Settings";
  static String notifications = "Notifications";
  static String quickNotification = "Quick Notifications";
  static String alarmWithVibration = "Alarm with vibration";
  static String powerButton = "Power button SOS activation";
  static String share = "Share";
  static String shareProtector = "Share Protector App";
  static String feedback = "Feedback";
  static String privacy = "Privacy Policy";
  static String logout = "Logout";
  static String select = "Select";
  static String times3 = "3 Times";
  static String times4 = "4 Times";
  static String times5 = "5 Times";
  static String off = "OFF";
  static String update = "Update";
  static String selectTime = "Select Time";
  static String customNotification = "Custom Notification";
  static String activate = "Activate";
  static String setQuickNotification = "Set quick notification";
  static String receiveNotification = "Receive notification every";
  static String start = "START";

  static String mint5 = "5 Minutes";
  static String mint10 = "10 Minutes";
  static String mint20 = "20 Minutes";
  static String mint30 = "30 Minutes";
  static String hour1 = "1 Hour";
  static String customize = "Customized";
  static String areYouOk = 'Are you ok?';
  static String viewAll = 'View All';
  static String upcomingNotification = 'Upcoming Notifications';
  static String stop = 'Stop';
  static String stopNotification = 'Are you sure you want to stop next notifications?';
  static String activateAll = 'ACTIVATE ALL';
  static String deactivateAll = 'DEACTIVATE ALL';
  static String yes = "Yes";
  static String no = "No";
  static String plz_enter_name = "Please enter name";
  static String plz_enter_email = "Please enter email";
  static String plz_enter_valid_email = "Please enter valid email";
  static String plz_enter_mobile = "Please enter phone number";
  static String plz_enter_valid_mobile = "Please enter valid mobile";
  static String plz_enter_password = "Please enter password";
  static String alreadyEmail = "Entered email address is already register with out system";
  static String alreadyPhone = "Entered phone number is already register with out system";
  static String register = "Register success";
  ///Above all string mentions on app_en.arb
  static String emailPhoneEmpty = "Please enter your email/phone";
  static String wrongCredentials = "Your credentials are incorrect.";
  static String logoutConfirmation = 'Are you sure you want to logout?';
  static String updateSuccess = "Account updated successfully";
  static String setTime = "Please set time for notification first";
  static String selectDuration = "Please select any duration";
  static String addContact = "Please add contact as emergency";
}

void logout(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
          width: MediaQuery.of(context).size.width - 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 1,
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                child: Text(
                  AppLocalizations.of(navigatorKey.currentContext!)!.logoutConfirmation,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w400, color: Colors.black),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: GestureDetector(
                          onTap: () async {
                            SharedPrefs().clearPref();
                            Navigator.of(context).pushAndRemoveUntil(
                              CupertinoPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                                  (Route<dynamic> route) => false,
                            );
                          },
                          child: Text(
                            AppLocalizations.of(navigatorKey.currentContext!)!.yes,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black),
                          )),
                    ),
                    Expanded(
                      child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            AppLocalizations.of(navigatorKey.currentContext!)!.no,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black),
                          )),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}



