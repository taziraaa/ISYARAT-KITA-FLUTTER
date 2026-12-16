import '../models/modul_draft.dart';

String? validasiSoal(SoalDraft q) {
  if (q.text.trim().isEmpty) return 'Pertanyaan belum diisi.';
  if (q.text.length > 1000) {
    return 'Pertanyaan terlalu panjang (maksimal 1000 karakter).';
  }
  for (var i = 0; i < q.options.length; i++) {
    final huruf = String.fromCharCode(65 + i);
    final teks = q.options[i].text.trim();
    if (teks.isEmpty) {
      return 'Pilihan jawaban $huruf belum diisi. Keempat pilihan wajib diisi.';
    }
    if (teks.length > 500) {
      return 'Pilihan jawaban $huruf terlalu panjang (maksimal 500 karakter).';
    }
  }
  return null;
}
