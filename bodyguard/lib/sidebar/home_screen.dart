import 'package:alarm/alarm.dart';
import 'package:bodyguard/common/button_widget.dart';
import 'package:bodyguard/sidebar/drawer_widget.dart';
import 'package:bodyguard/sidebar/upcoming_notificatons_screen.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/firebase_functions.dart';
import 'package:bodyguard/utils/group_contact_model.dart';
import 'package:bodyguard/utils/notification_model.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:bodyguard/utils/reminders.dart';
import 'package:bodyguard/utils/utils.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int alarmId = 0;
  List<NotificationModel> notificationList = [];
  Position? _currentPosition;

  int isEmgAlarm = 0;

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    checkNotificationPermission();
    if (Alarm.android) {
      checkAndroidScheduleExactAlarmPermission();
    }
    upcomingData();
    fetchReminderData();

    checkAlarmRinging();
    alarmAlreadyPlayed();

    updateToken();
  }

  @override
  Widget build(BuildContext context) {
    findCurrentLocation(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFFAF5F4),
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(navigatorKey.currentContext!)!.home,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.buttonColor,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              buildAlarmNotificationUi(context),
              const SizedBox(height: 16),
              if (notificationList.isNotEmpty) buildUpcomingList(context)
            ],
          ),
        ),
        drawer: const DrawerWidget(),
      ),
    );
  }

  void confirmationReminderDialog(BuildContext context) {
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
                    AppLocalizations.of(navigatorKey.currentContext!)!.stopNotification,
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
                          onTap: () {
                            updateReminderNFirebase(notificationList[0], notificationList[0].fired == 0 ? false : true).then((value) {
                              upcomingData();
                              Navigator.pop(context);
                            });
                          },
                          child: Image.asset(
                            'assets/like.png',
                            width: 50,
                            height: 50,
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Image.asset(
                            'assets/unlike.png',
                            width: 50,
                            height: 50,
                          ),
                        ),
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

  Widget buildAlarmNotificationUi(BuildContext context) {
    if (isEmgAlarm != 0) {
      return GestureDetector(
        onTap: () {
          if (isEmgAlarm != 0) {
            Alarm.stop(isEmgAlarm);
            setState(() => isEmgAlarm = 0);
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40),
          decoration: BoxDecoration(
            color: AppColors.buttonColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.white, size: 60),
              SizedBox(height: 16),
              Text('STOP ALARM', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Tap to stop', style: TextStyle(color: Colors.white70, fontSize: 16)),
            ],
          ),
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: [
            // Shield icon with red glow
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.buttonColor,
                boxShadow: [BoxShadow(color: AppColors.buttonColor.withOpacity(0.4), blurRadius: 20, spreadRadius: 4)],
              ),
              child: const Icon(Icons.shield_outlined, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            const Text('Are You Okay?', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            Text('Tap to confirm your safety status', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
            const SizedBox(height: 24),
            // I'm Safe / Need Help buttons
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      if (alarmId == 0) {
                        showLoader(context);
                        DateTime newDateTime = DateTime.now();
                        int generateId = generateTimestampId();
                        await addQuickNotificationFirebase(newDateTime, 'Notification', generateId, 2, currentPosition: _currentPosition);
                        dismissLoaderWithDelay();
                      } else {
                        showLoader(context);
                        await Alarm.stop(alarmId);
                        updateReminderFirebase(alarmId, 2, _currentPosition).then((value) {
                          alarmId = 0;
                          upcomingData();
                          alarmAlreadyPlayed();
                          dismissLoaderWithDelay();
                        });
                      }
                      if (mounted) {
                        showDialog(
                          context: context,
                          builder: (ctx) => Dialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 60, height: 60,
                                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2E7D32)),
                                    child: const Icon(Icons.check, color: Colors.white, size: 36),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text('Good to hear!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                                  const SizedBox(height: 8),
                                  Text('We\'re glad you\'re safe. Stay protected!', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14)),
                                      child: const Text('OK', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.thumb_up, color: Colors.white, size: 32),
                          SizedBox(height: 8),
                          Text("I'm Safe", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      if (alarmId == 0) {
                        int generateId = generateTimestampId();
                        setState(() => isEmgAlarm = generateId);
                        showLoader(context);
                        DateTime newDateTime = DateTime.now();
                        await addQuickNotificationFirebase(newDateTime, 'Notification', generateId, 3, currentPosition: _currentPosition);
                        dismissLoaderWithDelay();
                      } else {
                        showLoader(context);
                        await Alarm.stop(alarmId);
                        updateReminderFirebase(alarmId, 3, _currentPosition).then((value) {
                          alarmId = 0;
                          upcomingData();
                          alarmAlreadyPlayed();
                          dismissLoaderWithDelay();
                        });
                      }
                      fireNotificationAnotherPerson(context, 1);
                    },
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.buttonColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.thumb_down, color: Colors.white, size: 32),
                          SizedBox(height: 8),
                          Text('Need Help', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Info text
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
              child: const Text(
                'If you need help, an alarm will sound and emergency contacts will be notified',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> fireNotificationAnotherPerson(BuildContext context, int call) async {
    print('checking fireNotificationAnotherPerson');
    String userId = SharedPrefs().getValue(PrefKey.userId);

    List<GroupContactModel> list = await getFirebaseContact(userId);
    List<String> tokenList = [];
    for (var element in list) {
      print('FirebaseContact ${element.phone}');
      String token = await getMembersToken(element.phone);
      print('Protector number ${element.phone} and token is $token');
      if (token.isNotEmpty) {
        tokenList.add(token);
      }
    }
    final dio = Dio();
    for (var element in tokenList) {
      Response response = await dio.post('https://topofstores.com/notification/push_notification.php', data: {'token': element, 'call': call});
      print('token $element and response ${response.data}');
    }
  }

  Widget buildUpcomingList(BuildContext context) {
    return Container(
      //margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(10),
      alignment: Alignment.topCenter,
      width: MediaQuery.of(context).size.width - 50,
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
        children: [
          Visibility(
            visible: notificationList.length > 1 ? true : false,
            child: Container(
              width: double.infinity,
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    CupertinoPageRoute(builder: (context) => UpcomingNotificationsScreen(notificationList)),
                  );
                },
                child: Text(
                  textAlign: TextAlign.start,
                  AppLocalizations.of(navigatorKey.currentContext!)!.viewAll,
                  style: const TextStyle(
                    decoration: TextDecoration.underline,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            width: double.infinity,
            child: Text(
              'Upcoming Notifications',
              style: TextStyle(
                fontSize: 18,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Image.asset(
                  'assets/quick_notification.png',
                  width: 20,
                  height: 20,
                ),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  convertStringToDateTimeFormat(notificationList[0].timestamp),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          ButtonWidget(
            text: notificationList[0].fired == 0
                ? AppLocalizations.of(navigatorKey.currentContext!)!.stop
                : AppLocalizations.of(navigatorKey.currentContext!)!.start,
            onPressed: () {
              confirmationReminderDialog(context);
            },
            color: AppColors.buttonColor,
            width: 200.0,
            height: 40.0,
            borderRadius: 25.0,
            textColor: Colors.white,
            fontSize: 18.0,
          ),
          const SizedBox(
            height: 10,
          ),
        ],
      ),
    );
  }

  Future<void> fetchReminderData() async {
    if (SharedPrefs().getValue(PrefKey.alreadySetReminders) == '0' || SharedPrefs().getValue(PrefKey.alreadySetReminders).isEmpty) {
      await getReminderList();
    }
    //if already done and didn't response, then it should display dialog
  }

  Future<void> upcomingData() async {
    notificationList = await upcomingNotificationList();
    setState(() {});
  }

  Future<void> checkAlarmRinging() async {
    Alarm.ringStream.stream.listen(
      (alarmSettings) async {
        print('calling alarm');

        bool reminderFlag = await checkReminderRinging(alarmSettings.id);
        if (reminderFlag) {
          setState(() {
            alarmId = alarmSettings.id;
          });
        }
      },
    );
  }

  Future<void> alarmAlreadyPlayed() async {
    if(!mounted) {
      showLoader(context);
    }
    NotificationModel? model = await checkAlarmAlreadyPlayed();
    if (model != null) {
      setState(() {
        alarmId = model.id;
      });
      dismissLoaderWithDelay();
    }
  }

  Future<void> findCurrentLocation(BuildContext context) async {
    final hasPermission = await _handleLocationPermission(context);
    if (!hasPermission) return;
    await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high).then((Position position) {
      setState(() => _currentPosition = position);
    }).catchError((e) {
      debugPrint(e);
    });
  }

  Future<bool> _handleLocationPermission(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location services are disabled. Please enable the services')));
      return false;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are denied')));
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Location permissions are permanently denied, we cannot request permissions.')));
      return false;
    }
    return true;
  }

  Future<void> checkAndroidScheduleExactAlarmPermission() async {
    final status = await Permission.scheduleExactAlarm.status;
    alarmPrint('Schedule exact alarm permission: $status.');
    if (status.isDenied) {
      alarmPrint('Requesting schedule exact alarm permission...');
      final res = await Permission.scheduleExactAlarm.request();
      alarmPrint(
        'Schedule exact alarm permission ${res.isGranted ? '' : 'not'} granted',
      );
    }
  }

  Future<void> checkNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      alarmPrint('Requesting notification permission...');
      final res = await Permission.notification.request();
      alarmPrint(
        'Notification permission ${res.isGranted ? '' : 'not '}granted',
      );
    }
  }
}
