import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/message_composer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les remarques d'une séance ou d'une journée, leurs réponses, et de quoi
/// en faire une autre.
class RemarkThread extends StatefulWidget {
  final List<JournalRemark> remarks;
  final String label;

  /// Nul : hors connexion, le fil se lit seulement.
  final Future<Failure?> Function(String id, String text)? onSend;

  const RemarkThread({
    super.key,
    required this.remarks,
    required this.label,
    required this.onSend,
  });

  @override
  State<RemarkThread> createState() => _RemarkThreadState();
}

class _RemarkThreadState extends State<RemarkThread> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSend = widget.onSend;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final remark in widget.remarks) ...[
          MessageBubble(
            text: remark.text,
            detail: [
              ?remark.by,
              TeacherJournalLabels.moment(context, remark.at),
              remark.readAt == null ? l10n.tjnRemarkSent : l10n.tjnRemarkRead,
            ].join(' · '),
          ),
          for (final reply in remark.replies)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.xl),
              child: MessageBubble(
                fromTeacher: true,
                text: reply.text,
                detail: TeacherJournalLabels.moment(context, reply.at),
              ),
            ),
        ],
        if (_writing && onSend != null)
          MessageComposer(
            label: widget.label,
            hint: l10n.tjnRemarkHint,
            sendLabel: l10n.opgSend,
            suggestions: [
              l10n.tjnSuggestGood,
              l10n.tjnSuggestGoal,
              l10n.tjnSuggestStory,
              l10n.tjnSuggestPupils,
            ],
            onSend: onSend,
            onClose: () => setState(() => _writing = false),
          )
        else if (onSend != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _writing = true),
              icon: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: AppDimensions.agendaActionIcon,
              ),
              label: Text(l10n.tjnRemarkDo),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.bleuArdoise,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
              ),
            ),
          )
        else if (widget.remarks.isEmpty)
          Text(l10n.tjnNoRemark),
      ],
    );
  }
}
