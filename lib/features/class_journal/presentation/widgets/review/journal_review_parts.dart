import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_review_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/message_composer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les remarques de la direction et leurs réponses. Les montrer vaut lecture.
class JournalRemarkList extends StatefulWidget {
  final List<ReviewRemark> remarks;

  /// Le journal est à l'enseignant : il lit, il répond.
  final bool editable;

  const JournalRemarkList({
    super.key,
    required this.remarks,
    required this.editable,
  });

  @override
  State<JournalRemarkList> createState() => _JournalRemarkListState();
}

class _JournalRemarkListState extends State<JournalRemarkList> {
  String? _answering;

  @override
  void initState() {
    super.initState();
    _seen();
  }

  @override
  void didUpdateWidget(JournalRemarkList old) {
    super.didUpdateWidget(old);
    if (old.remarks != widget.remarks) _seen();
  }

  void _seen() {
    final unread = [
      for (final r in widget.remarks)
        if (!r.read) r.id,
    ];
    if (!widget.editable || unread.isEmpty) return;
    final cubit = context.read<JournalReviewCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!cubit.isClosed) unawaited(cubit.markRead(unread));
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [for (final r in widget.remarks) _thread(context, r)],
  );

  Widget _thread(BuildContext context, ReviewRemark remark) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<JournalReviewCubit>();
    return Column(
      key: ValueKey(remark.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        MessageBubble(
          text: remark.text,
          detail: [
            ?remark.by,
            TeacherJournalLabels.moment(context, remark.at),
          ].join(' · '),
        ),
        for (final reply in remark.replies)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.xl),
            child: MessageBubble(
              fromTeacher: true,
              text: reply.text,
              detail: [
                TeacherJournalLabels.moment(context, reply.at),
                switch (reply.syncState) {
                  RecordSyncState.synced => l10n.crsRvReplySent,
                  RecordSyncState.pending => l10n.crsRvReplyKept,
                  RecordSyncState.failed => l10n.crsRvReplyRefused,
                },
              ].join(' · '),
            ),
          ),
        if (_answering == remark.id)
          MessageComposer(
            label: l10n.tjnYourAnswer,
            sendLabel: l10n.tjnAnswer,
            onSend: (id, text) => cubit.reply(remark.id, id, text),
            onClose: () => setState(() => _answering = null),
          )
        else if (widget.editable)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: KubaButton(
              label: remark.replies.isEmpty
                  ? l10n.tjnAnswer
                  : l10n.crsRvAnswerAgain,
              icon: Icons.reply_rounded,
              tone: KubaButtonTone.outline,
              squared: true,
              dense: true,
              onPressed: () => setState(() => _answering = remark.id),
            ),
          ),
      ],
    );
  }
}

/// Ce que la direction attend : des séances à remplir, des remarques à lire
/// un autre jour. Chaque bandeau y emmène.
class JournalReviewNotices extends StatelessWidget {
  final JournalReview review;
  final (ReviewReminder, List<RemindedSession>)? pending;
  final DateTime selected;
  final ValueChanged<DateTime> onDay;

  const JournalReviewNotices({
    super.key,
    required this.review,
    required this.pending,
    required this.selected,
    required this.onDay,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unread = review.unreadDays.where((d) => d != selected).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pending case (final reminder, final left))
          EteeloNotice.warning(
            [
              l10n.crsRvReminder(
                reminder.by ?? l10n.crsRvManagement,
                TeacherJournalLabels.moment(context, reminder.at),
                left.length,
              ),
              reminder.text,
            ].join('\n'),
            action: left.any((s) => s.day == selected)
                ? null
                : _go(l10n.crsRvFill, left.first.day),
          ),
        if (unread != null)
          EteeloNotice.warning(
            l10n.crsRvUnread(TimetableDates.weekdayDay(context, unread)),
            action: _go(l10n.crsRvRead, unread),
          ),
      ],
    );
  }

  Widget _go(String label, DateTime day) => KubaButton(
    label: label,
    tone: KubaButtonTone.outline,
    squared: true,
    dense: true,
    onPressed: () => onDay(day),
  );
}

/// « Visée », et les remarques d'une séance.
class JournalReviewPills extends StatelessWidget {
  final JournalLine line;
  final DateTime day;
  final JournalReview review;

  const JournalReviewPills({
    super.key,
    required this.line,
    required this.day,
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remarks = review.onLine(line, day).length;
    final signed = review.locks(line, day);
    if (!signed && remarks == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          if (signed)
            EteeloTonePill(
              icon: Icons.approval_outlined,
              label: l10n.tjnDaySigned,
              ink: AppColors.vertSavane,
              soft: AppColors.crsDoneSoft,
            ),
          if (remarks > 0)
            EteeloTonePill(
              icon: Icons.chat_bubble_outline_rounded,
              label: l10n.tjnRemarks(remarks),
              ink: AppColors.warningInk,
              soft: AppColors.crsTodoSoft,
            ),
        ],
      ),
    );
  }
}
