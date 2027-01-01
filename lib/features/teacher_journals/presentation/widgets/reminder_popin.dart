import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/retry_id.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Relancer un enseignant, ou plusieurs : chacun reçoit ses propres séances.
Future<void> showReminderPopin(
  BuildContext context,
  TeacherJournalsCubit cubit,
  List<TeacherJournal> teachers,
) => showKubaPopin<void>(
  context,
  ReminderPopin(cubit: cubit, teachers: teachers),
);

class ReminderPopin extends StatefulWidget {
  final TeacherJournalsCubit cubit;
  final List<TeacherJournal> teachers;

  const ReminderPopin({super.key, required this.cubit, required this.teachers});

  @override
  State<ReminderPopin> createState() => _ReminderPopinState();
}

class _ReminderPopinState extends State<ReminderPopin> {
  TextEditingController? _message;
  final _id = RetryId();
  late final _week = TimetableDates.week(context, widget.cubit.shownMonday);
  bool _sending = false;
  String? _sent;
  Failure? _failure;

  TextEditingController get _text => _message ??= TextEditingController(
    text: AppLocalizations.of(context)!.tjnReminderText,
  );

  @override
  void dispose() {
    _message?.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (_sending || _sent != null || text.isEmpty) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final result = await widget.cubit.remind(
      id: _id.of(text),
      teacherIds: [for (final t in widget.teachers) t.teacherId],
      message: text,
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _sending = false;
      result.fold((failure) => _failure = failure, (results) {
        final sent = results.values
            .where((r) => r == ReminderResult.sent)
            .length;
        // Un autre l'a relancé, ou il a rempli entre-temps.
        _sent = sent == 0 ? l10n.tjnRemindedNone : l10n.tjnRemindedCount(sent);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teachers = widget.teachers;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return KubaPopin(
      width: AppDimensions.crsGivePopin,
      leading: const ProgrammeTile(
        color: AppColors.terreCuite,
        icon: Icons.notifications_none_rounded,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: _week,
      title: teachers.length == 1
          ? l10n.tjnRemindOne(TeacherJournalLabels.name(l10n, teachers.single))
          : l10n.tjnRemindMany(teachers.length),
      locked: _sending || _sent != null,
      onSubmit: _send,
      overlay: switch (_sent) {
        final label? => EtConfirmOverlay(
          label: label,
          onDone: () => Navigator.of(context).pop(),
        ),
        null => null,
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (_failure case final failure?)
            EteeloNotice.error(TeacherJournalLabels.failure(l10n, failure)),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (final t in teachers)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        TeacherJournalLabels.name(l10n, t),
                        style: AppTypography.titleSmall,
                      ),
                      for (final s in t.missing)
                        Text(
                          TeacherJournalLabels.session(context, s, full: true),
                          style: muted,
                        ),
                    ],
                  ),
              ],
            ),
          ),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                EteeloTextInput(
                  controller: _text,
                  label: l10n.opgMessage,
                  minLines: 2,
                  maxLines: 5,
                  enabled: !_sending,
                  capitalization: EteeloTextCapitalization.sentence,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(
                      TeacherJournalLimits.reminder,
                    ),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                Text(l10n.tjnReminderNote, style: muted),
              ],
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.cancel,
          tone: KubaButtonTone.outline,
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: teachers.length == 1
              ? l10n.tjnRemind
              : l10n.tjnRemindAll(teachers.length),
          icon: Icons.notifications_none_rounded,
          busy: _sending,
          onPressed: _text.text.trim().isEmpty
              ? null
              : () => unawaited(_send()),
        ),
      ],
    );
  }
}
