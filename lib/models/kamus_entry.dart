import 'dart:typed_data';

/// Satu aset isyarat pada kamus: huruf (`A`) atau kata (`Apel`).
class KamusEntry {
  const KamusEntry(this.key, {this.path, this.bytes});

  final String key;

  /// Aset bawaan aplikasi (gambar atau video).
  final String? path;

  /// Gambar yang diunggah admin.
  final Uint8List? bytes;

  bool get isVideo => (path ?? '').endsWith('.mp4');
  bool get isLetter => key.length == 1;
}
