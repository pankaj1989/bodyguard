class GroupContactModel {
  String name;
  String phone;
  String phone1;
  String userId;

  // Constructor
  GroupContactModel({
    required this.name,
    required this.phone,
    required this.phone1,
    required this.userId,
  });

  // Factory method to create a UserModel from a map (e.g., Firebase document data)
  factory GroupContactModel.fromMap(Map<String, dynamic> map) {
    return GroupContactModel(
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      phone1: map['phone1'] ?? '',
      userId: map['userId'] ?? '',
    );
  }

  // Method to convert the UserModel to a map (e.g., for saving to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'phone1': phone1,
      'userId': userId,
    };
  }
}
