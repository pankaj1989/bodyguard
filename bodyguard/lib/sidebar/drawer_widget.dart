import 'package:bodyguard/auth/login_screen.dart';
import 'package:bodyguard/sidebar/account_settings_screen.dart';
import 'package:bodyguard/sidebar/emergency_contact_screen.dart';
import 'package:bodyguard/sidebar/home_screen.dart';
import 'package:bodyguard/sidebar/notification_screen.dart';
import 'package:bodyguard/sidebar/quick_notification_screen.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:alarm/alarm.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  bool vibrate = false;

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    vibrate = SharedPrefs().getBoolValue(PrefKey.vibrate);
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap, {bool isActive = false, Widget? trailing}) {
    return Container(
      decoration: isActive ? BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)) : null,
      child: ListTile(
        leading: Icon(icon, color: isActive ? AppColors.buttonColor : Colors.grey.shade600, size: 22),
        title: Text(title, style: TextStyle(fontWeight: isActive ? FontWeight.w600 : FontWeight.w400, fontSize: 15, color: isActive ? AppColors.buttonColor : const Color(0xFF1A1A2E))),
        trailing: trailing ?? (isActive ? Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF1A6B3C))) : null),
        dense: true,
        visualDensity: const VisualDensity(vertical: 0),
        onTap: onTap,
      ),
    );
  }

  Widget _menuItemWithArrow(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade600, size: 22),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 15, color: Color(0xFF1A1A2E))),
      trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
      dense: true,
      visualDensity: const VisualDensity(vertical: 0),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(20))),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10, bottom: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.gradientStart, AppColors.gradientEnd], begin: Alignment.centerRight, end: Alignment.centerLeft),
              borderRadius: const BorderRadius.only(topRight: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: Colors.white, size: 22),
                    ),
                  ),
                ),
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2), border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)),
                  child: const Icon(Icons.person_outline, color: Colors.white, size: 36),
                ),
                const SizedBox(height: 8),
                const Text('Welcome back', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          // Menu items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                _menuItem(Icons.home_outlined, AppLocalizations.of(navigatorKey.currentContext!)!.home, () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(context, CupertinoPageRoute(builder: (context) => const HomeScreen()));
                }, isActive: true),
                _menuItem(Icons.person_outline, AppLocalizations.of(navigatorKey.currentContext!)!.accountSettings, () {
                  Navigator.pop(context);
                  Navigator.push(context, CupertinoPageRoute(builder: (context) => const AccountSettingsScreen()));
                }),
                _menuItem(Icons.notifications_none_outlined, AppLocalizations.of(navigatorKey.currentContext!)!.notifications, () {
                  Navigator.pop(context);
                  Navigator.push(context, CupertinoPageRoute(builder: (context) => const NotificationScreen()));
                }),
                _menuItem(Icons.access_time, AppLocalizations.of(navigatorKey.currentContext!)!.quickNotification, () {
                  Navigator.pop(context);
                  Navigator.push(context, CupertinoPageRoute(builder: (context) => const QuickNotificationScreen()));
                }),
                _menuItem(Icons.phone_outlined, AppLocalizations.of(navigatorKey.currentContext!)!.emergencyContact, () {
                  Navigator.pop(context);
                  Navigator.push(context, CupertinoPageRoute(builder: (context) => const EmergencyContactScreen()));
                }),
                Divider(color: Colors.grey.shade200, height: 1),
                ListTile(
                  leading: Icon(Icons.phone_outlined, color: Colors.grey.shade600, size: 22),
                  title: Text(AppLocalizations.of(navigatorKey.currentContext!)!.alarmWithVibration, style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 15, color: Color(0xFF1A1A2E))),
                  trailing: Switch(
                    value: vibrate,
                    activeColor: const Color(0xFF1A6B3C),
                    onChanged: (value) {
                      setState(() { vibrate = value; SharedPrefs().putBoolValue(PrefKey.vibrate, vibrate); });
                    },
                  ),
                  dense: true,
                  visualDensity: const VisualDensity(vertical: 0),
                ),
                Divider(color: Colors.grey.shade200, height: 1),
                const SizedBox(height: 4),
                _menuItemWithArrow(Icons.share_outlined, AppLocalizations.of(navigatorKey.currentContext!)!.share, () async {
                  Navigator.pop(context);
                  await Share.share('Checkout app : https://play.google.com/store/apps/details?id=com.bodyguard.bodyguard', subject: 'Bodyguard');
                }),
                _menuItemWithArrow(Icons.share_outlined, AppLocalizations.of(navigatorKey.currentContext!)!.shareProtector, () async {
                  Navigator.pop(context);
                  await Share.share('Checkout app : https://play.google.com/store/apps/details?id=com.bodyguard.protector', subject: 'Bodyguard');
                }),
                _menuItemWithArrow(Icons.chat_bubble_outline, AppLocalizations.of(navigatorKey.currentContext!)!.feedback, () {
                  Navigator.pop(context);
                  openEmail();
                }),
                _menuItemWithArrow(Icons.shield_outlined, AppLocalizations.of(navigatorKey.currentContext!)!.privacy, () {}),
              ],
            ),
          ),
          // Logout at bottom
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            decoration: BoxDecoration(color: const Color(0xFFFDE8E8), borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              leading: Icon(Icons.logout, color: AppColors.buttonColor, size: 22),
              title: Text(AppLocalizations.of(navigatorKey.currentContext!)!.logout, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: AppColors.buttonColor)),
              dense: true,
              onTap: () => logout(context),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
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
                              await Alarm.stopAll();
                              Navigator.of(context).pushAndRemoveUntil(
                                CupertinoPageRoute(
                                  builder: (context) =>
                                      const LoginScreen(), // Replace YourDestinationScreen with the actual screen you want to navigate to.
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

  void openEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'hello@gmail.com',
      query: encodeQueryParameters(<String, String>{
        'subject': 'Feedback',
      }),
    );
    launchUrl(emailLaunchUri);
  }

  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries.map((MapEntry<String, String> e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');
  }
}
