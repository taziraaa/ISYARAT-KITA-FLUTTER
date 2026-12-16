import 'dart:typed_data';

import '../services/module_media.dart';
import 'materi.dart';

/// Satu soal pilihan ganda pada subkoleksi `moduls/{id}/soal`.
class Soal {
  const Soal({
    required this.text,
    required this.options,
    required this.correct,
    this.image,
    this.order = 9999,
    this.id = '',
  });

  final String id;
  final String text;
  final Uint8List? image;
  final List<String> options;
  final int correct;
  final int order;

  /// Melempar [FormatException] bila dokumen tidak memenuhi format soal.
  factory Soal.fromMap(Map<String, dynamic> data, {String id = ''}) {
    final rawOptions = data['options'];
    final rawCorrect = data['correct'];
    if (rawOptions is! List ||
        rawOptions.any((item) => item is! String || item.trim().isEmpty) ||
        rawCorrect is! num ||
        !rawCorrect.isFinite ||
        rawCorrect % 1 != 0 ||
        data['text'] is! String) {
      throw const FormatException('Format soal tidak valid.');
    }
    final options = List<String>.unmodifiable(rawOptions);
    final correct = rawCorrect.toInt();

    if (options.length != 4 ||
        correct < 0 ||
        correct >= options.length ||
        (data['text'] ?? '').toString().trim().isEmpty) {
      throw const FormatException('Format soal tidak valid.');
    }

    return Soal(
      id: id,
      text: data['text'].toString(),
      image: decodeModuleImage(data['image']),
      options: options,
      correct: correct,
      order: Materi.orderFromData(data, id, 'soal'),
    );
  }
}
