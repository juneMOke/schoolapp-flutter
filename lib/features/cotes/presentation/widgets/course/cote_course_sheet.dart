import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_resize.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_bar.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_card.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_complete.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_keys.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_one.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fiche d'un cours pour une étape : la barre collée, le rappel des touches,
/// « cours complet », puis la grille — ou, au téléphone, un élève à la fois. À
/// chaque cours les lignes arrivent en cascade ; pendant la frappe, rien ne
/// rejoue.
class CoteCourseSheet extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteSheetLayout layout;

  /// Le prochain cours incomplet de l'étape (R9) ; `null` : tous saisis.
  final CoteCours? next;
  final VoidCallback onGoNext;

  /// Téléphone : un élève à la fois, ou toute la liste ; l'élève montré.
  final bool oneByOne;
  final ValueChanged<bool> onOneByOne;
  final String studentId;
  final ValueChanged<String> onStudent;

  const CoteCourseSheet({
    super.key,
    required this.data,
    required this.layout,
    required this.next,
    required this.onGoNext,
    required this.oneByOne,
    required this.onOneByOne,
    required this.studentId,
    required this.onStudent,
  });

  bool get _phone => layout == CoteSheetLayout.phone;

  @override
  Widget build(BuildContext context) => ResultsStickyFrame(
    top: AppSpacing.sm,
    sticky: CoteCourseBar(data: data, compact: _phone),
    builder: (context, slot) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        slot,
        // Au téléphone, la cible de la bascule apporte le reste de l'écart.
        SizedBox(height: _phone ? AppSpacing.tight : AppSpacing.md),
        ..._phone ? _phoneBody(context) : _gridBody(context),
      ],
    ),
  );

  Widget _complete() => EtResize(
    duration: AppMotion.layout,
    child: data.complete && !data.locked
        ? Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: CoteCourseComplete(
              branche: data.cours.branche,
              stepName: data.stepName,
              next: next,
              onGoNext: onGoNext,
            ),
          )
        : const SizedBox(width: double.infinity),
  );

  /// La case suivante change avec le focus : le bouton l'écoute.
  Widget _nextEmpty() => ListenableBuilder(
    listenable: data.focus,
    builder: (context, _) {
      final next = data.focus.nextStudentToFill(data.isEmpty);
      final eleve = data.eleves.where((e) => e.studentId == next).firstOrNull;
      if (eleve == null) return const SizedBox.shrink();
      return CoteNextEmptyButton(
        name: eleve.lastName,
        onPressed: () => data.focus.goToNextEmpty(data.isEmpty),
      );
    },
  );

  List<Widget> _gridBody(BuildContext context) => [
    if (!data.locked) ...[
      // Faute de place, le bouton passe dessous : le rappel garde sa ligne.
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [const CoteCourseKeys(), _nextEmpty()],
      ),
      const SizedBox(height: AppSpacing.md),
    ],
    _complete(),
    _grid(),
  ];

  Widget _grid() => LayoutBuilder(
    builder: (context, constraints) {
      final widths = CoteCourseRowWidths.of(
        context,
        data: data,
        width: constraints.maxWidth,
        reminder: layout == CoteSheetLayout.gridWide,
      );
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.coteCardRadius),
          border: Border.all(color: AppColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.coteCardRadius),
          child: EteeloMinWidthScroll(
            minWidth: widths.minWidth(data),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CoteCourseHeaderRow(data: data, widths: widths),
                for (final (i, eleve) in data.eleves.indexed)
                  _enter(
                    i,
                    eleve,
                    CoteCourseRowView(
                      data: data,
                      eleve: eleve,
                      number: i + 1,
                      widths: widths,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _enter(int index, CoteEleve eleve, Widget child) => ResultsCascade(
    key: ValueKey('${data.replayKey}|${eleve.studentId}'),
    index: index,
    stagger: AppMotion.gridStagger,
    child: child,
  );

  List<Widget> _phoneBody(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ResultsSegmented<bool>(
          value: oneByOne,
          slim: true,
          options: [(true, l10n.coteOneMode), (false, l10n.coteOneList)],
          onChanged: onOneByOne,
        ),
      ),
      const SizedBox(height: AppSpacing.tight),
      _complete(),
      if (oneByOne)
        CoteCourseOne(
          data: data,
          studentId: studentId,
          onStudent: onStudent,
          next: next,
          onGoNext: onGoNext,
        )
      else ...[
        if (data.firstToFill != null) ...[
          Align(alignment: AlignmentDirectional.centerEnd, child: _nextEmpty()),
          const SizedBox(height: AppSpacing.md),
        ],
        DecoratedBox(
          decoration: coteCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, eleve) in data.eleves.indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                _enter(
                  i,
                  eleve,
                  CoteCourseCard(
                    data: data,
                    eleve: eleve,
                    stickyHeight: AppDimensions.coteBarHeightPhone,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ];
  }
}
