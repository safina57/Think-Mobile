import 'package:think/main.dart';
import 'package:think/ui/about_us/about_us_screen.dart';
import 'package:think/ui/profile/profile_screen.dart';
import 'package:think/ui/change_password/change_password_screen.dart';
import 'package:think/ui/my_articles/my_articles_screen.dart';
import 'package:think/utils/AppColors.dart';
import 'package:think/utils/functions.dart';
import 'package:think/utils/image_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ThinkDrawer extends StatelessWidget {
  const ThinkDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 1,
      child: Drawer(
        backgroundColor: AppColors.white2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(20), bottomRight: Radius.circular(20)),
        ),
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: AppColors.white,
              ),
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primaryColor,width: 2),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: CircleAvatar(
                    backgroundColor: AppColors.white2,
                    child: SvgPicture.asset(
                      ic_app_icon,
                      color: AppColors.text_color,
                      height: 65,
                    ),
                    radius: 45,
                  ),
                ),
              ),
            ),
            ListTile(
              title: const Text(
                'Profile',
                style: TextStyle(
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
              ),
              leading: SvgPicture.asset(
                ic_profile_icon,
                color: AppColors.primaryColor,
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  ProfileScreen.profileUrl,
                );
                // for with bottionnavigationbar
                // navigatorKey[BaseScreen.getCurrentTab(context)]
                //     ?.currentState
                //     ?.pushNamed(ProfileScreen.profileUrl);
              },
            ),
            Divider(endIndent: 20, indent: 20),
            ListTile(
              title: const Text(
                'My Articles',
                style: TextStyle(
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
              ),
              leading: Icon(
                CupertinoIcons.doc_person,
                color: AppColors.primaryColor,
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, MyArticlesScreen.myArticlesUrl);
                // for with bottionnavigationbar
                // navigatorKey[BaseScreen.getCurrentTab(context)]
                //     ?.currentState
                //     ?.pushNamed(ChangePasswordScreen.changePasswordUrl);
              },
            ),
            Divider(endIndent: 20, indent: 20),
            ListTile(
              title: const Text(
                'Change Password',
                style: TextStyle(
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
              ),
              leading: Icon(
                CupertinoIcons.lock_rotation_open,
                color: AppColors.primaryColor,
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                    context, ChangePasswordScreen.changePasswordUrl);
                // for with bottionnavigationbar
                // navigatorKey[BaseScreen.getCurrentTab(context)]
                //     ?.currentState
                //     ?.pushNamed(ChangePasswordScreen.changePasswordUrl);
              },
            ),
            Divider(endIndent: 20, indent: 20),
            ListTile(
              title: const Text(
                'About Us',
                style: TextStyle(
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
              ),
              leading: Icon(
                CupertinoIcons.info,
                color: AppColors.primaryColor,
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AboutUsScreen.aboutUsUrl);
                // for with bottionnavigationbar
                // navigatorKey[BaseScreen.getCurrentTab(context)]
                //     ?.currentState
                //     ?.pushNamed(ChangePasswordScreen.changePasswordUrl);
              },
            ),
            Divider(endIndent: 20, indent: 20),
            ListTile(
              title: const Text(
                "Sign Out",
                style: TextStyle(
                  fontSize: 14.0,
                  fontFamily: ThinkFontFamily.robotoRegular,
                ),
              ),
              leading: Icon(
                Icons.logout_outlined,
                color: AppColors.primaryColor,
              ),
              onTap: () {
                onLogout(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  onLogout(BuildContext context) {
    showAlertBottomSheet(context).then((value) {
      if (value != null) {
        if (value) {
          ThinkFunctions.logOut(context);
        }
      }
    });
  }

  Future showAlertBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Color.fromARGB(255, 19, 19, 19),
      builder: (context) {
        return IntrinsicHeight(
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  child: Text(
                    "Are you sure you want to sign out ?",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.white,
                          fontFamily: ThinkFontFamily.robotoThin,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: MaterialButton(
                            height: 40,
                            color: const Color.fromARGB(255, 50, 48, 48),
                            disabledColor: AppColors.pholder_background,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0)),
                            child: new Text('Cancel',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      fontFamily:
                                          ThinkFontFamily.robotoRegular,
                                    )
                                    .copyWith(color: Colors.white)),
                            onPressed: () {
                              Navigator.pop(context, false);
                            }),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: MaterialButton(
                          height: 40,
                          color: AppColors.primaryColor,
                          disabledColor: AppColors.Bottom_bar_color,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0)),
                          child: new Text('Confirm',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    fontFamily: ThinkFontFamily.robotoRegular,
                                  )
                                  .copyWith(color: Colors.white)),
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
