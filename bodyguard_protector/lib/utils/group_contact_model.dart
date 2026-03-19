class GroupContactModel {
  String name;
  String phone;
  String userId;
  String uniqueGroupName;
  String appUserName;
  String appUserNumber;

  // Constructor
  GroupContactModel(
      {required this.name,
      required this.phone,
      required this.userId,
      required this.uniqueGroupName,
      required this.appUserName,
      required this.appUserNumber});

  // Factory method to create a UserModel from a map (e.g., Firebase document data)
  factory GroupContactModel.fromMap(Map<String, dynamic> map) {
    return GroupContactModel(
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        userId: map['userId'] ?? '',
        uniqueGroupName: map['unique_group_name'] ?? '',
        appUserName: map['app_user_name'],
        appUserNumber: map['app_user_number']);
  }

  // Method to convert the UserModel to a map (e.g., for saving to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'userId': userId,
      'unique_group_name': uniqueGroupName,
      'app_user_name': appUserName,
      'app_user_number': appUserNumber
    };
  }
}
