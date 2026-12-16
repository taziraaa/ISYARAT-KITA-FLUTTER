import 'dart:typed_data';

import '../services/module_media.dart';

/// Satu materi pada subkoleksi `moduls/{id}/materi`.
class Materi {
  const Materi({
    required this.id,
    required this.title,
    required this.body,
    this.order = 9999,
    this.assetPath,
    this.youtubeUrl,
    this.images = const [],
  });

  final String id;
  final String title;
  final String body;
  final int order;
  final String? assetPath;
  final String? youtubeUrl;
  final List<Uint8List> images;

  factory Materi.fromMap(String id, Map<String, dynamic> data) => Materi(
        id: id,
        title: data['title']?.toString() ?? '',
        body: data['body']?.toString() ?? '',
        order: orderFromData(data, id, 'materi'),
        assetPath: data['assetPath']?.toString(),
        youtubeUrl: data['youtubeUrl']?.toString(),
        images: decodeModuleImages(data['images']),
      );

  /// Nomor urut dari field `order`, atau dari angka di akhir id
  /// (`materi-03` -> 3); 9999 bila tidak ada.
  static int orderFromData(Map<String, dynamic> data, String id, String prefix) {
    final order = data['order'];
    if (order is num) return order.toInt();
    final match = RegExp('(?:${RegExp.escape(prefix)}-)?(\\d+)\$').firstMatch(id);
    return match == null ? 9999 : int.parse(match.group(1)!);
  }
}

/// Daftar materi satu modul beserta info apakah datanya berasal dari cache
/// lokal (belum tersinkron dengan server).
class DaftarMateri {
  const DaftarMateri(this.items, {this.fromCache = false});

  final List<Materi> items;
  final bool fromCache;
}
