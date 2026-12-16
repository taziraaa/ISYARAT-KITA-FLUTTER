import 'package:flutter/foundation.dart';

import '../data.dart';
import '../services/module_media.dart';

class SignAsset {
  String key; // huruf (A) atau kata (Apel)
  String? path; // asset bawaan aplikasi
  Uint8List? bytes; // gambar yang diunggah admin
  SignAsset(this.key, {this.path, this.bytes});
  bool get isVideo => (path ?? '').endsWith('.mp4');
  bool get isLetter => key.length == 1;
}

class Option {
  String text;
  Uint8List? image;
  Option([this.text = '', this.image]);
}

class Question {
  String text;
  Uint8List? image;
  List<Option> options;
  int correct;
  Question(this.text, this.options, {this.correct = 0, this.image});
  Question copy() =>
      Question(text, [for (final o in options) Option(o.text, o.image)],
          correct: correct, image: image);
}

class Materi {
  String title;
  String body;
  String? assetPath;
  List<Uint8List> images;
  List<String> videos; // nama file video
  String? youtubeUrl;
  Materi(this.title, this.body,
      {this.assetPath,
      this.youtubeUrl,
      List<Uint8List>? images,
      List<String>? videos})
      : images = images ?? [],
        videos = videos ?? [];
  Materi copy() => Materi(title, body,
      assetPath: assetPath,
      youtubeUrl: youtubeUrl,
      images: [...images],
      videos: [...videos]);
}

class Modul {
  String title;
  Uint8List? cover;
  String? coverAsset;
  List<Materi> materi;
  List<Question> quiz;
  Modul(this.title,
      {this.cover, this.coverAsset, List<Materi>? materi, List<Question>? quiz})
      : materi = materi ?? [],
        quiz = quiz ?? [];
  Modul copy() => Modul(title,
      cover: cover,
      coverAsset: coverAsset,
      materi: [for (final m in materi) m.copy()],
      quiz: [for (final q in quiz) q.copy()]);
}

const _files = [
  'A.jpeg',
  'B.png',
  'C.png',
  'D.png',
  'E.png',
  'F.png',
  'G.png',
  'H.png',
  'I.png',
  'J.mp4',
  'K.png',
  'L.png',
  'M.png',
  'N.png',
  'O.png',
  'P.png',
  'Q.png',
  'R.mp4',
  'S.png',
  'T.png',
  'U.png',
  'V.png',
  'W.png',
  'X.png',
  'Y.mp4',
  'Z.png',
];

class AdminStore extends ChangeNotifier {
  final assets = <SignAsset>[
    for (final f in _files)
      SignAsset(f.split('.').first, path: 'assets/images/$f')
  ];

  final moduls = <Modul>[
    for (final m in modules)
      Modul(m.title, materi: [
        for (var i = 1; i <= 3; i++)
          Materi('Materi $i', 'Isi materi $i untuk modul ${m.number}.'),
      ], quiz: [
        if (m.number == 2)
          for (final q in quizQuestions.take(3))
            Question(q.prompt, [for (final o in q.options) Option(o)],
                correct: q.answer),
      ])
  ];

  void changed() => notifyListeners();

  void terapkanKamus(Iterable<Map<String, dynamic>> data) {
    assets
      ..clear()
      ..addAll([
        for (final f in _files)
          SignAsset(f.split('.').first, path: 'assets/images/$f')
      ]);
    for (final d in data) {
      final key = d['key']?.toString() ?? '';
      final bytes = decodeModuleImage(d['image']);
      if (key.isEmpty || bytes == null) continue;
      assets.removeWhere((a) => a.key.toLowerCase() == key.toLowerCase());
      assets.add(SignAsset(key, bytes: bytes));
    }
    changed();
  }
}

final adminStore = AdminStore();
