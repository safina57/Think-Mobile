import 'package:think/utils/AppColors.dart';
import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatelessWidget {
  static const changePasswordUrl = '/change-password';
  
  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: Text(
          'Change Password',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.white),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction_outlined,
              size: 80,
              color: AppColors.primaryColor,
            ),
            SizedBox(height: 20),
            Text(
              'Change Password',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'This feature is coming soon!',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.black.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
