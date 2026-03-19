import 'dart:math';

import 'package:alarm/alarm.dart';
import 'package:bodyguard/utils/group_contact_model.dart';
import 'package:bodyguard/utils/notification_model.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:bodyguard/utils/reminders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

String generateRandomGroupName() {
  const String characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  Random random = Random();
  String groupName = '';
  for (int i = 0; i < 6; i++) {
    int randomIndex = random.nextInt(characters.length);
    groupName += characters[randomIndex];
  }
  return groupName;
}

Future<void> addUserToFirestore(String name, String email, String password, String phone, String countryCode, String language, String token) async {
  String uniqueGroupName = generateRandomGroupName();

  var data = {
    'name': name,
    'email': email,
    'password': password,
    'phone': phone,
    'countryCode': countryCode,
    'Language': language,
    'token': token,
    'unique_group_name': uniqueGroupName
  };
  print('addUserData $data');
  await FirebaseFirestore.instance.collection('users').add(data);
}

Future<void> updateToken() async {
  String token = await getToken();
  String userId = SharedPrefs().getValue(PrefKey.userId);
  String groupId = SharedPrefs().getValue(PrefKey.uniqueGroupName);
  String name = SharedPrefs().getValue(PrefKey.name);
  String phone = SharedPrefs().getValue(PrefKey.phone);
  String countryCode = SharedPrefs().getValue(PrefKey.countryCode);
  String email = SharedPrefs().getValue(PrefKey.email);
  String language = SharedPrefs().getValue(PrefKey.language);

  print('Update token $token');

  var data = {
    'name': name,
    'email': email,
    'phone': phone,
    'countryCode': countryCode,
    'Language': language,
    'token': token,
    'unique_group_name': groupId
  };
  DocumentReference<Map<String, dynamic>> userDocument = FirebaseFirestore.instance.collection('users').doc(userId);
  await userDocument.update(data);
}

Future<void> updateUserToFirestore(String name, String email, String phone, String countryCode, String language, String token) async {
  String userId = SharedPrefs().getValue(PrefKey.userId);
  String groupId = SharedPrefs().getValue(PrefKey.uniqueGroupName);
  var data = {
    'name': name,
    'email': email,
    'phone': phone,
    'countryCode': countryCode,
    'Language': language,
    'token': token,
    'unique_group_name': groupId
  };
  print('data $data and userId $userId');
  DocumentReference<Map<String, dynamic>> userDocument = FirebaseFirestore.instance.collection('users').doc(userId);
  await userDocument.update(data);
}

Future<bool> isEmailAlready(String email) async {
  QuerySnapshot<Map<String, dynamic>> emailQuery = await FirebaseFirestore.instance.collection('users').where('email', isEqualTo: email).get();
  return emailQuery.size > 0;
}

Future<bool> isPhoneAlready(String phone) async {
  QuerySnapshot<Map<String, dynamic>> phoneQuery = await FirebaseFirestore.instance.collection('users').where('phone', isEqualTo: phone).get();
  return phoneQuery.size > 0;
}

Future<String> getToken() async {
  String? token = await FirebaseMessaging.instance.getToken();
  SharedPrefs().putValue(PrefKey.token, token ?? '');
  print('FCM Token: $token');
  return token ?? SharedPrefs().getValue(PrefKey.token);
}

Future<bool> presentCredentials(String email, String phone, String password) async {
  if (email.isNotEmpty) {
    QuerySnapshot<Map<String, dynamic>> query =
        await FirebaseFirestore.instance.collection('users').where('email', isEqualTo: email).where('password', isEqualTo: password).get();
    return query.size > 0;
  } else if (phone.isNotEmpty) {
    QuerySnapshot<Map<String, dynamic>> query =
        await FirebaseFirestore.instance.collection('users').where('phone', isEqualTo: phone).where('password', isEqualTo: password).get();
    return query.size > 0;
  } else {
    return false;
  }
}

Future<QueryDocumentSnapshot<Map<String, dynamic>>?> getUserData(String email, String phone, String password) async {
  if (email.isNotEmpty) {
    QuerySnapshot<Map<String, dynamic>> query =
        await FirebaseFirestore.instance.collection('users').where('email', isEqualTo: email).where('password', isEqualTo: password).get();
    return query.docs[0];
  } else if (phone.isNotEmpty) {
    QuerySnapshot<Map<String, dynamic>> query =
        await FirebaseFirestore.instance.collection('users').where('phone', isEqualTo: phone).where('password', isEqualTo: password).get();
    return query.docs[0];
  } else {
    return null;
  }
}

Future<void> addRemindersFirebase(
    String selectTime, String selectDate, String userId, int generateId, DateTime? startDate, DateTime? endDate, String type) async {
  var data = {
    'time': selectTime,
    'date': selectDate,
    'userId': userId,
    'id': generateId,
    'start_date': startDate != null ? DateFormat.yMd().format(startDate) : '',
    'end_date': endDate != null ? DateFormat.yMd().format(endDate) : '',
    'type': type
  };
  print('addRemindersFirebase $data');
  await FirebaseFirestore.instance.collection('notifications').add(data);
}

Future<void> addReminderList(
    String selectTime, String selectDate, String userId, int generateId, DateTime? startDate, DateTime? endDate, String type) async {
  //fired = 0(Not fired), 1 (fired), 2 (positive by user), 3(negative by user), 4 = display as toggle off,
  // fired = 10 (Protect can help), 11 (Protector can't help),
  DateTime dateTime = DateTime.now();
  var userId = SharedPrefs().getValue(PrefKey.userId);
  if (selectDate.isNotEmpty) {
    String startDateStr = DateFormat.yMd().format(startDate!);
    String endDateStr = DateFormat.yMd().format(endDate!);
    List<String> days = printDaysBetweenDates(startDateStr, endDateStr);
    for (var element in days) {
      dateTime = convertStringDateToDateTime(element, selectTime);
      var data = {'timestamp': dateTime, 'id': generateId, 'type': type, 'fired': 0, 'userId': userId};
      await FirebaseFirestore.instance.collection('all_notification').add(data);
    }
  } else {
    dateTime = convertStringDateToDateTime(getDate(selectTime), selectTime);
    var data = {'timestamp': dateTime, 'id': generateId, 'type': type, 'fired': 0, 'userId': userId};
    await FirebaseFirestore.instance.collection('all_notification').add(data);
  }
}

Future<void> addQuickNotificationFirebase(DateTime dateTime, String type, int generateId, int fired, {Position? currentPosition}) async {
  //fired = 0(Not fired), 1 (fired), 2 (positive), 3(negative)
  var userId = SharedPrefs().getValue(PrefKey.userId);
  String userName = SharedPrefs().getValue(PrefKey.name);
  String groupName = SharedPrefs().getValue(PrefKey.uniqueGroupName);

  if (currentPosition != null) {
    var data = {
      'timestamp': dateTime,
      'id': generateId,
      'type': type,
      'fired': fired,
      'userId': userId,
      'lat': currentPosition.latitude,
      'lng': currentPosition.longitude,
      'userName': userName,
      'unique_group_name': groupName,
    };
    await FirebaseFirestore.instance.collection('all_notification').add(data);
    if (fired != 2) {
      reminderSeparate(generateId, Timestamp.fromDate(dateTime), type);
    }
  } else {
    var data = {
      'timestamp': dateTime,
      'id': generateId,
      'type': type,
      'fired': fired,
      'userId': userId,
      'userName': userName,
      'unique_group_name': groupName,
    };
    await FirebaseFirestore.instance.collection('all_notification').add(data);
    reminderSeparate(generateId, Timestamp.fromDate(dateTime), type);
  }
}

Future<void> getReminderList() async {
  print('call getReminderList');
  await Alarm.stopAll();
  QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await FirebaseFirestore.instance.collection('all_notification').where('fired', isEqualTo: 0).get();

  List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;

  print('querySnapshot ${querySnapshot.docs.length}');

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    Timestamp timestamp = data['timestamp'];
    DateTime dateTimeFromFirestore = timestamp.toDate();
    DateTime currentDateTime = DateTime.now();
    if (dateTimeFromFirestore.isAfter(currentDateTime)) {
      print('object $timestamp');
      print('id ${data['id']} timestamp ${data['timestamp']} type ${data['type']}');
      reminderSeparate(data['id'], data['timestamp'], data['type']);
    } else {
      print('before time');
    }
  }

  /*await Alarm.stopAll();
  QuerySnapshot<Map<String, dynamic>> querySnapshot = await FirebaseFirestore.instance.collection('notifications').get();

  List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;

    String selectTime = data['time'];
    int generateId = data['id'];
    if (data['date'].toString().isEmpty) {
      reminder(selectTime, '', generateId, null, null);
    } else {
      DateTime startDate = convertStringDateToDateTime(data['start_date'], data['time']);
      DateTime endDate = convertStringDateToDateTime(data['end_date'], data['time']);
      reminder(selectTime, data['date'], generateId, startDate, endDate);
    }
  }*/
}

Future<List<NotificationModel>> upcomingNotificationList() async {
  QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await FirebaseFirestore.instance.collection('all_notification').where('fired', whereIn: [0, 4]).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;
  List<NotificationModel> notificationList = [];

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    Timestamp timestamp = data['timestamp'];
    DateTime dateTimeFromFirestore = timestamp.toDate();
    DateTime currentDateTime = DateTime.now();
    if (dateTimeFromFirestore.isAfter(currentDateTime)) {
      print('object $timestamp');
      print('id ${data['id']} timestamp ${data['timestamp']} type ${data['type']}');
      NotificationModel model = NotificationModel(fired: data['fired'], type: data['type'], id: data['id'], timestamp: data['timestamp']);
      notificationList.add(model);
    } else {
      print('before time');
    }
  }
  return notificationList;
}

Future<NotificationModel?> checkAlarmAlreadyPlayed() async {
  QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await FirebaseFirestore.instance.collection('all_notification').where('fired', whereIn: [0]).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;
  NotificationModel? model;
  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    model = NotificationModel(fired: data['fired'], type: data['type'], id: data['id'], timestamp: data['timestamp']);
    break;
  }
  return model;
}

Future<void> addContactFirebase(List<GroupContactModel> contact, String userId) async {
  String userId = SharedPrefs().getValue(PrefKey.userId);
  List<GroupContactModel> alreadyContactList = await getFirebaseContact(userId);

  String groupName = SharedPrefs().getValue(PrefKey.uniqueGroupName);
  String userName = SharedPrefs().getValue(PrefKey.name);
  String userNumber = SharedPrefs().getValue(PrefKey.phone);

  for (var element in contact) {
    bool duplicate = false;
    for (var item in alreadyContactList) {
      if (item.phone == element.phone) {
        duplicate = true;
        break;
      }
    }
    if (!duplicate) {
      String number = element.phone.length > 8 ? element.phone.substring(element.phone.length - 8) : element.phone;

      Map<String, dynamic> data = {
        'app_user_name': userName,
        'app_user_number': userNumber,
        'name': element.name,
        'phone': element.phone,
        'phone1': number,
        'userId': element.userId,
        'unique_group_name': groupName,
      };
      await FirebaseFirestore.instance.collection('groups').add(data);
    }
  }
}

Future<List<GroupContactModel>> getFirebaseContact(String userId) async {
  QuerySnapshot<Map<String, dynamic>> contactQuery = await FirebaseFirestore.instance.collection('groups').where('userId', isEqualTo: userId).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = contactQuery.docs;
  List<GroupContactModel> contactList = [];
  print('getFirebaseContact ${documents.length}');

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    contactList.add(GroupContactModel(name: data['name'], phone: data['phone'], phone1: data['phone1'], userId: data['userId']));
  }
  return contactList;
}

Future<dynamic> deleteContact(List<GroupContactModel> contactList, int index) async {
  String name = contactList[index].name;
  String number = contactList[index].phone;
  String id = contactList[index].userId;
  QuerySnapshot<Map<String, dynamic>> contactQuery = await FirebaseFirestore.instance
      .collection('groups')
      .where('userId', isEqualTo: id)
      .where('name', isEqualTo: name)
      .where('phone', isEqualTo: number)
      .get();

  for (QueryDocumentSnapshot<Map<String, dynamic>> document in contactQuery.docs) {
    await document.reference.delete();
  }
}

Future<void> updateReminderNFirebase(NotificationModel model, bool fired) async {
  QuerySnapshot<Map<String, dynamic>> updateNotification =
      await FirebaseFirestore.instance.collection('all_notification').where('id', isEqualTo: model.id).get();

  for (QueryDocumentSnapshot<Map<String, dynamic>> doc in updateNotification.docs) {
    await FirebaseFirestore.instance.collection('all_notification').doc(doc.id).update({
      'fired': fired ? 0 : 4,
    });
  }

  if (fired) {
    reminderSeparate(model.id, model.timestamp, model.type);
  } else {
    await Alarm.stop(model.id);
  }
}

Future<bool> checkReminderRinging(int id) async {
  QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await FirebaseFirestore.instance.collection('all_notification').where('id', isEqualTo: id).where('fired', isEqualTo: 0).get();

  if (querySnapshot.docs.isEmpty) {
    return false;
  } else {
    return true;
  }
}

Future<void> updateReminderFirebase(int id, int fired, Position? currentPosition) async {
  QuerySnapshot<Map<String, dynamic>> updateNotification =
      await FirebaseFirestore.instance.collection('all_notification').where('id', isEqualTo: id).get();
  String groupName = SharedPrefs().getValue(PrefKey.uniqueGroupName);
  String username = SharedPrefs().getValue(PrefKey.name);
  double? lat = currentPosition?.latitude;
  double? lng = currentPosition?.longitude;
  for (QueryDocumentSnapshot<Map<String, dynamic>> doc in updateNotification.docs) {
    await FirebaseFirestore.instance
        .collection('all_notification')
        .doc(doc.id)
        .update({'fired': fired, "groupName": groupName, "userName": username, "lat": lat, "lng": lng});
  }
}

Future<String> getPassword(String countryCode, String phone) async {
  QuerySnapshot<Map<String, dynamic>> contact =
      await FirebaseFirestore.instance.collection('users').where('phone', isEqualTo: phone).where('countryCode', isEqualTo: countryCode).get();
  String password = '';
  List<DocumentSnapshot<Map<String, dynamic>>> documents = contact.docs;
  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    password = data['password'];
  }
  return password;
}

Future<String> getMembersToken(String phone) async {
  String normalizedPhone = phone.replaceAll(RegExp(r'^\+91|^0'), '');
  String number = normalizedPhone.replaceAll(RegExp(r'^\+45'), '');
  print('normalizedPhone $number');
  QuerySnapshot<Map<String, dynamic>> groupMember = await FirebaseFirestore.instance.collection('protector').where('phone', isEqualTo: number).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = groupMember.docs;
  String token = '';
  print('total GetMembers ${documents.length}');
  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    token = data['token'];
  }
  return token;
}
