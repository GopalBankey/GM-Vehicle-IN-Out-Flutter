import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:numberplatefinder/services.dart';
import 'package:numberplatefinder/utils/api_urls.dart';
import 'package:numberplatefinder/utils/snackbar_util.dart';
import 'package:numberplatefinder/views/home_screen.dart';

class LoginController extends GetxController {
  var isLoggedIn = false.obs;
  TextEditingController mobileController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  var isLoading = false.obs;

  final storage = GetStorage();

  @override
  void onInit() {
    isLoggedIn.value = storage.read('isLoggedIn') ?? false;
    super.onInit();
  }

  Future<void> login() async {
    String mobile = mobileController.text.trim();
    String password = passwordController.text.trim();

    if (mobile.isEmpty || password.isEmpty) {
      SnackbarUtil.showError("Error", "Enter mobile & password");
      return;
    }

    isLoading.value = true;

    final response = await ApiService.post(
      ApiUrls.login,
      {
        "mobile": mobile,
        "password": password,
      },
    );

    isLoading.value = false;

    if (response == null) return;

    if (response['success'] == true) {
      String accessToken = response['data']['accessToken'];
      String refreshToken = response['data']['refreshToken'];

      storage.write('isLoggedIn', true);
      storage.write('accessToken', accessToken);
      storage.write('refreshToken', refreshToken);

      SnackbarUtil.showSuccess("Success", "Login Successful");

      mobileController.clear();
      passwordController.clear();

      Get.offAll(() => HomeScreen());
    } else {
      SnackbarUtil.showError("Error", response['message']);
    }
  }
}
