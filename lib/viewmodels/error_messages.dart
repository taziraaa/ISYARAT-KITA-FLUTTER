import '../models/app_exception.dart';

/// Mengubah error menjadi pesan yang mudah dipahami admin.
String pesanError(Object e) {
  if (e is ModulValidationException) return e.message;
  if (e is AppException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Akun ini tidak punya izin admin untuk aksi tersebut.';
      case 'unavailable':
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Coba lagi.';
      case 'not-found':
        return 'Data tidak ditemukan. Mungkin sudah dihapus.';
    }
  }
  if (e is FormatException) return e.message;
  return 'Terjadi kesalahan. Coba lagi.';
}
