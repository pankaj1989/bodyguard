import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  //1 (fired) not update in firebase
  //fired = 0(Not fired), 1 (fired), 2 (positive by user), 3(negative by user), 4 = display as toggle off
  int fired;
  int id;
  Timestamp timestamp;
  String type;

  NotificationModel({required this.fired, required this.id, required this.timestamp, required this.type});

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(fired: map['fired'] ?? '', id: map['id'] ?? '', timestamp: map['timestamp'] ?? '', type: map['type'] ?? '');
  }

  Map<String, dynamic> toMap() {
    return {'fired': fired, 'id': id, 'timestamp': timestamp, 'type': type};
  }
}
