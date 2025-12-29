import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:numberplatefinder/controller/login_controller.dart';
import 'package:numberplatefinder/utils/app_colors.dart';
import 'package:numberplatefinder/views/home_screen.dart';
import 'package:numberplatefinder/views/login_screen.dart';
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.put(LoginController()); // ⬅️ put this outside

    Future.delayed(const Duration(seconds: 2), () {
      if (authController.isLoggedIn.value) {
        Get.offAll(() =>  HomeScreen());
      } else {
        Get.offAll(() =>  LoginScreen());
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/gm_logo.svg',
              width: 80,
              height: 80,
            ),

            // Image.asset('assets/images/company_logo.png', scale: 3),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: AppColors.primary,),
          ],
        ),
      ),
    );
  }
}
