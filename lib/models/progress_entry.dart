/// Hasil kuis terakhir pengguna untuk satu modul
/// (`users/{uid}/progress/{modulId}`).
class ProgressEntry {
  const ProgressEntry({
    required this.modulId,
    required this.lastScore,
    this.totalQuestions,
    this.lastAttemptAt,
  });

  final String modulId;
  final int lastScore;
  final int? totalQuestions;
  final DateTime? lastAttemptAt;

  /// `null` bila dokumen belum punya `lastScore` numerik (belum dikerjakan).
  static ProgressEntry? tryParse(String modulId, Map<String, dynamic> data) {
    final score = data['lastScore'];
    if (score is! num) return null;
    final total = data['totalQuestions'];
    final at = data['lastAttemptAt'];
    return ProgressEntry(
      modulId: modulId,
      lastScore: score.toInt(),
      totalQuestions: total is num ? total.toInt() : null,
      lastAttemptAt: at is DateTime ? at : null,
    );
  }
}
