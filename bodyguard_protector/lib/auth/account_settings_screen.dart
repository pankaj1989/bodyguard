import 'package:bodyguard_protector/auth/register_screen.dart';
import 'package:bodyguard_protector/common/button_widget.dart';
import 'package:bodyguard_protector/common/whitebox_textfield.dart';
import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:bodyguard_protector/utils/firebase_functions.dart';
import 'package:bodyguard_protector/utils/languageChangeNotifier.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:bodyguard_protector/utils/utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';


class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  TextEditingController nameController = TextEditingController(text: '');

  TextEditingController phoneController = TextEditingController(text: '');

  TextEditingController emailController = TextEditingController(text: '');

  String selectCode = '+91';

  String selectLanguage = 'Select Language';
  late FToast fToast;

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    nameController.text = SharedPrefs().getValue(PrefKey.name);
    phoneController.text = SharedPrefs().getValue(PrefKey.phone);
    emailController.text = SharedPrefs().getValue(PrefKey.email);
    selectCode = SharedPrefs().getValue(PrefKey.countryCode);
    selectLanguage = SharedPrefs().getValue(PrefKey.language);
    fToast = FToast();
    fToast.init(context);
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.buttonColor),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A2E),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F4),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(navigatorKey.currentContext!)!.accountSettings,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.buttonColor,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  _label('Name'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    decoration: _fieldDecoration('Enter your name'),
                  ),
                  const SizedBox(height: 18),
                  // Email
                  _label('Email'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _fieldDecoration('Enter your email'),
                  ),
                  const SizedBox(height: 18),
                  // Mobile
                  _label('Mobile'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectCode,
                            isExpanded: true,
                            icon: const SizedBox.shrink(),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            items: CountryList.countries.map((String item) {
                              return DropdownMenuItem(
                                value: item,
                                child: Text(item, style: const TextStyle(fontSize: 14)),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() => selectCode = newValue!);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: _fieldDecoration('Enter phone number'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Language
                  _label('Language'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectLanguage,
                        isExpanded: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade500),
                        items: <String>['Select Language', 'English', 'Danish'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectLanguage = newValue!;
                            if (selectLanguage == 'English') {
                              SharedPrefs().putValue(PrefKey.locale, "en");
                            } else {
                              SharedPrefs().putValue(PrefKey.locale, "da");
                            }
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Update button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => update(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                        elevation: 2,
                      ),
                      child: const Text(
                        'Update',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Your information is securely stored and will be\nused for emergency purposes only',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> update(BuildContext context) async {
    showLoader(context);
    String token = await getToken();
    updateUserToFirestore(nameController.text, emailController.text, phoneController.text, selectCode, selectLanguage, token);
    Future.delayed(const Duration(seconds: 1), () {
      SharedPrefs().putValue(PrefKey.name, nameController.text.toString().trim());
      SharedPrefs().putValue(PrefKey.email, emailController.text.toString().trim());
      SharedPrefs().putValue(PrefKey.phone, phoneController.text.toString().trim());
      SharedPrefs().putValue(PrefKey.language, selectLanguage);
      SharedPrefs().putValue(PrefKey.countryCode, selectCode);
      positiveMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.updateSuccess, fToast);
      dismissLoader();
      String locale = SharedPrefs().getValue(PrefKey.locale);
      String localString = locale.isEmpty ? 'en' : locale;
      //AppLocalizations.delegate.load(Locale(localString));
      final languageNotifier = Provider.of<LanguageChangeNotifier>(context, listen: false);
      print('local ${localString}');
      languageNotifier.changeLocale(Locale(localString));
      Navigator.pop(context);
    });
  }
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
