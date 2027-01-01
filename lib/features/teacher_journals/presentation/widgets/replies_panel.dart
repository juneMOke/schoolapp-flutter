import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/message_composer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les réponses non lues : les lire, y répondre, ou voir la journée.
class RepliesPanel extends StatefulWidget {
  final List<UnreadReply> replies;
  final TeacherJournalsCubit cubit;
  final bool online;

  const RepliesPanel({
    super.key,
    required this.replies,
    required this.cubit,
    required this.online,
  });

  @override
  State<RepliesPanel> createState() => _RepliesPanelState();
}

class _RepliesPanelState extends State<RepliesPanel> {
  /// La réponse à laquelle on écrit, et celle qui se range.
  String? _answering;
  String? _busy;

  Future<void> _read(UnreadReply reply) async {
    setState(() => _busy = reply.id);
    final failure = await widget.cubit.markRead(reply);
    if (!mounted) return;
    setState(() => _busy = null);
    final l10n = AppLocalizations.of(context)!;
    failure == null
        ? AppSnackBar.showSuccess(context, l10n.tjnReplyRead)
        : AppSnackBar.showError(
            context,
            TeacherJournalLabels.failure(l10n, failure),
          );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      for (final reply in widget.replies)
        Container(
          key: ValueKey(reply.id),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.border),
          ),
          child: _card(context, reply),
        ),
    ],
  );

  Widget _card(BuildContext context, UnreadReply reply) {
    final l10n = AppLocalizations.of(context)!;
    final words = reply.name.split(RegExp(r'\s+'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        SuiviLead(
          tile: PersonAvatar(
            firstName: words.first,
            lastName: words.length > 1 ? words.last : '',
            personId: reply.teacherId,
            size: AppDimensions.crsTile,
          ),
          title: l10n.tjnCivility(reply.sex ?? '', reply.name),
          subtitle: [
            TeacherJournalLabels.day(context, reply.date),
            [
              reply.subject,
              reply.className,
            ].where((s) => s.isNotEmpty).join(' '),
          ].where((s) => s.isNotEmpty).join(', '),
        ),
        MessageBubble(
          text: reply.remark,
          detail: l10n.tjnRemarkBy(reply.remarkBy ?? '—'),
        ),
        MessageBubble(
          fromTeacher: true,
          text: reply.text,
          detail: TeacherJournalLabels.moment(context, reply.at),
        ),
        if (_answering == reply.id)
          MessageComposer(
            label: l10n.tjnYourAnswer,
            sendLabel: l10n.tjnAnswer,
            onSend: (id, text) => widget.cubit.answer(reply, id, text),
            onClose: () => setState(() => _answering = null),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              KubaButton(
                label: l10n.tjnMarkRead,
                icon: Icons.check_rounded,
                tone: KubaButtonTone.outline,
                squared: true,
                dense: true,
                busy: _busy == reply.id,
                onPressed: widget.online && _busy == null
                    ? () => unawaited(_read(reply))
                    : null,
              ),
              KubaButton(
                label: l10n.tjnAnswer,
                icon: Icons.reply_rounded,
                tone: KubaButtonTone.outline,
                squared: true,
                dense: true,
                onPressed: widget.online
                    ? () => setState(() => _answering = reply.id)
                    : null,
              ),
              if (widget.cubit.canShow(reply.date))
                KubaButton(
                  label: l10n.tjnSeeDay,
                  icon: Icons.menu_book_outlined,
                  tone: KubaButtonTone.outline,
                  squared: true,
                  dense: true,
                  onPressed: () => widget.cubit.openTeacher(
                    reply.teacherId,
                    day: reply.date,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
