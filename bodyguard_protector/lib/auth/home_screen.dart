import 'package:bodyguard_protector/auth/account_settings_screen.dart';
import 'package:bodyguard_protector/auth/group_list_screen.dart';
import 'package:bodyguard_protector/auth/login_screen.dart';
import 'package:bodyguard_protector/auth/notification_list_screen.dart';
import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:bodyguard_protector/utils/firebase_functions.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late FToast fToast;
  List<String> items = [];

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    print('locale ${AppLocalizations.of(navigatorKey.currentContext!)!.localeName}');
    items = [AppLocalizations.of(navigatorKey.currentContext!)!.notifications, AppLocalizations.of(navigatorKey.currentContext!)!.groups,
      AppLocalizations.of(navigatorKey.currentContext!)!.accountSettings];

    fToast = FToast();
    fToast.init(context);

    updateToken();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.buttonColor,
        title: Text(SharedPrefs().getValue(PrefKey.name), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              logout(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
        child: ListView(
          children: List.generate(
            3,
            (index) => GestureDetector(
              onTap: () {
                if (index == 1) {
                  Navigator.push(
                    navigatorKey.currentContext!,
                    CupertinoPageRoute(builder: (context) => const GroupListScreen()),
                  );
                } else if (index == 0) {
                  Navigator.push(
                    navigatorKey.currentContext!,
                    CupertinoPageRoute(builder: (context) => NotificationListScreen()),
                  );
                }  else if (index == 2) {
                  Navigator.push(
                    navigatorKey.currentContext!,
                    CupertinoPageRoute(builder: (context) => const AccountSettingsScreen()),
                  );
                }
              },
              child: ListTile(
                title: Container(
                  padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 5,
                        blurRadius: 7,
                        offset: const Offset(0, 3), // changes position of shadow
                      ),
                    ],
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Text(
                    items[index],
                    style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ),
        ),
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
}
