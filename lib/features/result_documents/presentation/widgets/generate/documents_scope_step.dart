import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_choices.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/documents_select.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_step_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Pour qui ? » : l'école, un cycle, un niveau, une classe ou un élève.
class DocumentsScopeStep extends StatelessWidget {
  final DocumentsChoices choices;
  final ResultDocumentChoice choice;
  final ValueChanged<ResultDocumentChoice> onChanged;

  const DocumentsScopeStep({
    super.key,
    required this.choices,
    required this.choice,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scope = choice.scope;
    final segments = ResultsBoardSegments<ResultDocumentScope>(
      value: scope,
      items: [
        for (final s in choice.kind.scopes) (s, DocumentsLook.scope(l10n, s)),
      ],
      onChanged: (s) {
        if (s != scope) onChanged(choices.scoped(choice, s));
      },
    );
    return DocumentsStepCard(
      number: 2,
      title: l10n.docStepWho,
      note: choice.kind == ResultDocumentKind.prix ? l10n.docWhoPrizes : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Trop étroite pour ses choix, la bascule défile de côté.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: segments,
          ),
          const SizedBox(height: AppSpacing.md),
          scope == ResultDocumentScope.school
              ? _school(l10n)
              : _lists(context, l10n),
        ],
      ),
    );
  }

  Widget _school(AppLocalizations l10n) {
    final count = choices.catalog.classrooms.length;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppDimensions.docScopeRow),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          choices.catalog.cycles.length == 2
              ? l10n.docWhoSchoolTwo(count)
              : l10n.docWhoSchool(count),
          style: AppTypography.resultsBannerText.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _lists(BuildContext context, AppLocalizations l10n) {
    final path = choices.pathOf(choice);
    final catalog = choices.catalog;
    final scope = choice.scope;
    final deep =
        scope == ResultDocumentScope.classroom ||
        scope == ResultDocumentScope.student;
    ResultDocumentChoice inLevel(String? level) => choice.withScope(
      scope,
      deep ? catalog.classroomsOf(level).firstOrNull?.id : level,
    );
    List<(String?, String)> items(List<ResultsScopeItem> of) => [
      for (final i in of) (i.id, i.label),
    ];
    final narrow = ResultsHeroFrame.isNarrow(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget sized(double width, Widget child) =>
        narrow ? child : SizedBox(width: width * scale, child: child);
    final lists = [
      sized(
        AppDimensions.docSelectCycle,
        DocumentsSelect<String?>(
          label: l10n.rtbPickerCycle,
          placeholder: l10n.rtbPickerCycle,
          value: path.cycleId,
          items: items(choices.cycles),
          onChanged: (id) {
            if (id == path.cycleId) return;
            onChanged(
              scope == ResultDocumentScope.cycle
                  ? choice.withScope(scope, id)
                  : inLevel(choices.levelsOf(id).firstOrNull?.id),
            );
          },
        ),
      ),
      if (scope != ResultDocumentScope.cycle)
        sized(
          AppDimensions.docSelectLevel,
          DocumentsSelect<String?>(
            label: l10n.rtbPickerLevel,
            placeholder: l10n.rtbPickerLevel,
            value: path.levelId,
            items: items(choices.levelsOf(path.cycleId)),
            onChanged: (id) {
              if (id != path.levelId) onChanged(inLevel(id));
            },
          ),
        ),
      if (deep)
        sized(
          AppDimensions.docSelectClassroom,
          DocumentsSelect<String?>(
            label: l10n.rtbPickerClassroom,
            placeholder: l10n.rtbPickerClassroom,
            value: path.classroomId,
            items: [
              for (final c in catalog.classroomsOf(path.levelId))
                (c.id, l10n.rdClassLabel(c.label)),
            ],
            onChanged: (id) {
              if (id == path.classroomId) return;
              onChanged(choice.withScope(scope, id));
            },
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.docCellGap,
      children: [
        if (narrow)
          ...lists
        else
          Wrap(
            spacing: AppDimensions.docCellGap,
            runSpacing: AppDimensions.docCellGap,
            children: lists,
          ),
        if (scope == ResultDocumentScope.student)
          _student(l10n, path.classroomId),
      ],
    );
  }

  Widget _student(AppLocalizations l10n, String? classroomId) =>
      BlocBuilder<DocumentsRosterCubit, DocumentsRosterState>(
        builder: (context, roster) {
          final own = roster.classroomId == classroomId;
          final students = own ? roster.students : const <ClassroomMember>[];
          return DocumentsSelect<String?>(
            label: l10n.docPickStudent,
            placeholder: own && !roster.loading && students.isEmpty
                ? l10n.docNoStudent
                : l10n.docPickStudentHint,
            value: choice.studentId,
            items: [
              for (final s in students)
                (s.studentId, DocumentsRosterCubit.nameOf(s)),
            ],
            onChanged: (id) => onChanged(
              choice.withScope(choice.scope, choice.scopeId, studentId: id),
            ),
          );
        },
      );
}
