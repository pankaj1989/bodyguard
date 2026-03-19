import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:fluttertoast/fluttertoast.dart';

bool isValidEmail(String email) {
  final RegExp emailRegex = RegExp(
    r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$',
  );
  return emailRegex.hasMatch(email);
}

bool isValidPhoneNumber(String phoneNumber) {
  final RegExp phoneRegex = RegExp(
    r'^\+?[0-9-]+$',
  );
  return phoneRegex.hasMatch(phoneNumber);
}

void negativeMessageToast(String msg, FToast fToast, BuildContext context) {
  Widget toast = Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25.0),
        color: Colors.redAccent,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.close),
            const SizedBox(
              width: 12.0,
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width / 1.5,
              child: Text(
                msg,
                maxLines: null,
              ),
            ),
          ],
        ),
      ));

  fToast.showToast(
    child: toast,
    gravity: ToastGravity.BOTTOM,
    toastDuration: const Duration(seconds: 2),
  );
}

void positiveMessageToast(String msg, FToast fToast) {
  Widget toast = Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25.0),
        color: Colors.greenAccent,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check),
          const SizedBox(
            width: 12.0,
          ),
          Text(msg),
        ],
      ));

  fToast.showToast(
    child: toast,
    gravity: ToastGravity.BOTTOM,
    toastDuration: const Duration(seconds: 2),
  );
}

void showLoader(BuildContext context) {
  Loader.show(context,
      isSafeAreaOverlay: false,
      progressIndicator: const CircularProgressIndicator(),
      isBottomBarOverlay: false,
      overlayFromBottom: 5,
      themeData: Theme.of(context).copyWith(colorScheme: ColorScheme.fromSwatch().copyWith(secondary: Colors.black38)),
      overlayColor: const Color(0x99E8EAF6));
}

void dismissLoaderWithDelay() {
  Future.delayed(const Duration(milliseconds: 500), () {
    Loader.hide();
  });
}

void dismissLoader() {
  Loader.hide();
}

bool containsNumber(String text) {
  final RegExp numberRegex = RegExp(r'\d');
  return numberRegex.hasMatch(text);
}

bool containsEmail(String text) {
  final RegExp emailRegex = RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b');
  return emailRegex.hasMatch(text);
}

String removeSpecialCharacters(String input) {
  // Remove parentheses, spaces, and hyphens from the input string
  return input.replaceAll(RegExp(r'[()\s-]'), '');
}
