import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/main.dart';

// Custom text input widget for Think app
Widget thinkEditText({
  required TextEditingController controller,
  String? hint,
  String? hintText,
  String? labelText,
  bool obscureText = false,
  bool? obsecureText, // Support typo for backwards compatibility
  TextInputType? textInputType,
  TextInputType? keyboardType,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? Function(String?)? validator,
  bool enabled = true,
  int? maxLines,
  int? minLines,
  Function(String)? onChanged,
  FocusNode? focusNode,
  List<TextInputFormatter>? inputFormatters,
}) {
  // Support both parameter names for backwards compatibility
  final String displayHint = hint ?? hintText ?? '';
  final TextInputType inputType = textInputType ?? keyboardType ?? TextInputType.text;
  final bool isObscure = obsecureText ?? obscureText;
  
  return TextFormField(
    controller: controller,
    obscureText: isObscure,
    keyboardType: inputType,
    enabled: enabled,
    maxLines: maxLines,
    minLines: minLines,
    focusNode: focusNode,
    inputFormatters: inputFormatters,
    style: TextStyle(
      color: AppColors.black,
      fontSize: 16,
      fontFamily: ThinkFontFamily.robotoRegular,
    ),
    decoration: InputDecoration(
      hintText: displayHint,
      labelText: labelText,
      hintStyle: TextStyle(
        color: AppColors.black.withOpacity(0.5),
        fontSize: 14,
        fontFamily: ThinkFontFamily.robotoRegular,
      ),
      labelStyle: TextStyle(
        color: AppColors.black.withOpacity(0.7),
        fontSize: 14,
        fontFamily: ThinkFontFamily.robotoRegular,
      ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.black.withOpacity(0.2), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.black.withOpacity(0.2), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.black.withOpacity(0.1), width: 1),
      ),
    ),
    validator: validator,
    onChanged: onChanged,
  );
}
