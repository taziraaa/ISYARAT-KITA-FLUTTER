import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../models/modul_draft.dart';
import '../admin_theme.dart';

class QuizCard extends StatelessWidget {
  final int number;
  final SoalDraft question;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const QuizCard({
    super.key,
    required this.number,
    required this.question,
    required this.expanded,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final letter = String.fromCharCode(65 + question.correct);
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: expanded ? AdminColors.primary : AdminColors.border,
          width: expanded ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('SOAL $number',
                        style:
                            AdminText.eyebrow(color: AdminColors.primaryDark)),
                  ),
                  IconButton(
                    tooltip: 'Edit soal $number',
                    constraints:
                        const BoxConstraints(minWidth: 48, minHeight: 48),
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined,
                        color: AdminColors.primary),
                  ),
                  IconButton(
                    tooltip: 'Hapus soal $number',
                    constraints:
                        const BoxConstraints(minWidth: 48, minHeight: 48),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline,
                        color: AdminColors.danger),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        question.text,
                        maxLines: expanded ? null : 2,
                        overflow: expanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: AppText.base(size: 15, weight: FontWeight.w600),
                      ),
                    ),
                    if (question.image != null) ...[
                      const SizedBox(width: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(question.image!,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            cacheWidth: 200,
                            gaplessPlayback: true),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (expanded)
                for (var k = 0; k < question.options.length; k++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, right: 12),
                    child: AnswerOption(
                      letter: String.fromCharCode(65 + k),
                      text: question.options[k].text,
                      correct: question.correct == k,
                    ),
                  )
              else
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.format_list_bulleted,
                          size: 16, color: AdminColors.inkMuted),
                      const SizedBox(width: 8),
                      Text(
                        '${question.options.length} pilihan · '
                        'jawaban benar: $letter',
                        style: AdminText.caption(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnswerOption extends StatelessWidget {
  final String letter;
  final String text;
  final bool correct;
  const AnswerOption({
    super.key,
    required this.letter,
    required this.text,
    required this.correct,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Jawaban $letter, $text${correct ? ', benar' : ''}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: correct ? AdminColors.safeBg : AdminColors.field,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: correct ? AdminColors.safe : AdminColors.border,
            ),
          ),
          child: Row(
            children: [
              if (correct)
                const Icon(Icons.check_circle,
                    size: 28, color: AdminColors.safe)
              else
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AdminColors.tint,
                    shape: BoxShape.circle,
                  ),
                  child: Text(letter,
                      style: AppText.base(
                          size: 13,
                          weight: FontWeight.w700,
                          color: AdminColors.primaryDark)),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    style: AppText.base(
                        size: 14,
                        color:
                            correct ? AdminColors.safeText : AdminColors.ink)),
              ),
              if (correct) ...[
                const SizedBox(width: 8),
                Text('Benar',
                    style: AppText.base(
                        size: 13,
                        weight: FontWeight.w700,
                        color: AdminColors.safeText)),
              ],
            ],
          ),
        ),
      );
}
