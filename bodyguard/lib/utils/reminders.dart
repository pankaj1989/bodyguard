import 'dart:math';

import 'package:alarm/alarm.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

Future<void> reminderSeparate(int generateId, Timestamp timestamp, String type) async {
  if (SharedPrefs().getValue(PrefKey.alreadySetReminders) == '0') {
    SharedPrefs().putValue(PrefKey.alreadySetReminders, '1');
  }
  DateTime dateTime = timestamp.toDate();

  print('reminderSeparate Reminder time $timestamp and vibrate = ${SharedPrefs().getBoolValue(PrefKey.vibrate)}');
  final alarmSettings = AlarmSettings(
      id: generateId,
      dateTime: dateTime,
      assetAudioPath: 'assets/alarm_tone.mp3',
      loopAudio: false,
      vibrate: SharedPrefs().getBoolValue(PrefKey.vibrate),
      volume: 1,
      fadeDuration: 3.0,
      androidFullScreenIntent: true,
      notificationSettings: NotificationSettings(title: type, body: '',), warningNotificationOnKill: true);
  await Alarm.set(
    alarmSettings: alarmSettings,
  );
}

String getDate(String selectTime) {
  DateTime currentDateTime = DateTime.now();

  DateFormat format = DateFormat('MM/dd/yyyy hh:mm a');
  String currentDate = DateFormat('MM/dd/yyyy').format(currentDateTime);
  DateTime dateTime = format.parse('$currentDate $selectTime');

  String formattedDate = DateFormat('MM/dd/yyyy').format(currentDateTime);
  print('current $currentDateTime and store $dateTime');

  if (dateTime.isBefore(currentDateTime)) {
    print('before');
    DateTime tomorrowDate = dateTime.add(const Duration(days: 1));
    formattedDate = DateFormat('MM/dd/yyyy').format(tomorrowDate);
  } else {
    print('after');
    formattedDate = DateFormat('MM/dd/yyyy').format(dateTime);
  }

  return formattedDate;
}

DateTime convertStringDateToDateTime(String date, String time) {
  print('date $date and $time');
  String combinedDateTimeString = '$date $time';
  DateFormat format = DateFormat('MM/dd/yyyy hh:mm a');
  DateTime dateTime = format.parse(combinedDateTimeString);
  return dateTime;
}

List<String> printDaysBetweenDates(String startDateStr, String endDateStr) {
  // Parse the start and end date strings into DateTime objects
  DateTime startDate = DateFormat('MM/dd/yyyy').parse(startDateStr);
  DateTime endDate = DateFormat('MM/dd/yyyy').parse(endDateStr);

  // Ensure the start date is before or equal to the end date
  if (startDate.isAfter(endDate)) {
    print('Start date must be before or equal to end date.');
    return [];
  }

  // Initialize a formatter for printing dates
  final dateFormat = DateFormat('MM/dd/yyyy');

  // Iterate over the range of dates and print each one
  DateTime currentDate = startDate;
  List<String> dateList = [];
  while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
    dateList.add(dateFormat.format(currentDate));
    currentDate = currentDate.add(const Duration(days: 1));
  }
  return dateList;
}

DateTime convertStringToDateTime(String timeString) {
  // Parse the time string using the DateFormat class
  DateFormat format = DateFormat('hh:mm a');
  DateTime dateTime = format.parse(timeString);
  return dateTime;
}

String convertStringToDateTimeFormat(Timestamp timeString) {
  DateTime dateTime = timeString.toDate();
  String formattedDate = DateFormat('MM/dd/yyyy hh:mm a').format(dateTime);
  return formattedDate;
}

String convertStringToDateFormat(Timestamp timeString) {
  DateTime dateTime = timeString.toDate();
  String formattedDate = DateFormat('MM/dd/yyyy').format(dateTime);
  return formattedDate;
}

String convertStringToTimeFormat(Timestamp timeString) {
  DateTime dateTime = timeString.toDate();
  String formattedDate = DateFormat('hh:mm a').format(dateTime);
  return formattedDate;
}

int generateTimestampId() {
  int timestamp = DateTime.now().millisecondsSinceEpoch;

  // Generate a random number between 0 and 99999 (inclusive)
  int random = Random().nextInt(100000);

  // Combine the timestamp and random number
  int combinedValue = (timestamp * 100000 + random) % 100000;

  // Convert to a string with leading zeros to ensure 5 digits
  String uniqueId = combinedValue.toString().padLeft(5, '0');

  return int.tryParse(uniqueId) ?? 0;
}

Future<void> stopAllAlarm() async {
  await Alarm.stopAll();
}
