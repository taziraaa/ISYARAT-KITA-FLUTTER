import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../services/module_media.dart';

/// Memilih gambar dari galeri. Hasil: (bytes, pesanGalat).
/// Keduanya null = pengguna membatalkan.
Future<(Uint8List?, String?)> pickModuleImage() async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 75,
    );
    if (file == null) return (null, null);
    final bytes = await file.readAsBytes();
    encodeModuleImage(bytes); // memvalidasi ukuran ≤ 300 KB
    return (bytes, null);
  } catch (e) {
    return (
      null,
      e is FormatException
          ? 'Gambar tidak bisa dipakai: ${e.message}'
          : 'Gagal memilih gambar. Coba pilih gambar lain.',
    );
  }
}
