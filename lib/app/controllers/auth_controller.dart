import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database/db_helper.dart';
import '../data/models/user_model.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  // Controllers untuk form
  final loginUsernameCtrl = TextEditingController();
  final loginPasswordCtrl = TextEditingController();
  final regUsernameCtrl = TextEditingController();
  final regPasswordCtrl = TextEditingController();
  final regConfirmPasswordCtrl = TextEditingController();

  final RxBool isLoginLoading = false.obs;
  final RxBool isRegisterLoading = false.obs;
  final RxBool isLoginObscure = true.obs;
  final RxBool isRegObscure = true.obs;
  final RxBool isRegConfirmObscure = true.obs;

  final RxString loggedUsername = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    loggedUsername.value = prefs.getString('username') ?? '';
  }

  Future<void> login() async {
    final username = loginUsernameCtrl.text.trim();
    final password = loginPasswordCtrl.text.trim();

    if (username.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Perhatian',
        'Username dan password tidak boleh kosong',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    isLoginLoading.value = true;
    try {
      final user = await DBHelper.getUser(username, password);
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', user.username);
        await prefs.setBool('isLoggedIn', true);
        loggedUsername.value = user.username;
        loginUsernameCtrl.clear();
        loginPasswordCtrl.clear();
        Get.offAllNamed(AppRoutes.HOME);
      } else {
        Get.snackbar(
          'Login Gagal',
          'Username atau password salah',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoginLoading.value = false;
    }
  }

  Future<void> register() async {
    final username = regUsernameCtrl.text.trim();
    final password = regPasswordCtrl.text.trim();
    final confirm = regConfirmPasswordCtrl.text.trim();

    if (username.isEmpty || password.isEmpty || confirm.isEmpty) {
      Get.snackbar(
        'Perhatian',
        'Semua field harus diisi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    if (password != confirm) {
      Get.snackbar(
        'Perhatian',
        'Password dan konfirmasi tidak cocok',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    if (password.length < 6) {
      Get.snackbar(
        'Perhatian',
        'Password minimal 6 karakter',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    isRegisterLoading.value = true;
    try {
      final exists = await DBHelper.usernameExists(username);
      if (exists) {
        Get.snackbar(
          'Register Gagal',
          'Username sudah digunakan',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final success = await DBHelper.insertUser(
        UserModel(username: username, password: password),
      );

      if (success) {
        Get.snackbar(
          'Berhasil',
          'Akun berhasil dibuat, silakan login',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        regUsernameCtrl.clear();
        regPasswordCtrl.clear();
        regConfirmPasswordCtrl.clear();
        Get.offNamed(AppRoutes.LOGIN);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isRegisterLoading.value = false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    loggedUsername.value = '';
    Get.offAllNamed(AppRoutes.LOGIN);
  }

  @override
  void onClose() {
    loginUsernameCtrl.dispose();
    loginPasswordCtrl.dispose();
    regUsernameCtrl.dispose();
    regPasswordCtrl.dispose();
    regConfirmPasswordCtrl.dispose();
    super.onClose();
  }
}