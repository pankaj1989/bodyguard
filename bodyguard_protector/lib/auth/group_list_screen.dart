import 'package:bodyguard_protector/auth/group_member_screen.dart';
import 'package:bodyguard_protector/auth/notification_list_screen.dart';
import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:bodyguard_protector/utils/firebase_functions.dart';
import 'package:bodyguard_protector/utils/group_contact_model.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';

class GroupListScreen extends StatefulWidget {
  const GroupListScreen({super.key});

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  late FToast fToast;
  List<String> items = [];
  List<GroupContactModel> groupList = [];

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();

    fToast = FToast();
    fToast.init(context);

    updateToken();
    getGroups();
  }

  @override
  Widget build(BuildContext context) {
    groupList.forEach((element) {
      print('element ${element.name} - ${element.phone}');
    });
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.buttonColor,
        title: Text(AppLocalizations.of(context)!.groups, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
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
            groupList.length,
            (index) => ListTile(
              title: GestureDetector(
                onTap: () {
                  _showFullScreenDialog(context, groupList[index], index);
                },
                child: Container(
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
                    child: Text('${groupList[index].uniqueGroupName} (${groupList[index].appUserName})',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none))),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFullScreenDialog(BuildContext context, GroupContactModel groupContactModel, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(0), // Remove default padding
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: Text('${groupContactModel.uniqueGroupName} (${groupContactModel.appUserName})',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none)),
                  ),
                ),
                const SizedBox(
                  height: 30,
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      navigatorKey.currentContext!,
                      CupertinoPageRoute(builder: (context) => GroupMemberListScreen(groupList[index])),
                    );
                  },
                  child: Container(
                      width: 300,
                      height: 65,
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
                      child: Text(AppLocalizations.of(context)!.group_members,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none))),
                ),
                const SizedBox(
                  height: 30,
                ),
                GestureDetector(
                  onTap: (){
                    Navigator.push(
                      navigatorKey.currentContext!,
                      CupertinoPageRoute(builder: (context) => NotificationListScreen(groupName: groupContactModel.uniqueGroupName,)),
                    );
                  },
                  child: Container(
                      width: 300,
                      height: 65,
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
                      child: Text(AppLocalizations.of(context)!.notifications,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none))),
                ),

                const SizedBox(
                  height: 100,
                ),
                GestureDetector(
                  onTap: (){
                    Navigator.pop(context);
                  },
                  child: Container(
                      width: 200,
                      height: 65,
                      alignment: Alignment.center,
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
                        color: AppColors.buttonColor,
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Text(AppLocalizations.of(context)!.cancel,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 20, decoration: TextDecoration.none))),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> getGroups() async {
    String phone = SharedPrefs().getValue(PrefKey.phone);
    groupList = await getGroupsWhichAddedEmergency(phone);
    setState(() {});
  }
}
