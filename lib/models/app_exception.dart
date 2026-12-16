/// Kesalahan akses data yang sudah dilepaskan dari tipe Firebase.
///
/// [code] meniru kode error Firebase (mis. `permission-denied`,
/// `network-request-failed`, `invalid-credential`, `email-already-in-use`)
/// sehingga View dapat memetakan pesan tanpa meng-import Firebase.
class AppException implements Exception {
  const AppException(this.code, [this.message]);

  final String code;
  final String? message;

  @override
  String toString() => 'AppException($code${message == null ? '' : ': $message'})';
}

/// Kesalahan validasi yang pesannya aman ditampilkan langsung ke admin.
class ModulValidationException implements Exception {
  ModulValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}
