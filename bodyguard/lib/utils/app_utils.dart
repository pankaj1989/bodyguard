import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class AppColors {
  static Color gradientStart = const Color(0XFFC65552);
  static Color gradientEnd = const Color(0XFFE2AAA9);
  static Color textFieldBorder = const Color(0xFFd2d2d2);
  static Color buttonColor = const Color(0XFFAB0501);
  static Color activateColor = const Color(0XFF32620E);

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

class CountryList{
  static List<String> countries = ['+44', '+1', '+213', '+376', '+244', '+1264', '+1268', '+54', '+374', '+297', '+61', '+43', '+994', '+1242', '+9'
      '73', '+880', '+1246', '+375', '+32', '+501', '+229', '+1441', '+975', '+591', '+387', '+267', '+55', '+673', '+359', '+226', '+257', '+855', '+237', '+1', '+238', '+1345', '+236', '+56', '+86', '+57', '+269', '+242', '+682', '+506', '+385', '+53', '+90392', '+357', '+42', '+45', '+253', '+1809', '+1809', '+593', '+20', '+503', '+240', '+291', '+372', '+251', '+500', '+298', '+679', '+358', '+33', '+594', '+689', '+241', '+220', '+7880', '+49', '+233', '+350', '+30', '+299', '+1473', '+590', '+671', '+502', '+224', '+245', '+592', '+509', '+504', '+852', '+36', '+354', '+91', '+62', '+98', '+964', '+353', '+972', '+39', '+1876', '+81', '+962', '+7', '+254', '+686', '+850', '+82', '+965', '+996', '+856', '+371', '+961', '+266', '+231', '+218', '+417', '+370', '+352', '+853', '+389', '+261', '+265', '+60', '+960', '+223', '+356', '+692', '+596', '+222', '+269', '+52', '+691', '+373', '+377', '+976', '+1664', '+212', '+258', '+95', '+264', '+674', '+977', '+31', '+687', '+64', '+505', '+227', '+234', '+683', '+672', '+670', '+47', '+968', '+680', '+507', '+675', '+595', '+51', '+63', '+48', '+351', '+1787', '+974', '+262', '+40', '+7', '+250', '+378', '+239', '+966', '+221', '+381', '+248', '+232', '+65', '+421', '+386', '+677', '+252', '+27', '+34', '+94', '+290', '+1869', '+1758', '+249', '+597', '+268', '+46', '+41', '+963', '+886', '+7', '+66', '+228', '+676', '+1868', '+216', '+90', '+7', '+993', '+1649', '+688', '+256', '+380', '+971', '+598', '+7', '+678', '+379', '+58', '+84', '+1284', '+1340', '+681', '+969', '+967', '+260', '+263'];
}
