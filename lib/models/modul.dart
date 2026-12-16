/// Ringkasan sebuah modul (dokumen `moduls/{id}`), tanpa materi dan soal.
class Modul {
  const Modul({
    required this.id,
    required this.title,
    this.description = '',
    this.order = unordered,
    this.published = true,
    this.coverAsset,
  });

  /// Urutan untuk modul yang tidak punya field `order` maupun id `modul-N`.
  static const unordered = 1 << 30;

  final String id;
  final String title;
  final String description;
  final int order;

  /// Dokumen lama tanpa field `published` dianggap sudah terbit.
  final bool published;

  /// Path aset ilustrasi bawaan, `null` bila tidak ada.
  final String? coverAsset;

  /// Modul bawaan memakai id `modul-01` dst.
  bool get isBuiltin => RegExp(r'^modul-\d+$').hasMatch(id);

  factory Modul.fromMap(String id, Map<String, dynamic> data) {
    final rawOrder = data['order'];
    var order = unordered;
    if (rawOrder is num) {
      order = rawOrder.toInt();
    } else {
      final match = RegExp(r'^modul-(\d+)$').firstMatch(id);
      if (match != null) order = int.parse(match.group(1)!);
    }
    final cover = data['coverAsset']?.toString().trim();
    return Modul(
      id: id,
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      order: order,
      published: data['published'] != false,
      coverAsset: (cover == null || cover.isEmpty) ? null : cover,
    );
  }

  /// Urut berdasarkan `order`, lalu judul (tanpa membedakan huruf besar/kecil).
  static int compare(Modul a, Modul b) {
    final byOrder = a.order.compareTo(b.order);
    if (byOrder != 0) return byOrder;
    return a.title.toLowerCase().compareTo(b.title.toLowerCase());
  }
}
