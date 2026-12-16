import 'package:material_ui/material_ui.dart';

import '../admin_theme.dart';

class AdminTabHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? action;
  const AdminTabHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(eyebrow.toUpperCase(),
                        style:
                            AdminText.eyebrow(color: AdminColors.primaryDark)),
                    const SizedBox(height: 4),
                    Semantics(
                      header: true,
                      child: Text(title, style: AdminText.tabTitle()),
                    ),
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: AdminText.caption()),
          ],
        ],
      );
}
