import 'package:bodyguard_protector/utils/pref_key.dart';
import 'package:bodyguard_protector/utils/prefs.dart';
import 'package:flutter/material.dart';

class LanguageChangeNotifier extends ChangeNotifier {
  Locale _locale = const Locale('en', 'US');

  Locale get locale => _locale;

  void changeLocale(Locale newLocale) {
    _locale = newLocale;
    notifyListeners();
  }


  void initLocal(){
    String locale = SharedPrefs().getValue(PrefKey.locale);
    String localString = locale.isEmpty ? 'en' : locale;
    //final languageNotifier = Provider.of<LanguageChangeNotifier>(context);
    _locale = Locale(localString);
  }
}
