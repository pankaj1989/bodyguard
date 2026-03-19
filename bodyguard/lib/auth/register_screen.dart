import 'package:bodyguard/auth/login_screen.dart';
import 'package:bodyguard/common/button_widget.dart';
import 'package:bodyguard/common/gradient_background_widget.dart';
import 'package:bodyguard/common/whitebox_textfield.dart';
import 'package:bodyguard/sidebar/emergency_contact_screen.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/firebase_functions.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:bodyguard/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController name = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();
  String selectedCode = '+91';
  String selectLanguage = 'English';
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  late FToast fToast;

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    fToast = FToast();
    fToast.init(context);
  }

  InputDecoration _fieldDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.buttonColor)),
      suffixIcon: suffixIcon,
    );
  }

  Widget _label(String text) {
    return Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        color: const Color(0xFFF5E6E4),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header - scrolls with page
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20, bottom: 30),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.gradientStart, AppColors.gradientEnd], begin: Alignment.centerRight, end: Alignment.centerLeft),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 70, height: 70,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2), border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)),
                      child: const Icon(Icons.shield_outlined, color: Colors.white, size: 36),
                    ),
                    const SizedBox(height: 14),
                    const Text('BODYGUARD', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    const SizedBox(height: 6),
                    Text('Create your safety account', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 15, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              // Card - overlaps header slightly
              Transform.translate(
                offset: const Offset(0, -16),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 4))],
                  ),
                  child: buildRegisterField(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildRegisterField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(child: Text('Sign Up', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)))),
        const SizedBox(height: 24),
        _label('Full Name'),
        const SizedBox(height: 8),
        TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: _fieldDecoration('Enter your name')),
        const SizedBox(height: 16),
        _label('Email Address'),
        const SizedBox(height: 8),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: _fieldDecoration('your.email@example.com')),
        const SizedBox(height: 16),
        _label('Phone Number'),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 80,
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCode, isExpanded: true,
                  icon: Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey.shade500),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  items: CountryList.countries.map((String item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 14), textAlign: TextAlign.center))).toList(),
                  onChanged: (String? newValue) => setState(() => selectedCode = newValue!),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: phone, keyboardType: TextInputType.phone, decoration: _fieldDecoration('12345678'))),
          ],
        ),
        const SizedBox(height: 16),
        _label('Password'),
        const SizedBox(height: 8),
        TextField(
          controller: password, obscureText: _obscurePassword,
          decoration: _fieldDecoration('At least 8 characters', suffixIcon: IconButton(
            icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey.shade500, size: 22),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          )),
        ),
        const SizedBox(height: 16),
        _label('Confirm Password'),
        const SizedBox(height: 8),
        TextField(
          controller: confirmPassword, obscureText: _obscureConfirm,
          decoration: _fieldDecoration('Re-enter your password', suffixIcon: IconButton(
            icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey.shade500, size: 22),
            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          )),
        ),
        const SizedBox(height: 16),
        _label('Preferred Language'),
        const SizedBox(height: 10),
        Row(children: [_languageChip('English'), const SizedBox(width: 12), _languageChip('Danish')]),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity, height: 52,
          child: ElevatedButton(
            onPressed: () {
              if (name.text.isEmpty) { negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.plz_enter_name, fToast, context); }
              else if (email.text.isEmpty) { negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.plz_enter_email, fToast, context); }
              else if (!isValidEmail(email.text.trim())) { negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.plz_enter_valid_email, fToast, context); }
              else if (phone.text.trim().isEmpty) { negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.plz_enter_mobile, fToast, context); }
              else if (!isValidPhoneNumber(phone.text)) { negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.plz_enter_valid_mobile, fToast, context); }
              else if (password.text.trim().isEmpty) { negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.plz_enter_password, fToast, context); }
              else if (password.text != confirmPassword.text) { negativeMessageToast('Passwords do not match', fToast, context); }
              else { showLoader(context); addingUser(context); }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.buttonColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)), elevation: 2),
            child: const Text('Next', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text("Already have an account? ", style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text('Login', style: TextStyle(color: AppColors.buttonColor, fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _languageChip(String lang) {
    bool isSelected = selectLanguage == lang;
    return GestureDetector(
      onTap: () => setState(() => selectLanguage = lang),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isSelected ? AppColors.buttonColor : Colors.grey.shade300, width: isSelected ? 2 : 1),
        ),
        child: Text(lang, style: TextStyle(color: isSelected ? AppColors.buttonColor : Colors.grey.shade600, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, fontSize: 14)),
      ),
    );
  }

  void navigateToEmergencyContactScreen(BuildContext context) {
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (context) => const EmergencyContactScreen()),
    );
  }

  @override
  void dispose() {
    super.dispose();
    dismissLoader();
  }

  Future<void> addingUser(BuildContext context) async {
    bool isEmailAvailable = await isEmailAlready(email.text.toString().trim());
    if (!isEmailAvailable) {
      bool isPhoneAvailable = await isPhoneAlready(phone.text.toString().trim());
      if (!isPhoneAvailable) {
        String token = await getToken();
        addUserToFirestore(name.text, email.text, password.text, phone.text, selectedCode, selectLanguage, token);
        dismissLoaderWithDelay();
        positiveMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.register, fToast);
        navigateToLogin(navigatorKey.currentContext!);
      } else {
        dismissLoaderWithDelay();
        negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.alreadyPhone, fToast, navigatorKey.currentContext!);
      }
    } else {
      dismissLoaderWithDelay();
      negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.alreadyEmail, fToast, navigatorKey.currentContext!);
    }
  }

  void navigateToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      CupertinoPageRoute(
        builder: (context) => const LoginScreen(), // Replace YourDestinationScreen with the actual screen you want to navigate to.
      ),
      (Route<dynamic> route) => false,
    );
  }
}
