import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:bodyguard_protector/utils/firebase_functions.dart';
import 'package:bodyguard_protector/utils/group_contact_model.dart';
import 'package:bodyguard_protector/utils/notification_model.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:bodyguard_protector/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';

class AskHelpScreen extends StatefulWidget {
  NotificationModel notificationModel;

  AskHelpScreen(this.notificationModel, {super.key});

  @override
  State<AskHelpScreen> createState() => _AskHelpScreenState();
}

class _AskHelpScreenState extends State<AskHelpScreen> {
  late FToast fToast;
  List<NotificationModel> helpList = [];

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();

    fToast = FToast();
    fToast.init(context);

    updateToken();
    getNotificationListGroupWise();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.buttonColor,
        title: Text(AppLocalizations.of(context)!.need_help, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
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
        children: [buildGroupName(context), Expanded(child: buildProtectorHelpList(context)), buildHelpButton(context)],
      ),
    );
  }

  Future<void> getNotificationListGroupWise() async {
    helpList = await getHelpNotifications(widget.notificationModel.groupName, [10, 11], widget.notificationModel.id);
    setState(() {});
  }

  Widget buildGroupName(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        children: [
          Center(
            child: Text(widget.notificationModel.groupName ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none)),
          ),
          Container(
            height: 65,
            alignment: Alignment.center,
            padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
            decoration: BoxDecoration(
              /*boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: const Offset(0, 3), // changes position of shadow
                  ),
                ],*/
              color: AppColors.lightBgColor,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning,
                  color: Colors.red,
                ),
                const SizedBox(width: 10),
                Text(AppLocalizations.of(context)!.need_help,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black, fontSize: 20, decoration: TextDecoration.none)),
              ],
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_history,
                color: Colors.black,
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  _launchURL();
                },
                child: const Text('Tap for open location on map',
                    style: TextStyle(fontWeight: FontWeight.w500, color: Colors.blue, fontSize: 18, decoration: TextDecoration.underline)),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
        ],
      ),
    );
  }

  Widget buildProtectorHelpList(BuildContext context) {
    return ListView(
      children: List.generate(
        helpList.length,
        (index) => ListTile(
          title: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: DefaultTextStyle.of(context).style,
                  children: <TextSpan>[
                    TextSpan(
                      text: '${helpList[index].protector}: ',
                      style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 20, decoration: TextDecoration.none),
                    ),
                    TextSpan(
                      text: '${helpList[index].userName} ',
                      style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18, decoration: TextDecoration.none),
                    ),
                    if (helpList[index].fired == 10)
                      TextSpan(
                        text: AppLocalizations.of(context)!.can_help,
                        style: const TextStyle(fontWeight: FontWeight.w400, color: Colors.black, fontSize: 16, decoration: TextDecoration.none),
                      ),
                    if (helpList[index].fired == 11)
                      TextSpan(
                        text: AppLocalizations.of(context)!.can_not_help,
                        style: const TextStyle(fontWeight: FontWeight.w400, color: Colors.black, fontSize: 16, decoration: TextDecoration.none),
                      ),
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              const Divider(
                height: 1,
                color: Colors.black,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHelpButton(BuildContext context) {
    // visible, if protector can replay help or not help in within 10 hours, otherwise, this button are invisible for this screen.
    return Visibility(
      visible: visibilityHelpButton(),
      child: Column(
        children: [
          const SizedBox(
            height: 10,
          ),
          GestureDetector(
            onTap: () {
              showLoader(context);
              addHelpNotificationInFirebase(widget.notificationModel, 10, true).then((value) {
                updateList();
                dismissLoaderWithDelay();
              });
              print('click on help button');
              fireNotificationAnotherPerson(context, 1);
            },
            child: Container(
                width: MediaQuery.of(context).size.width / 1.5,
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
                child: Text(AppLocalizations.of(context)!.can_help,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 20, decoration: TextDecoration.none))),
          ),
          const SizedBox(
            height: 20,
          ),
          GestureDetector(
            onTap: () {
              showLoader(context);
              addHelpNotificationInFirebase(widget.notificationModel, 11, false).then((value) {
                updateList();
                dismissLoaderWithDelay();
              });
              fireNotificationAnotherPerson(context, 1);
            },
            child: Container(
                width: MediaQuery.of(context).size.width / 1.5,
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
                child: Text(AppLocalizations.of(context)!.can_not_help,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 20, decoration: TextDecoration.none))),
          ),
          const SizedBox(
            height: 10,
          )
        ],
      ),
    );
  }

  Future<void> _launchURL() async {
    double lat = widget.notificationModel.lat ?? 0;
    double lng = widget.notificationModel.lng ?? 0;
    //String googleUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

    final uri = Uri(
        scheme: "google.navigation",
        // host: '"0,0"',  {here we can put host}
        queryParameters: {'q': '$lat, $lng'});
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      debugPrint('An error occurred');
    }
  }

  Future<void> updateList() async {
    await getNotificationListGroupWise();
  }

  bool visibilityHelpButton() {
    if (widget.notificationModel.fired == 10) {
      return true;
    } else if (widget.notificationModel.fired == 11) {
      return true;
    }
    return true;
  }

  Future<void> fireNotificationAnotherPerson(BuildContext context, int call) async {
    List<GroupContactModel> list = await getGroupMembers(widget.notificationModel.groupName ?? '');
    List<String> tokenList = [];
    for (var element in list) {
      print('fireNotification group list ${element.phone}');
      if (element.phone != SharedPrefs().getValue(PrefKey.phone)) {
        String token = await getMembersToken(element.phone);
        print('token $token');
        if (token.isNotEmpty) {
          tokenList.add(token);
        }
      }
    }
    final dio = Dio();
    for (var element in tokenList) {
      print('calling api tokenList $element');
      Response response = await dio.post('https://topofstores.com/notification/push_notification.php', data: {'token': element, 'call': call});
      print('token $element and response ${response.data}');
    }
  }
}
