import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:flutter/material.dart';

class WhiteBoxTextField extends StatelessWidget {
  String? hint;
  TextCapitalization? textCapitalization;
  bool isPassword;
  final TextInputType keyboardType;

  final TextEditingController? controller;
  WhiteBoxTextField({super.key, this.hint, required this.isPassword, required this.keyboardType, this.controller, this.textCapitalization});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: TextField(
        controller: controller ?? TextEditingController(),
        maxLines: 1,
        keyboardType: keyboardType,
        obscureText: isPassword,
        textCapitalization: textCapitalization ?? TextCapitalization.none,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText: hint ?? '',
          labelText: hint ?? '',
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.textFieldBorder),
            borderRadius: const BorderRadius.all(
              Radius.circular(8.0),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.textFieldBorder), // Customize the focused border color
            borderRadius: const BorderRadius.all(
              Radius.circular(8.0),
            ),
          ),
        ),
      ),
    );
  }
}
