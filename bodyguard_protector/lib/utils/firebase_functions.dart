import 'dart:math';

import 'package:bodyguard_protector/utils/group_contact_model.dart';
import 'package:bodyguard_protector/utils/notification_model.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:bodyguard_protector/utils/utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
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
  var data = {
    'name': name,
    'email': email,
    'password': password,
    'phone': phone,
    'countryCode': countryCode,
    'Language': language,
    'token': token,
  };
  print('addUserData $data');
  await FirebaseFirestore.instance.collection('protector').add(data);
}

Future<void> updateToken() async {
  String token = await getToken();
  String userId = SharedPrefs().getValue(PrefKey.userId);
  String name = SharedPrefs().getValue(PrefKey.name);
  String phone = SharedPrefs().getValue(PrefKey.phone);
  String countryCode = SharedPrefs().getValue(PrefKey.countryCode);
  String email = SharedPrefs().getValue(PrefKey.email);
  String language = SharedPrefs().getValue(PrefKey.language);

  print('Update token $token');

  var data = {'name': name, 'email': email, 'phone': phone, 'countryCode': countryCode, 'Language': language, 'token': token};
  DocumentReference<Map<String, dynamic>> userDocument = FirebaseFirestore.instance.collection('protector').doc(userId);
  await userDocument.update(data);
}

Future<void> updateUserToFirestore(String name, String email, String phone, String countryCode, String language, String token) async {
  String userId = SharedPrefs().getValue(PrefKey.userId);
  var data = {
    'name': name,
    'email': email,
    'phone': phone,
    'countryCode': countryCode,
    'Language': language,
    'token': token,
  };
  print('data $data and userId $userId');
  DocumentReference<Map<String, dynamic>> userDocument = FirebaseFirestore.instance.collection('protector').doc(userId);
  await userDocument.update(data);
}

Future<bool> isEmailAlready(String email) async {
  QuerySnapshot<Map<String, dynamic>> emailQuery = await FirebaseFirestore.instance.collection('protector').where('email', isEqualTo: email).get();
  return emailQuery.size > 0;
}

Future<bool> isPhoneAlready(String phone) async {
  QuerySnapshot<Map<String, dynamic>> phoneQuery = await FirebaseFirestore.instance.collection('protector').where('phone', isEqualTo: phone).get();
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
        await FirebaseFirestore.instance.collection('protector').where('email', isEqualTo: email).where('password', isEqualTo: password).get();
    return query.size > 0;
  } else if (phone.isNotEmpty) {
    QuerySnapshot<Map<String, dynamic>> query =
        await FirebaseFirestore.instance.collection('protector').where('phone', isEqualTo: phone).where('password', isEqualTo: password).get();
    return query.size > 0;
  } else {
    return false;
  }
}

Future<QueryDocumentSnapshot<Map<String, dynamic>>?> getUserData(String email, String phone, String password) async {
  if (email.isNotEmpty) {
    QuerySnapshot<Map<String, dynamic>> query =
        await FirebaseFirestore.instance.collection('protector').where('email', isEqualTo: email).where('password', isEqualTo: password).get();
    return query.docs[0];
  } else if (phone.isNotEmpty) {
    QuerySnapshot<Map<String, dynamic>> query =
        await FirebaseFirestore.instance.collection('protector').where('phone', isEqualTo: phone).where('password', isEqualTo: password).get();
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

Future<List<NotificationModel>> getNotifications(String? groupName, List<int> ids, {List<String>? groups}) async {
  print('groupName $groupName and ids $ids groups $groups');
  QuerySnapshot<Map<String, dynamic>> querySnapshot;
  if (groupName != null) {
    querySnapshot = await FirebaseFirestore.instance
        .collection('all_notification')
        .where('fired', whereIn: ids)
        .where('unique_group_name', isEqualTo: groupName)
        .where('type', isEqualTo: 'Notification')
        .get();

    List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;
    List<NotificationModel> notificationList = [];

    for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
      Map<String, dynamic> data = document.data()!;
      print('parentId ${data['parent_id']}');
      NotificationModel model = NotificationModel(
          fired: data['fired'],
          type: data['type'],
          id: data['id'],
          parent_id: data['parent_id'],
          timestamp: data['timestamp'],
          groupName: data['unique_group_name'],
          userName: data['userName'],
          protector: data['protector'],
          help: data['help'],
          lat: data['lat'],
          lng: data['lng']);
      notificationList.add(model);
    }
    // Rearrange the list in descending order based on timestamp
    rearrangeList(notificationList);

    return notificationList.toList();
  }
  else if (groups != null && groups.isNotEmpty) {
    print('groups not null and groups $groups');
    //get all notification
    querySnapshot =
        await FirebaseFirestore.instance.collection('all_notification').where('fired', whereIn: ids).where('type', isEqualTo: 'Notification').get();

    // check protect groups notification only shows
    // Fetch documents matching 'unique_group_name' field
    QuerySnapshot<Map<String, dynamic>> querySnapshot2 = await FirebaseFirestore.instance
        .collection('all_notification')
        .where('unique_group_name', whereIn: groups)
        .where('type', isEqualTo: 'Notification')
        .get();

    // Create a set of unique_group_names for fast lookup
    Set<String> groupNamesSet = querySnapshot2.docs.map((doc) => doc.data()['unique_group_name'].toString()).toSet();

    // Combine results and only keep those in the specified groups
    List<DocumentSnapshot<Map<String, dynamic>>> filteredDocs = querySnapshot.docs.where((doc) {
      Map<String, dynamic> data = doc.data();
      return groupNamesSet.contains(data['unique_group_name']);
    }).toList();

    /*querySnapshot = await FirebaseFirestore.instance
        .collection('all_notification')
        .where('fired', whereIn: ids)
        //.where('unique_group_name', whereIn: groups)
        .where('type', isEqualTo: 'Notification')
        .get();

    List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;*/
    List<NotificationModel> notificationList = [];

    for (DocumentSnapshot<Map<String, dynamic>> document in filteredDocs) {
      Map<String, dynamic> data = document.data()!;
      print('parentId ${data['parent_id']}');
      NotificationModel model = NotificationModel(
          fired: data['fired'],
          type: data['type'],
          id: data['id'],
          parent_id: data['parent_id'],
          timestamp: data['timestamp'],
          groupName: data['unique_group_name'],
          userName: data['userName'],
          protector: data['protector'],
          help: data['help'],
          lat: data['lat'],
          lng: data['lng']);
      notificationList.add(model);
    }


    // Rearrange the list in descending order based on timestamp
    rearrangeList(notificationList);
    return notificationList.toList();
  }
  else {
    /*querySnapshot =
        await FirebaseFirestore.instance.collection('all_notification').where('fired', whereIn: ids).where('type', isEqualTo: 'Notification').get();
    List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;
    List<NotificationModel> notificationList = [];

    for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
      Map<String, dynamic> data = document.data()!;
      NotificationModel model = NotificationModel(
          fired: data['fired'],
          type: data['type'],
          id: data['id'],
          parent_id: data['parent_id'],
          timestamp: data['timestamp'],
          groupName: data['unique_group_name'],
          userName: data['userName'],
          protector: data['protector'],
          help: data['help'],
          lat: data['lat'],
          lng: data['lng']);
      notificationList.add(model);
    }
    return notificationList.reversed.toList();*/
    return [];
  }
}
void rearrangeList(List<NotificationModel> notificationList) {
  // Sorting the list based on the timestamp field in descending order
  notificationList.sort((a, b) => b.timestamp.compareTo(a.timestamp));
}

Future<List<NotificationModel>> getHelpNotifications(String? groupName, List<int> ids, int? parentId) async {
  print('groupName $groupName and ids $ids and parentId $parentId');
  QuerySnapshot<Map<String, dynamic>> querySnapshot;
  querySnapshot = await FirebaseFirestore.instance
      .collection('all_notification')
      .where('fired', whereIn: ids)
      .where('parent_id', isEqualTo: parentId)
      .where('type', isEqualTo: 'Notification')
      .get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = querySnapshot.docs;
  List<NotificationModel> notificationList = [];

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;

    NotificationModel model = NotificationModel(
        fired: data['fired'],
        type: data['type'],
        id: data['id'],
        parent_id: data['parent_id'],
        timestamp: data['timestamp'],
        groupName: data['unique_group_name'],
        userName: data['userName'],
        protector: data['protector'],
        help: data['help'],
        lat: data['lat'],
        lng: data['lng']);
    notificationList.add(model);
  }
  return notificationList.reversed.toList();
}

Future<void> addContactFirebase(List<GroupContactModel> contact, String userId) async {
  for (var element in contact) {
    Map<String, dynamic> data = {'name': element.name, 'phone': element.phone, 'userId': element.userId};
    await FirebaseFirestore.instance.collection('groups').add(data);
    print('addContactFirebase $data');
  }
}

Future<List<GroupContactModel>> getFirebaseContact(String userId) async {
  QuerySnapshot<Map<String, dynamic>> contactQuery = await FirebaseFirestore.instance.collection('groups').where('userId', isEqualTo: userId).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = contactQuery.docs;
  List<GroupContactModel> contactList = [];
  print('getFirebaseContact ${documents.length}');

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    contactList.add(GroupContactModel(
      name: data['name'],
      phone: data['phone'],
      userId: data['userId'],
      uniqueGroupName: data['uniqueGroupName'],
      appUserName: data['app_user_name'],
      appUserNumber: data['app_user_number'],
    ));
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

Future<bool> checkReminderRinging(int id) async {
  QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await FirebaseFirestore.instance.collection('all_notification').where('id', isEqualTo: id).where('fired', isEqualTo: 0).get();

  if (querySnapshot.docs.isEmpty) {
    return false;
  } else {
    return true;
  }
}

Future<void> addHelpNotificationInFirebase(NotificationModel notificationModel, int fired, bool help) async {
  QuerySnapshot<Map<String, dynamic>> updateNotification =
      await FirebaseFirestore.instance.collection('all_notification').where('id', isEqualTo: notificationModel.id).get();

  List<DocumentSnapshot<Map<String, dynamic>>> documents = updateNotification.docs;
  int id = generateTimestampId();

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    var model = {
      'fired': fired,
      'type': data['type'],
      'id': id,
      'parent_id': data['id'],
      'timestamp': data['timestamp'],
      'unique_group_name': data['unique_group_name'],
      'userName': data['userName'],
      'protector': SharedPrefs().getValue(PrefKey.name),
      'help': help
    };
    await FirebaseFirestore.instance.collection('all_notification').add(model);
  }
}

Future<List<GroupContactModel>> getGroupsWhichAddedEmergency(String phone) async {
  print('getGroupsWhichAddedEmergency $phone');
  String number = phone.length > 8 ? phone.substring(phone.length - 8) : phone;
  QuerySnapshot<Map<String, dynamic>> contactQuery = await FirebaseFirestore.instance.collection('groups').where('phone1', isEqualTo: number).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = contactQuery.docs;
  List<GroupContactModel> contactList = [];
  print('phone $phone');

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    contactList.add(GroupContactModel(
      name: data['name'],
      phone: data['phone'],
      userId: data['userId'],
      uniqueGroupName: data['unique_group_name'],
      appUserName: data['app_user_name'],
      appUserNumber: data['app_user_number'],
    ));
  }
  return contactList;
}

Future<List<GroupContactModel>> getGroupMembers(String groupName) async {
  print('groupName $groupName');
  QuerySnapshot<Map<String, dynamic>> groupMember =
      await FirebaseFirestore.instance.collection('groups').where('unique_group_name', isEqualTo: groupName).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = groupMember.docs;
  List<GroupContactModel> contactList = [];

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    contactList.add(GroupContactModel(
      name: data['name'],
      phone: data['phone'],
      userId: data['userId'],
      uniqueGroupName: data['unique_group_name'],
      appUserName: data['app_user_name'],
      appUserNumber: data['app_user_number'],
    ));
  }
  return contactList;
}

Future<String> getPassword(String countryCode, String phone) async {
  QuerySnapshot<Map<String, dynamic>> contact =
  await FirebaseFirestore.instance.collection('protector').where('phone', isEqualTo: phone).where('countryCode', isEqualTo: countryCode).get();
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
  QuerySnapshot<Map<String, dynamic>> groupMember = await FirebaseFirestore.instance.collection('protector').where('phone', isEqualTo: number).get();
  List<DocumentSnapshot<Map<String, dynamic>>> documents = groupMember.docs;
  String token = '';
  print('groupMember => size ${documents.length}');

  for (DocumentSnapshot<Map<String, dynamic>> document in documents) {
    Map<String, dynamic> data = document.data()!;
    print('getMembersToken => phone ${data['phone']}');
    token = data['token'];
  }
  return token;
}
