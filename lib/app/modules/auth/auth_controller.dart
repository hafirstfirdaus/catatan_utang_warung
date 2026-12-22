import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> checkSession() async {
    await Future.delayed(const Duration(seconds: 1));
    final user = _authService.currentUser ??
        await FirebaseAuth.instance.authStateChanges().first;
    if (user != null) {
      Get.offAllNamed(AppRoutes.DASHBOARD);
    } else {
      Get.offAllNamed(AppRoutes.LOGIN);
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authService.login(email, password);
      Get.offAllNamed(AppRoutes.DASHBOARD);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapAuthError(e);
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat masuk: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authService.register(email, password);
      Get.offAllNamed(AppRoutes.DASHBOARD);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapAuthError(e);
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat mendaftar: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed(AppRoutes.LOGIN);
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'wrong-password':
        return 'Kata sandi salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan perangkat.';
      case 'operation-not-allowed':
        return 'Login Email/Password belum diaktifkan di Firebase Console.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba beberapa saat lagi.';
      default:
        return 'Gagal (${e.code}): ${e.message ?? "Terjadi kesalahan autentikasi."}';
    }
  }
}