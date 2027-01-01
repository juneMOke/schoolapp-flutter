import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_sheet_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/reminder_popin.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/remark_thread.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/seance_popin.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/sheet_courses_panel.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/sheet_lessons_panel.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/teacher_sheet_hero.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/visa_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le journal d'un enseignant : un jour de sa semaine, son visa, les
/// remarques, et où en sont ses cours.
class TeacherSheetView extends StatefulWidget {
  final TeacherJournalsState state;
  final TeacherJournalsCubit cubit;
  final bool online;

  const TeacherSheetView({
    super.key,
    required this.state,
    required this.cubit,
    required this.online,
  });

  @override
  State<TeacherSheetView> createState() => _TeacherSheetViewState();
}

class _TeacherSheetViewState extends State<TeacherSheetView> {
  TeacherSheetCubit get _sheets => context.read<TeacherSheetCubit>();

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(TeacherSheetView old) {
    super.didUpdateWidget(old);
    _follow();
  }

  void _follow() => _sheets.show(widget.state.teacherId!, widget.state.monday);

  void _open(SheetDay day, int index) => unawaited(
    showKubaPopin<void>(
      context,
      BlocProvider<TeacherSheetCubit>.value(
        value: _sheets,
        child: SheetSeancePopin(
          date: day.date,
          index: index,
          online: widget.online,
        ),
      ),
    ),
  );

  Future<void> _remind(TeacherJournal teacher) async {
    final sheets = _sheets;
    await showReminderPopin(context, widget.cubit, [teacher]);
    unawaited(sheets.load(quiet: true));
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherSheetCubit, TeacherSheetState>(
        builder: (context, state) {
          final sheet = state.sheet;
          final day = sheet?.on(widget.state.day) ?? sheet?.openingDay;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              TeacherSheetHero(
                cubit: widget.cubit,
                sheet: sheet,
                selected: day?.date,
              ),
              switch (state.load) {
                JournalsLoad.loading => const ProgrammesSkeleton(),
                JournalsLoad.failure => ProgrammesResultsErrorState(
                  failure: state.failure,
                  onRetry: () => unawaited(_sheets.load()),
                ),
                JournalsLoad.ready when sheet != null && day != null =>
                  EtStepSwitcher(
                    stepKey: day.date,
                    forward: true,
                    child: _day(context, sheet, day),
                  ),
                JournalsLoad.ready => const SizedBox.shrink(),
              },
            ],
          );
        },
      );

  Widget _day(BuildContext context, TeacherJournalSheet sheet, SheetDay day) {
    final l10n = AppLocalizations.of(context)!;
    final sheets = _sheets;
    final teacher = sheet.teacher;
    final online = widget.online;
    final canSign =
        day.day.state != JournalDayState.none ||
        day.day.visa != null ||
        day.lines.any((l) => !l.line.isBlank);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        SheetLessonsPanel(
          day: day,
          onOpen: (i) => _open(day, i),
          onRemind:
              online && teacher.missing.isNotEmpty && !teacher.remindedToday
              ? () => unawaited(_remind(teacher))
              : null,
        ),
        if (canSign)
          VisaPanel(
            key: ValueKey(day.date),
            day: day,
            onSign: online ? () => _signed(sheets.sign(day.date)) : null,
            onUnsign: online ? () => _signed(sheets.unsign(day.date)) : null,
          ),
        ResultsPanel(
          icon: Icons.chat_bubble_outline_rounded,
          tone: AppColors.bleuArdoise,
          toneSoft: AppColors.bleuArdoiseSoft,
          title: l10n.tjnDayRemarks,
          subtitle: l10n.tjnDayRemarksHint,
          child: RemarkThread(
            key: ValueKey(day.date),
            remarks: day.dayRemarks,
            label: l10n.tjnRemarkOnDay,
            onSend: online
                ? (id, text) =>
                      sheets.remark(id: id, date: day.date, text: text)
                : null,
          ),
        ),
        if (sheet.courses.isNotEmpty) SheetCoursesPanel(sheet.courses),
      ],
    );
  }

  /// La liste compte les journées à viser : elle se relit aussi.
  Future<T> _signed<T>(Future<T> gesture) async {
    final result = await gesture;
    unawaited(widget.cubit.load(quiet: true));
    return result;
  }
}
