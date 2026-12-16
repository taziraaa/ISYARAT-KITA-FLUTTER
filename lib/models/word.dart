/// Kosakata bawaan kamus BISINDO.
class Word {
  final String word;
  final String category;
  final bool spelling; // shows "• Ejaan A P E L" in the subtitle
  const Word(this.word, this.category, {this.spelling = false});

  String get letter => word[0].toUpperCase();
  String get spaced => word.toUpperCase().split('').join(' ');
  String get subtitle => spelling ? '$category • Ejaan $spaced' : category;
}

const dictionary = <Word>[
  Word('Adik', 'Keluarga'),
  Word('Air', 'Benda sehari-hari'),
  Word('Aku', 'Kata ganti'),
  Word('Anak', 'Keluarga'),
  Word('Apa', 'Kata tanya'),
  Word('Apel', 'Buah', spelling: true),
  Word('Bapak', 'Keluarga'),
  Word('Buku', 'Benda sehari-hari'),
  Word('Ibu', 'Keluarga'),
  Word('Ini', 'Kata tunjuk'),
  Word('Kakak', 'Keluarga'),
  Word('Kamu', 'Kata ganti'),
  Word('Maaf', 'Ungkapan'),
  Word('Makan', 'Kata kerja'),
  Word('Saya', 'Kata ganti'),
  Word('Selamat pagi', 'Sapaan'),
  Word('Terima kasih', 'Ungkapan'),
  Word('Tolong', 'Ungkapan'),
];

/// Spelling illustrations available in the design export.
const spellAssets = <String, String>{
  'A': 'assets/images/spell_a.png',
  'P': 'assets/images/spell_p.png',
  'E': 'assets/images/spell_e.png',
  'L': 'assets/images/spell_l.png',
};
