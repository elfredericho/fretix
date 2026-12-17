import 'package:flutter/widgets.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

class AdminLoginController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isPasswordVisible = RxBool(false);
  final RxBool isSubmitting = RxBool(false);
  final RxnString emailError = RxnString();
  final RxnString passwordError = RxnString();

  /// Gagal masuk (email atau kata sandi salah, koneksi, dan sebagainya).
  final RxnString submitError = RxnString();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() =>
      isPasswordVisible.value = !isPasswordVisible.value;

  bool _validate() {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      emailError.value = 'Email wajib diisi';
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      emailError.value = 'Format email tidak valid';
    } else {
      emailError.value = null;
    }
    passwordError.value = passwordController.text.isEmpty
        ? 'Kata sandi wajib diisi'
        : null;
    return emailError.value == null && passwordError.value == null;
  }

  /// true = berhasil masuk.
  Future<bool> signIn() async {
    if (isSubmitting.value) return false;
    FocusManager.instance.primaryFocus?.unfocus();
    submitError.value = null;
    if (!_validate()) return false;

    isSubmitting.value = true;
    try {
      await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      return true;
    } on AuthException catch (exception) {
      debugPrint('AdminLogin: ${exception.message}');
      submitError.value = switch (exception.statusCode) {
        '400' => 'Email atau kata sandi salah.',
        '429' => 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
        _ => 'Gagal masuk. Periksa koneksi lalu coba lagi.',
      };
      return false;
    } catch (exception) {
      debugPrint('AdminLogin: $exception');
      submitError.value = 'Gagal masuk. Periksa koneksi lalu coba lagi.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
