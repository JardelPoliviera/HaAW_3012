import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/services/auth_service.dart';

void main() {
  group('AuthService.pesanError (unit test)', () {
    test('email/password salah memberi pesan yang sama', () {
      // Pesan disamakan supaya orang lain tidak bisa menebak
      // apakah sebuah email terdaftar atau tidak.
      expect(
        AuthService.pesanError('wrong-password'),
        'Email atau password salah.',
      );
      expect(
        AuthService.pesanError('user-not-found'),
        'Email atau password salah.',
      );
      expect(
        AuthService.pesanError('invalid-credential'),
        'Email atau password salah.',
      );
    });

    test('email sudah terdaftar dan tanpa internet diterjemahkan', () {
      expect(
        AuthService.pesanError('email-already-in-use'),
        'Email sudah terdaftar. Silakan masuk.',
      );
      expect(
        AuthService.pesanError('network-request-failed'),
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
      );
    });

    test('kode yang tidak dikenal memberi pesan umum', () {
      expect(
        AuthService.pesanError('kode-aneh'),
        'Terjadi kesalahan. Coba lagi nanti.',
      );
    });
  });
}
