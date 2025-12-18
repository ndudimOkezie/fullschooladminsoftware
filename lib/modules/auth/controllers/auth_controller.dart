import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final storage = GetStorage();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isLoading = false.obs;
  var obscurePassword = true.obs;

  // User info
  var isLoggedIn = false.obs;
  var userRole = ''.obs;
  var userName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void checkLoginStatus() {
    isLoggedIn.value = storage.read('isLoggedIn') ?? false;
    userRole.value = storage.read('userRole') ?? '';
    userName.value = storage.read('userName') ?? '';
  }

  Future<void> loginAsAdmin() async {
    isLoading.value = true;

    // Simulate API call
    await Future.delayed(Duration(seconds: 2));

    // Mock validation (replace with actual API call)
    if (emailController.text == 'admin@school.com' &&
        passwordController.text == 'admin123') {

      // Save login info
      storage.write('isLoggedIn', true);
      storage.write('userRole', 'admin');
      storage.write('userName', 'Admin User');

      isLoggedIn.value = true;
      userRole.value = 'admin';
      userName.value = 'Admin User';

      Get.snackbar(
        'Success',
        'Login successful!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed(AppRoutes.ADMIN_DASHBOARD);
    } else {
      Get.snackbar(
        'Error',
        'Invalid credentials',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    isLoading.value = false;
  }

  Future<void> loginAsParent() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 2));

    if (emailController.text == 'parent@school.com' &&
        passwordController.text == 'parent123') {

      storage.write('isLoggedIn', true);
      storage.write('userRole', 'parent');
      storage.write('userName', 'Parent User');

      isLoggedIn.value = true;
      userRole.value = 'parent';
      userName.value = 'Parent User';

      Get.snackbar('Success', 'Login successful!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed(AppRoutes.PARENT_DASHBOARD);
    } else {
      Get.snackbar('Error', 'Invalid credentials',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    isLoading.value = false;
  }

  Future<void> loginAsStaff() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 2));

    if (emailController.text == 'staff@school.com' &&
        passwordController.text == 'staff123') {

      storage.write('isLoggedIn', true);
      storage.write('userRole', 'staff');
      storage.write('userName', 'Staff User');

      isLoggedIn.value = true;
      userRole.value = 'staff';
      userName.value = 'Staff User';

      Get.snackbar('Success', 'Login successful!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed(AppRoutes.STAFF_DASHBOARD);
    } else {
      Get.snackbar('Error', 'Invalid credentials',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    isLoading.value = false;
  }

  void logout() {
    storage.erase();
    isLoggedIn.value = false;
    userRole.value = '';
    userName.value = '';
    emailController.clear();
    passwordController.clear();

    Get.offAllNamed(AppRoutes.WEBSITE_HOME);
    Get.snackbar('Logged Out', 'You have been logged out successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}