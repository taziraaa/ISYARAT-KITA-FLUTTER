import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/modul_service.dart';

class ModulRow {
  final String id;
  final String title;
  final String description;
  final bool published;
  final String? coverAsset;
  final int order;
  const ModulRow({
    required this.id,
    required this.title,
    required this.description,
    required this.published,
    required this.coverAsset,
    required this.order,
  });

  factory ModulRow.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final data = d.data();
    final raw = data['order'];
    var order = 1 << 30;
    if (raw is num) {
      order = raw.toInt();
    } else {
      final m = RegExp(r'^modul-(\d+)$').firstMatch(d.id);
      if (m != null) order = int.parse(m.group(1)!);
    }
    final cover = data['coverAsset']?.toString().trim();
    return ModulRow(
      id: d.id,
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      published: ModulService.isPublished(data),
      coverAsset: (cover == null || cover.isEmpty) ? null : cover,
      order: order,
    );
  }

  static List<ModulRow> fromSnapshot(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = [for (final d in snap.docs) ModulRow.fromDoc(d)];
    list.sort((a, b) {
      final c = a.order.compareTo(b.order);
      return c != 0
          ? c
          : a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    return list;
  }
}
