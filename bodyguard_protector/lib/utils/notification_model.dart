import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  //1 (fired) not update in firebase
  //fired = 0(Not fired), 1 (fired), 2 (positive by user), 3(negative by user), 4 = display as toggle off
  int fired;
  int id;
  int? parent_id;
  Timestamp timestamp;
  String type;

  String? groupName;
  String? userName;
  String? protector;
  bool? help;

  double? lat;
  double? lng;


  NotificationModel(
      {required this.fired,
      required this.id,
      required this.timestamp,
      required this.type,
      this.userName,
      this.groupName,
      this.protector,
      this.help,
      this.lat,
      this.lng, this.parent_id});

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
        fired: map['fired'] ?? '',
        id: map['id'] ?? '',
        parent_id: map['parent_id'] ?? '',
        timestamp: map['timestamp'] ?? '',
        type: map['type'] ?? '',
        groupName: map['unique_group_name'] ?? '',
        userName: map['userName'] ?? '',
        protector: map['protector'] ?? '',
        help: map['help'] ?? '',
        lat: map['lat'] ?? 0,
        lng: map['lng'] ?? 0);
  }

  Map<String, dynamic> toMap() {
    return {
      'fired': fired,
      'id': id,
      'parent_id': parent_id,
      'timestamp': timestamp,
      'type': type,
      'unique_group_name': groupName,
      'userName': userName,
      'protector': protector,
      'help': help,
      'lat': lat,
      'lng': lng
    };
  }
}
