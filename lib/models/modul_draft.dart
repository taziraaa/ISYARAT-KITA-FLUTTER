import 'dart:typed_data';

/// Model suntingan di editor admin. Berbeda dengan [Modul], [Materi], dan
/// [Soal] yang hanya-baca, kelas di sini dapat diubah langsung oleh form.

class OptionDraft {
  String text;
  Uint8List? image;
  OptionDraft([this.text = '', this.image]);
}

class SoalDraft {
  String text;
  Uint8List? image;
  List<OptionDraft> options;
  int correct;
  SoalDraft(this.text, this.options, {this.correct = 0, this.image});

  SoalDraft copy() => SoalDraft(
        text,
        [for (final o in options) OptionDraft(o.text, o.image)],
        correct: correct,
        image: image,
      );
}

class MateriDraft {
  String title;
  String body;
  String? assetPath;
  List<Uint8List> images;
  List<String> videos; // nama file video
  String? youtubeUrl;
  MateriDraft(
    this.title,
    this.body, {
    this.assetPath,
    this.youtubeUrl,
    List<Uint8List>? images,
    List<String>? videos,
  })  : images = images ?? [],
        videos = videos ?? [];

  MateriDraft copy() => MateriDraft(
        title,
        body,
        assetPath: assetPath,
        youtubeUrl: youtubeUrl,
        images: [...images],
        videos: [...videos],
      );
}

class ModulDraft {
  String title;
  Uint8List? cover;
  String? coverAsset;
  List<MateriDraft> materi;
  List<SoalDraft> quiz;
  ModulDraft(
    this.title, {
    this.cover,
    this.coverAsset,
    List<MateriDraft>? materi,
    List<SoalDraft>? quiz,
  })  : materi = materi ?? [],
        quiz = quiz ?? [];

  ModulDraft copy() => ModulDraft(
        title,
        cover: cover,
        coverAsset: coverAsset,
        materi: [for (final m in materi) m.copy()],
        quiz: [for (final q in quiz) q.copy()],
      );
}
