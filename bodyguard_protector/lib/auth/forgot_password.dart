
import 'package:bodyguard_protector/auth/register_screen.dart';
import 'package:bodyguard_protector/common/button_widget.dart';
import 'package:bodyguard_protector/common/whitebox_textfield.dart';
import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:bodyguard_protector/utils/firebase_functions.dart';
import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:bodyguard_protector/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard_protector/l10n/generated/app_localizations.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  TextEditingController phoneController = TextEditingController(text: '');

  String selectCode = '+91';

  late FToast fToast;

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    phoneController.text = SharedPrefs().getValue(PrefKey.phone);
    selectCode = SharedPrefs().getValue(PrefKey.countryCode).isEmpty ? '+91' : SharedPrefs().getValue(PrefKey.countryCode);
    fToast = FToast();
    fToast.init(context);
    print('selectCode $selectCode countryList ${CountryList.countries}');
  }

  @override
  Widget build(BuildContext context) {
    String locale = SharedPrefs().getValue(PrefKey.locale);
    String localString = locale.isEmpty ? 'en' : locale;
    print('localString $localString');
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(localString),
      home: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(navigatorKey.currentContext!)!.forgot,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.normal),
          ),
          backgroundColor: AppColors.buttonColor,
          iconTheme: const IconThemeData(color: Colors.white),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 10, 30, 50),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: AppColors.textFieldBorder, // Border color
                          width: 2.0, // Border width
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: Colors.transparent,
                            size: 8,
                          ),
                          value: selectCode,
                          items: CountryList.countries.map((String item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Container(
                                  alignment: Alignment.center,
                                  width: 50,
                                  child: Text(
                                    item,
                                    textAlign: TextAlign.center,
                                  )),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              selectCode = newValue!;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    flex: 3,
                    child: WhiteBoxTextField(
                      controller: phoneController,
                      isPassword: false,
                      keyboardType: TextInputType.phone,
                      hint: AppLocalizations.of(navigatorKey.currentContext!)!.phone,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 40, 30, 10),
              child: ButtonWidget(
                text: AppLocalizations.of(navigatorKey.currentContext!)!.update,
                onPressed: () async {
                  String fetch = await getPassword(selectCode, phoneController.text.toString().trim());

                  if (fetch.isEmpty) {
                    negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.something_went_wrong, fToast, context);
                  } else {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Password'),
                          content: Text('Your password is $fetch '),
                          actions: [
                            TextButton(
                              child: const Text('Ok'),
                              onPressed: () {
                                Navigator.of(context).pop(); // Closes the dialog
                              },
                            ),
                          ],
                        );
                      },
                    );
                  }
                },
                color: AppColors.buttonColor,
                width: 200.0,
                height: 40.0,
                borderRadius: 25.0,
                textColor: Colors.white,
                fontSize: 18.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
