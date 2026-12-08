import 'package:firebase_auth/firebase_auth.dart';

/// Error autentikasi dengan pesan yang mudah dipahami pengguna.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Semua pemanggilan Firebase Authentication ada di sini,
/// terpisah dari widget halaman.
class AuthService {
  /// [auth] bisa diisi objek palsu saat pengujian.
  AuthService({FirebaseAuth? auth}) : _authOverride = auth;

  final FirebaseAuth? _authOverride;

  /// FirebaseAuth.instance baru diambil saat dipakai, supaya widget test
  /// yang tidak memanggil Firebase tetap bisa berjalan.
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// Stream yang mengirim User saat login dan null saat logout.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<User?> register(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanError(e.code));
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanError(e.code));
    }
  }

  Future<void> logout() => _auth.signOut();

  /// Mengubah kode error Firebase menjadi pesan Bahasa Indonesia.
  static String pesanError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      case 'operation-not-allowed':
        return 'Metode login email/password belum diaktifkan.';
      default:
        return 'Terjadi kesalahan. Coba lagi nanti.';
    }
  }
}
