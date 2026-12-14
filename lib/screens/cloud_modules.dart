import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../admin/admin_screens.dart';
import '../services/migrasi_modul_service.dart';
import '../services/modul_service.dart';

class CloudModulesScreen extends StatefulWidget {
  final bool isAdmin;

  const CloudModulesScreen({super.key, required this.isAdmin});

  @override
  State<CloudModulesScreen> createState() => _CloudModulesScreenState();
}

class _CloudModulesScreenState extends State<CloudModulesScreen> {
  final ModulService service = ModulService();

  bool sedangMigrasi = false;
  
  void _info(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  // FORM TAMBAH DAN EDIT MODUL
  Future<void> bukaForm({
    String? id,
    String titleAwal = '',
    String descriptionAwal = '',
  }) async {
    if (!widget.isAdmin) return;

    final titleController = TextEditingController(text: titleAwal);

    final descriptionController = TextEditingController(text: descriptionAwal);

    bool sedangMenyimpan = false;

    String? errorJudul;
    String? errorForm;
    String? pesanSukses;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(id == null ? 'Tambah Modul' : 'Edit Modul'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  maxLength: 100,
                  onChanged: (_) {
                    if (errorJudul != null) {
                      setDialogState(() => errorJudul = null);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Judul Modul',
                    errorText: errorJudul,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Modul',
                  ),
                ),
                if (errorForm != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorForm!,
                    style: TextStyle(
                      color: Theme.of(dialogContext).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  sedangMenyimpan ? null : () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: sedangMenyimpan
                  ? null
                  : () async {
                      final title = titleController.text.trim();

                      final description = descriptionController.text.trim();

                      if (title.isEmpty) {
                        setDialogState(() {
                          errorJudul = 'Judul modul wajib diisi.';
                        });
                        return;
                      }

                      setDialogState(() {
                        sedangMenyimpan = true;
                        errorForm = null;
                      });

                      try {
                        if (id == null) {
                          await service.tambahModul(
                            title: title,
                            description: description,
                          );
                        } else {
                          await service.ubahModul(
                            id: id,
                            title: title,
                            description: description,
                          );
                        }

                        pesanSukses = id == null
                            ? 'Modul ditambahkan sebagai Draft. Isi materi & '
                                'kuis lewat menu ⋮, lalu publikasikan.'
                            : 'Judul dan deskripsi modul diperbarui.';

                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } catch (e) {
                        if (!dialogContext.mounted) return;

                        setDialogState(() {
                          sedangMenyimpan = false;
                          errorForm = 'Gagal menyimpan: ${pesanError(e)}';
                        });
                      }
                    },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    final pesan = pesanSukses;
    if (pesan != null) _info(pesan);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      titleController.dispose();
      descriptionController.dispose();
    });
  }

  // HAPUS MODUL
  Future<void> hapusModul(String id) async {
    if (!widget.isAdmin) return;

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Modul?'),
        content: const Text('Modul yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    try {
      await service.hapusModul(id);
      _info('Modul berhasil dihapus.');
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: ${pesanError(e)}')),
      );
    }
  }

  Future<void> ubahPublikasi(String id, bool published) async {
    try {
      await service.ubahPublikasi(id: id, published: published);
      _info(
        published
            ? 'Modul dipublikasikan dan sekarang terlihat oleh user.'
            : 'Modul dijadikan draft dan disembunyikan dari user.',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status publikasi: ${pesanError(e)}'),
        ),
      );
    }
  }

  // SIAPKAN LIMA MODUL BAWAAN DAN KONTEN AWAL
  Future<void> migrasiModulLama() async {
    if (!widget.isAdmin || sedangMigrasi) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Siapkan Konten Modul Awal'),
        content: const Text(
          'Siapkan lima modul awal beserta materi dan kuis pengantar. '
          'Data materi atau kuis yang sudah ada tidak akan ditimpa. '
          'Ilustrasi yang digunakan merupakan aset bawaan aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Siapkan Konten'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    setState(() {
      sedangMigrasi = true;
    });

    try {
      final hasil = await MigrasiModulService().migrasiModulBawaan();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selesai: ${hasil.modulBaru} modul baru, '
            '${hasil.materiBaru} materi, ${hasil.soalBaru} soal ditambahkan. '
            'Konten lama tetap dipertahankan.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Migrasi gagal: ${pesanError(e)}')));
    } finally {
      if (mounted) {
        setState(() {
          sedangMigrasi = false;
        });
      }
    }
  }

  // HALAMAN PENGELOLAAN MODUL ADMIN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Modul')),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton(
              onPressed: () => bukaForm(),
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          // TOMBOL MIGRASI KHUSUS ADMIN
          if (widget.isAdmin)
            Padding(
              padding: const EdgeInsets.all(12),
              child: ElevatedButton.icon(
                onPressed: sedangMigrasi ? null : migrasiModulLama,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(
                  sedangMigrasi
                      ? 'Menyiapkan konten...'
                      : 'Siapkan 5 Modul Bawaan',
                ),
              ),
            ),

          // DAFTAR MODUL FIRESTORE
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: service.getModuls(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Gagal memuat modul. Periksa koneksi.'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final documents = snapshot.data!.docs;

                if (documents.isEmpty) {
                  return const Center(child: Text('Belum ada modul.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    final document = documents[index];
                    final data = document.data();

                    final title = data['title']?.toString() ?? '';

                    final description = data['description']?.toString() ?? '';
                    final published = ModulService.isPublished(data);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.menu_book_outlined),
                        title: Text(title),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (description.isNotEmpty) Text(description),
                            Text(published ? 'Dipublikasikan' : 'Draft'),
                          ],
                        ),
                        trailing: widget.isAdmin
                            ? PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'publication') {
                                    ubahPublikasi(document.id, !published);
                                  } else if (value == 'content') {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ModulEditor(modulId: document.id),
                                      ),
                                    );
                                  } else if (value == 'edit') {
                                    bukaForm(
                                      id: document.id,
                                      titleAwal: title,
                                      descriptionAwal: description,
                                    );
                                  } else if (value == 'delete') {
                                    hapusModul(document.id);
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'publication',
                                    child: Text(
                                      published
                                          ? 'Jadikan Draft'
                                          : 'Publikasikan',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit Judul & Deskripsi'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'content',
                                    child: Text('Edit Materi & Kuis'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Hapus Modul'),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
