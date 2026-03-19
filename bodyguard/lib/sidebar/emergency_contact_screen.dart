import 'package:bodyguard/common/button_widget.dart';
import 'package:bodyguard/common/gradient_background_widget.dart';
import 'package:bodyguard/sidebar/home_screen.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/firebase_functions.dart';
import 'package:bodyguard/utils/group_contact_model.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:bodyguard/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';

class EmergencyContactScreen extends StatefulWidget {
  const EmergencyContactScreen({super.key});

  @override
  State<EmergencyContactScreen> createState() => _EmergencyContactScreenState();
}

class _EmergencyContactScreenState extends State<EmergencyContactScreen> {
  List<GroupContactModel> contactList = [];
  late FToast fToast;

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();

    fToast = FToast();
    fToast.init(context);

    getContacts();
  }

  @override
  Widget build(BuildContext context) {
    String uniqueGroupName = SharedPrefs().getValue(PrefKey.uniqueGroupName);
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F4),
      appBar: AppBar(
        title: const Text('Emergency Contact', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.buttonColor,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Group ID card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Group ID', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 4),
                  Text('Share this ID with family and friends', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                          child: Text(uniqueGroupName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          // Copy to clipboard
                          positiveMessageToast('Group ID copied!', fToast);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(color: AppColors.buttonColor, borderRadius: BorderRadius.circular(12)),
                          child: const Text('Copy', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Add contact button
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (await FlutterContacts.requestPermission()) {
                    final contact = await FlutterContacts.openExternalPick();
                    if (contact != null) {
                      final fullContact = await FlutterContacts.getContact(contact.id, withProperties: true);
                      if (fullContact != null && fullContact.phones.isNotEmpty) {
                        String rSchar = removeSpecialCharacters(fullContact.phones.first.number);
                        String number = rSchar.length > 8 ? rSchar.substring(rSchar.length - 8) : rSchar;
                        GroupContactModel model = GroupContactModel(
                          name: fullContact.displayName,
                          userId: SharedPrefs().getValue(PrefKey.userId),
                          phone: removeSpecialCharacters(fullContact.phones.first.number),
                          phone1: number,
                        );
                        contactList.add(model);
                        setState(() {});
                      }
                    }
                  }
                },
                icon: const Icon(Icons.person_add_outlined, color: Colors.white),
                label: const Text('Add Emergency Contact', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Contact list card
            if (contactList.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your Emergency Contacts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                    const SizedBox(height: 4),
                    Text('${contactList.length} contact${contactList.length > 1 ? 's' : ''} added', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                    const SizedBox(height: 14),
                    ...contactList.asMap().entries.map((entry) {
                      int index = entry.key;
                      GroupContactModel contact = entry.value;
                      String initials = contact.name.isNotEmpty ? contact.name.substring(0, contact.name.length >= 2 ? 2 : 1).toUpperCase() : '?';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.buttonColor.withOpacity(0.15)),
                              child: Center(child: Text(initials, style: TextStyle(color: AppColors.buttonColor, fontWeight: FontWeight.bold, fontSize: 16))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(contact.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
                                  const SizedBox(height: 2),
                                  Row(children: [
                                    Icon(Icons.phone_outlined, size: 14, color: Colors.grey.shade500),
                                    const SizedBox(width: 4),
                                    Text(contact.phone, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                                  ]),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () { deleteContact(contactList, index); contactList.removeAt(index); setState(() {}); },
                              child: Icon(Icons.delete_outline, color: AppColors.buttonColor, size: 22),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            // Important info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(12)),
              child: const Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'Important: ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE65100))),
                  TextSpan(text: 'Make sure your emergency contacts are aware they\'ve been added and understand they may receive alerts on your behalf.', style: TextStyle(color: Color(0xFFE65100))),
                ]),
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> getContacts() async {
    String userId = SharedPrefs().getValue(PrefKey.userId);
    contactList = await getFirebaseContact(userId);
    print('contactList $contactList');
    setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
    dismissLoader();
  }
}
