import 'package:bodyguard_protector/auth/ask_help_screen.dart';
import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:bodyguard_protector/utils/firebase_functions.dart';
import 'package:bodyguard_protector/utils/group_contact_model.dart';
import 'package:bodyguard_protector/utils/notification_model.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:bodyguard_protector/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';

class NotificationListScreen extends StatefulWidget {
  String? groupName;

  NotificationListScreen({super.key, this.groupName});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  late FToast fToast;
  List<String> items = [];
  List<NotificationModel> notificationsList = [];

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();

    fToast = FToast();
    fToast.init(context);

    updateToken();
    getNotificationList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.buttonColor,
        title:
            Text(AppLocalizations.of(context)!.notifications, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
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
        padding: const EdgeInsets.only(top: 15, bottom: 15),
        child: ListView(
          children: List.generate(
            notificationsList.length,
            (index) => GestureDetector(
              onTap: () {
                Navigator.push(
                  navigatorKey.currentContext!,
                  CupertinoPageRoute(builder: (context) => AskHelpScreen(notificationsList[index])),
                );
              },
              child: Container(
                color: index == 0 ? Colors.white : Colors.grey.withOpacity(0.5),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(
                              notificationsList[index].fired == 3 ? Icons.add_alert : Icons.mic,
                              color: Colors.red,
                            ),
                          ),
                          onPressed: () {},
                        ),
                        Expanded(
                          child: notificationsList[index].fired == 3
                              ? Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: RichText(
                                    text: TextSpan(
                                      style: DefaultTextStyle.of(context).style,
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: '${notificationsList[index].groupName}: ',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none),
                                        ),
                                        TextSpan(
                                          text: '${notificationsList[index].userName} ',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18, decoration: TextDecoration.none),
                                        ),
                                        TextSpan(
                                          text: 'needed help on ${convertStringToDateFormat(notificationsList[index].timestamp)}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w400, color: Colors.black, fontSize: 16, decoration: TextDecoration.none),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: RichText(
                                    text: TextSpan(
                                      style: DefaultTextStyle.of(context).style,
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: '${notificationsList[index].protector} ',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none),
                                        ),
                                        TextSpan(
                                          text: AppLocalizations.of(context)!.will_take_care_of,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w400, color: Colors.black, fontSize: 16, decoration: TextDecoration.none),
                                        ),
                                        TextSpan(
                                          text: ' ${notificationsList[index].userName}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none),
                                        ),
                                        TextSpan(
                                          text: ' on ${convertStringToDateFormat(notificationsList[index].timestamp)}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w400, color: Colors.black, fontSize: 16, decoration: TextDecoration.none),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 10, bottom: 10),
                      child: Divider(
                        height: 1,
                        color: Colors.black,
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  Future<void> getNotificationList() async {
    String phone = SharedPrefs().getValue(PrefKey.phone);
    List<GroupContactModel> groupList = await getGroupsWhichAddedEmergency(phone);
    List<String> groups = [];
    for (var element in groupList) {
      groups.add(element.uniqueGroupName);
    }
    notificationsList = await getNotifications(widget.groupName, [3], groups: groups);
    setState(() {});
  }
}
