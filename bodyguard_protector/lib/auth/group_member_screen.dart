import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:bodyguard_protector/utils/firebase_functions.dart';
import 'package:bodyguard_protector/utils/group_contact_model.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';


class GroupMemberListScreen extends StatefulWidget {
  final GroupContactModel groupContactModel;

  const GroupMemberListScreen(this.groupContactModel, {super.key});

  @override
  State<GroupMemberListScreen> createState() => _GroupMemberListScreenState();
}

class _GroupMemberListScreenState extends State<GroupMemberListScreen> {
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
    getGroupsMember(widget.groupContactModel);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.buttonColor,
        title: const Text("Group Members", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              logout(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [buildGroupName(context), Expanded(child: buildList(context))],
      ),
    );
  }

  Future<void> getGroupsMember(GroupContactModel groupContactModel) async {
    groupList = await getGroupMembers(groupContactModel.uniqueGroupName);
    setState(() {});
  }

  Widget buildList(BuildContext context) {
    //print('groupName ${groupList[index].phone} ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
      child: ListView(
        children: List.generate(
          groupList.length,
              (index) => ListTile(
            title: Container(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.0),
              ),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(groupList[index].name,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none),),

                  Text(groupList[index].phone,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18, decoration: TextDecoration.none),),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildGroupName(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
      child: Column(
        children: [
          Center(
            child: Text(widget.groupContactModel.uniqueGroupName,
                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none)),
          ),
          const SizedBox(
            height: 20,
          ),
        ],
      ),
    );
  }
}
