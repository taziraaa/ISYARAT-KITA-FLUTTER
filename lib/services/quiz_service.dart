import 'dart:typed_data';
import 'module_media.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OnlineQuestion {
  final String text;
  final Uint8List? image;
  final List<String> options;
  final int correct;

  OnlineQuestion({
    required this.text,
    this.image,
    required this.options,
    required this.correct,
  });

  factory OnlineQuestion.fromMap(
    Map<String, dynamic> data,
  ) {
    final rawOptions = data['options'];
    final rawCorrect = data['correct'];
    if (rawOptions is! List || rawOptions.any((item) => item is! String || item.trim().isEmpty) ||
        rawCorrect is! num || !rawCorrect.isFinite || rawCorrect % 1 != 0 || data['text'] is! String) {
      throw const FormatException('Format soal tidak valid.');
    }
    final options = List<String>.unmodifiable(rawOptions);
    final correct = rawCorrect.toInt();

    if (options.length != 4 ||
        correct < 0 ||
        correct >= options.length ||
        (data['text'] ?? '').toString().trim().isEmpty) {
      throw const FormatException(
        'Format soal tidak valid.',
      );
    }

    return OnlineQuestion(
      text: data['text'].toString(),
      image: decodeModuleImage(data['image']),
      options: options,
      correct: correct,
    );
  }
}

class QuizService {
  QuizService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  Future<List<OnlineQuestion>> ambilSoal(String modulId) async {
    final snapshot = await _db
        .collection('moduls')
        .doc(modulId)
        .collection('soal')
        .get();

    final documents = [...snapshot.docs]
      ..sort((a, b) {
        int orderOf(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final order = doc.data()['order'];
          if (order is num) return order.toInt();
          final match = RegExp(r'(?:soal-)?(\d+)$').firstMatch(doc.id);
          return match == null ? 9999 : int.parse(match.group(1)!);
        }
        final order = orderOf(a).compareTo(orderOf(b));
        return order == 0 ? a.id.compareTo(b.id) : order;
      });

    return [
      for (final doc in documents) OnlineQuestion.fromMap(doc.data()),
    ];
  }

}
