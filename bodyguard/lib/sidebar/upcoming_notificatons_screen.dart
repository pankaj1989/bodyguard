import 'package:bodyguard/common/button_widget.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/firebase_functions.dart';
import 'package:bodyguard/utils/notification_model.dart';
import 'package:bodyguard/utils/reminders.dart';
import 'package:flutter/material.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';

class UpcomingNotificationsScreen extends StatefulWidget {
  List<NotificationModel> notificationList = [];

  UpcomingNotificationsScreen(this.notificationList, {super.key});

  @override
  State<UpcomingNotificationsScreen> createState() => _UpcomingNotificationsScreenState();
}

class _UpcomingNotificationsScreenState extends State<UpcomingNotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(navigatorKey.currentContext!)!.upcomingNotification,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.normal),
          ),
          backgroundColor: AppColors.buttonColor,
          iconTheme: const IconThemeData(color: Colors.white),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: Container(
                  height: MediaQuery.of(context).size.height / 1.5,
                  padding: const EdgeInsets.all(30),
                  width: double.infinity,
                  child: ListView.builder(
                    itemCount: widget.notificationList.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(
                          convertStringToDateFormat(widget.notificationList[index].timestamp),
                          style: const TextStyle(fontSize: 18, color: Colors.black),
                        ),
                        subtitle: Text(
                          convertStringToTimeFormat(widget.notificationList[index].timestamp),
                          style: const TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        trailing: Switch(
                          value: widget.notificationList[index].fired == 4 ? false : true,
                          onChanged: (value) {
                            updateReminderNFirebase(widget.notificationList[index], value);
                            setState(() {
                              widget.notificationList[index].fired = value ? 0 : 4;
                            });
                          },
                          activeColor: AppColors.buttonColor,
                          inactiveThumbColor: AppColors.activateColor,
                        ),
                      );
                    },
                  )),
            ),
            const SizedBox(
              height: 20,
            ),
            ButtonWidget(
              text: AppLocalizations.of(navigatorKey.currentContext!)!.activateAll,
              onPressed: () async {
                //confirmationDialog(context);

                await stopAllAlarm().then((value) {
                  for (var element in widget.notificationList) {
                    element.fired = 0;
                  }
                  for (var element in widget.notificationList) {
                    updateReminderNFirebase(element, true);
                  }
                  setState(() {});
                });
              },
              color: AppColors.buttonColor,
              width: 200.0,
              height: 40.0,
              borderRadius: 25.0,
              textColor: Colors.white,
              fontSize: 18.0,
            ),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }
}
