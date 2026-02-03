import 'package:think/utils/AppColors.dart';
import 'package:think/utils/responsive.dart';
import 'package:flutter/material.dart';

class ThemeContainer extends StatelessWidget {
  ThemeContainer({Key? key, required this.child, this.screenSize})
    : super(key: key);
  Widget child;
  var screenSize;

  @override
  Widget build(BuildContext context) {
    final size = screenSize ?? MediaQuery.of(context).size;
    return Responsive.isSmallScreen(context)
        ? Container(
            width: double.infinity,
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            decoration: BoxDecoration(
              color: AppColors.white2,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromARGB(255, 227, 239, 228),
                  Color.fromARGB(255, 232, 241, 234),
                  Color.fromARGB(255, 234, 239, 236),
                  Color.fromARGB(255, 232, 241, 234),
                  Color.fromARGB(255, 255, 255, 255),
                ],
              ),
            ),
            child: child,
          )
        : Container(
            width: double.infinity,
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            decoration: BoxDecoration(color: AppColors.white2),
            child: Padding(
              padding: EdgeInsets.only(
                top: 30,
                bottom: 30,
                left: size.width / 3,
                right: size.width / 3,
              ),
              child: Container(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 60,
                ),
                width: 700,
                decoration: BoxDecoration(
                  color: AppColors.white2,
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.fromARGB(255, 204, 224, 207),
                      Color.fromARGB(255, 223, 233, 225),
                      Color.fromARGB(255, 234, 239, 236),
                      Color.fromARGB(255, 223, 233, 225),
                      Color.fromARGB(255, 204, 224, 207),
                    ],
                  ),
                ),
                child: child,
              ),
            ),
          );
  }
}
