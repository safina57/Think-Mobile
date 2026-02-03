import 'package:flutter/material.dart';
import 'package:think/ui/settings/settings_screen.dart';
import 'package:think/utils/AppColors.dart';

class ChangePasswordScreen extends StatefulWidget {
  static const changePasswordUrl = '/change-password';

  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to settings screen where password change is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed(
        SettingsScreen.settingsUrl,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading indicator while navigating
    return const Scaffold(
      backgroundColor: AppColors.scaffold_background,
      body: Center(
        child: CircularProgressIndicator(
          color: AppColors.primary500,
        ),
      ),
    );
  }
}
