import 'package:bodyguard/auth/register_screen.dart';
import 'package:bodyguard/common/button_widget.dart';
import 'package:bodyguard/common/gradient_background_widget.dart';
import 'package:bodyguard/common/whitebox_textfield.dart';
import 'package:bodyguard/sidebar/forgot_password.dart';
import 'package:bodyguard/sidebar/home_screen.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/firebase_functions.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:bodyguard/utils/utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailPhone = TextEditingController();
  final TextEditingController password = TextEditingController();
  late FToast fToast;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    fToast = FToast();
    fToast.init(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Full background - light pink/beige at bottom
          Container(
            width: double.infinity,
            height: double.infinity,
            color: const Color(0xFFF5E6E4),
          ),
          // Red gradient header
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.gradientStart, AppColors.gradientEnd],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                    ),
                    child: const Icon(Icons.shield_outlined, color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'BODYGUARD',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Welcome back',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floating login card
          Positioned(
            top: MediaQuery.of(context).size.height * 0.36,
            left: 20,
            right: 20,
            bottom: 0,
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: buildLoginField(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLoginField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Login title
        const Center(
          child: Text(
            'Login',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
        ),
        const SizedBox(height: 30),
        // Email label
        const Text(
          'Email Address',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 8),
        // Email field
        TextField(
          controller: emailPhone,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'your.email@example.com',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.buttonColor),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Password label
        const Text(
          'Password',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 8),
        // Password field with eye toggle
        TextField(
          controller: password,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: 'Enter your password',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.buttonColor),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.grey.shade500,
                size: 22,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Forgot password
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                CupertinoPageRoute(builder: (context) => const ForgotPasswordScreen()),
              );
            },
            child: Text(
              'Forgot password?',
              style: TextStyle(
                color: AppColors.buttonColor,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        // Login button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => login(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              elevation: 2,
            ),
            child: const Text(
              'Login',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Sign up link
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              GestureDetector(
                onTap: () => navigateRegister(context),
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    color: Color(0xFF1A1A2E),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void navigateRegister(BuildContext context) async {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  Future<void> login(BuildContext context) async {
    String email = '';
    String phone = '';
    showLoader(context);
    if (containsEmail(emailPhone.text.toString().trim())) {
      bool alreadyHaveEmail = await isEmailAlready(emailPhone.text.toString().trim());
      email = alreadyHaveEmail ? emailPhone.text.toString().trim() : '';
    }
    if (containsNumber(password.text.toString().trim())) {
      bool alreadyHavePhone = await isPhoneAlready(emailPhone.text.toString().trim());
      phone = alreadyHavePhone ? emailPhone.text.toString().trim() : '';
    }

    bool isPresentCredentials = await presentCredentials(email, phone, password.text.toString().trim());
    if (isPresentCredentials) {
      QueryDocumentSnapshot<Map<String, dynamic>>? query = await getUserData(email, phone, password.text.toString().trim());
      if (query != null) {
        SharedPrefs().putValue(PrefKey.name, query.get('name'));
        SharedPrefs().putValue(PrefKey.email, query.get('email'));
        SharedPrefs().putValue(PrefKey.phone, query.get('phone'));
        SharedPrefs().putValue(PrefKey.language, query.get('Language'));
        SharedPrefs().putValue(PrefKey.countryCode, query.get('countryCode'));
        SharedPrefs().putValue(PrefKey.userId, query.id);
        SharedPrefs().putValue(PrefKey.uniqueGroupName, query.get('unique_group_name'));
      }

      SharedPrefs().putValue(PrefKey.isLogin, "1");
      Navigator.pushAndRemoveUntil(
        navigatorKey.currentContext!,
        CupertinoPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
      dismissLoaderWithDelay();
    } else {
      negativeMessageToast(AppLocalizations.of(context)!.wrongCredentials, fToast, context);
      dismissLoaderWithDelay();
    }
  }
}
