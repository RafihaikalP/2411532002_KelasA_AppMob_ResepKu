import 'package:flutter_test/flutter_test.dart';
import 'package:resepku/services/auth_service.dart';

void main() {
  test('wrong credentials share one user-facing message', () {
    const expected = 'Email atau password salah.';

    expect(FirebaseAuthService.messageFor('invalid-credential'), expected);
    expect(FirebaseAuthService.messageFor('wrong-password'), expected);
    expect(FirebaseAuthService.messageFor('user-not-found'), expected);
  });

  test('known Firebase errors have specific messages', () {
    expect(
      FirebaseAuthService.messageFor('email-already-in-use'),
      contains('sudah terdaftar'),
    );
    expect(
      FirebaseAuthService.messageFor('weak-password'),
      contains('minimal 6'),
    );
    expect(
      FirebaseAuthService.messageFor('network-request-failed'),
      'Tidak ada koneksi internet.',
    );
  });

  test('unknown Firebase errors remain visible', () {
    expect(
      FirebaseAuthService.messageFor('kode-baru'),
      'Terjadi kesalahan (kode-baru).',
    );
  });
}
