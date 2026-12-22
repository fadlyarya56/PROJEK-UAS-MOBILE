import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/app_routes.dart';

/// Controller GetX untuk autentikasi pengguna dengan sesi persisten Firebase Auth.
class AuthController extends GetxController {
  final Rxn<User> firebaseUser = Rxn<User>();
  final RxBool isLoading = false.obs;
  final RxBool isRegisterMode = false.obs;
  final RxBool isOfflineDemoMode = false.obs;

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  bool get isLoggedIn => firebaseUser.value != null || isOfflineDemoMode.value;

  String get displayEmail =>
      firebaseUser.value?.email ?? 'Kasir Offline (LarisManis)';

  @override
  void onInit() {
    super.onInit();
    if (isFirebaseReady) {
      firebaseUser.value = FirebaseAuth.instance.currentUser;
      FirebaseAuth.instance.authStateChanges().listen((user) {
        firebaseUser.value = user;
      });
    }
  }

  void toggleMode() {
    isRegisterMode.value = !isRegisterMode.value;
  }

  void enterOfflineMode() {
    isOfflineDemoMode.value = true;
    Get.offAllNamed<void>(AppRoutes.home);
  }

  Future<void> submit({
    required String email,
    required String password,
  }) async {
    if (!isFirebaseReady) {
      Get.snackbar(
        'Firebase Belum Siap',
        'Konfigurasikan google-services.json dulu atau gunakan Mode Offline.',
      );
      return;
    }

    isLoading.value = true;
    try {
      final auth = FirebaseAuth.instance;
      if (isRegisterMode.value) {
        await auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      }
      Get.offAllNamed<void>(AppRoutes.home);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Autentikasi Gagal', _mapAuthError(e.code));
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    isOfflineDemoMode.value = false;
    if (isFirebaseReady) {
      await FirebaseAuth.instance.signOut();
    }
    Get.offAllNamed<void>(AppRoutes.login);
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Gagal masuk ($code).';
    }
  }
}
