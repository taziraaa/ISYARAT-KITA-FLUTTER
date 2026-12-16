import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';
import '../widgets/admin_sheet.dart';

enum ModulAction { togglePublish, editInfo, editContent, delete }

Future<ModulAction?> showModulActionSheet(
  BuildContext context, {
  required String title,
  required bool published,
}) =>
    showAdminSheet<ModulAction>(
      context,
      (ctx) => AdminSheet(title: title, children: [
        _row(ctx,
            icon: published
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            label: published ? 'Jadikan draft' : 'Terbitkan modul',
            color: AdminColors.primary,
            action: ModulAction.togglePublish),
        const Divider(height: 1, color: AdminColors.border),
        _row(ctx,
            icon: Icons.edit_outlined,
            label: 'Edit judul dan deskripsi',
            color: AdminColors.ink,
            action: ModulAction.editInfo),
        const Divider(height: 1, color: AdminColors.border),
        _row(ctx,
            icon: Icons.checklist,
            label: 'Edit materi dan kuis',
            color: AdminColors.ink,
            action: ModulAction.editContent),
        const Divider(height: 1, color: AdminColors.border),
        _row(ctx,
            icon: Icons.delete_outline,
            label: 'Hapus modul',
            color: AdminColors.dangerStrong,
            action: ModulAction.delete),
      ]),
    );

Widget _row(
  BuildContext ctx, {
  required IconData icon,
  required String label,
  required Color color,
  required ModulAction action,
}) =>
    InkWell(
      onTap: () => Navigator.pop(ctx, action),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label,
                  style: AppText.base(
                      size: 15, weight: FontWeight.w600, color: color)),
            ),
          ],
        ),
      ),
    );
