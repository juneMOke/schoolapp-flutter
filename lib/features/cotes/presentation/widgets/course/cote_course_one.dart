import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_card.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_inputs.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_labelled_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_row_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_statut_buttons.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Un élève à la fois » (R11) : une grande case, Absent · Dispensé, puis
/// l'élève suivant — au bouton, à Entrée ou en glissant.
class CoteCourseOne extends StatefulWidget {
  final CoteCourseSheetData data;
  final String studentId;
  final ValueChanged<String> onStudent;

  /// Le prochain cours incomplet, proposé après le dernier élève.
  final CoteCours? next;
  final VoidCallback onGoNext;

  const CoteCourseOne({
    super.key,
    required this.data,
    required this.studentId,
    required this.onStudent,
    required this.next,
    required this.onGoNext,
  });

  @override
  State<CoteCourseOne> createState() => _CoteCourseOneState();
}

class _CoteCourseOneState extends State<CoteCourseOne> {
  bool _backwards = false;
  bool _moved = false;

  List<CoteEleve> get _eleves => widget.data.eleves;
  int get _index => _indexOf(widget.studentId);
  int _indexOf(String id) =>
      _eleves.indexWhere((e) => e.studentId == id).clamp(0, _eleves.length - 1);

  @override
  void didUpdateWidget(covariant CoteCourseOne oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId == widget.studentId) return;
    _moved = true;
    _backwards = _indexOf(widget.studentId) < _indexOf(oldWidget.studentId);
  }

  void _go(int step) {
    final at = _index + step;
    if (at < 0 || at >= _eleves.length) return;
    widget.onStudent(_eleves[at].studentId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = widget.data;
    final index = _index;
    final eleve = _eleves[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Progress(data: data, index: index),
        const SizedBox(height: AppSpacing.md),
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final speed = details.primaryVelocity ?? 0;
            if (speed != 0) _go(speed < 0 ? 1 : -1);
          },
          child: DecoratedBox(
            decoration: coteCardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResultsSlideIn(
                  key: ValueKey(eleve.studentId),
                  fromStart: _backwards,
                  enabled: _moved,
                  child: _student(l10n, eleve, index),
                ),
                const Divider(height: 1, color: AppColors.border),
                _footer(l10n, index),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${data.summary.complete} ',
                style: const TextStyle(
                  color: AppColors.vertSavane,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(text: l10n.coteOneHint(_eleves.length)),
            ],
          ),
          textAlign: TextAlign.center,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _student(AppLocalizations l10n, CoteEleve eleve, int index) {
    final data = widget.data;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        data.locked ? AppSpacing.lg : AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PersonAvatar(
                firstName: eleve.firstName,
                lastName: eleve.lastName,
                personId: eleve.studentId,
                size: AvatarSize.lg,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: CoteStudentName(
                  eleve: eleve,
                  detail: [
                    ?data.reminder(l10n, eleve),
                    l10n.coteOnePosition(index + 1, _eleves.length),
                  ].join(' · '),
                  style: AppTypography.coteBarTitle.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
              if (data.alert(eleve) == null) ...[
                const SizedBox(width: AppSpacing.sm),
                CoteRowState(data: data, eleve: eleve),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final (i, column) in data.inputs.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            CoteLabelledInput(
              data: data,
              column: column,
              child: CoteCourseInput(
                data: data,
                column: column,
                eleve: eleve,
                height: AppDimensions.coteOneCell,
                style: AppTypography.coteOneNote,
              ),
            ),
          ],
          if (!data.locked) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: CoteStatutButtons(data: data, eleve: eleve, long: true),
            ),
          ],
          if (data.alert(eleve) != null) ...[
            const SizedBox(height: AppSpacing.sm),
            CoteRowState(data: data, eleve: eleve),
          ],
        ],
      ),
    );
  }

  Widget _footer(AppLocalizations l10n, int index) {
    final last = index == _eleves.length - 1;
    final next = widget.next;
    final label = !last
        ? l10n.coteOneNext(_eleves[index + 1].lastName)
        : next == null
        ? l10n.coteOneLast
        : l10n.coteCourseCompleteGo(next.branche);
    return Container(
      // En retrait d'un trait : le contour de la carte reste visible.
      margin: const EdgeInsets.fromLTRB(
        AppDimensions.coteRule,
        0,
        AppDimensions.coteRule,
        AppDimensions.coteRule,
      ),
      decoration: const BoxDecoration(
        color: AppColors.coteOneFooter,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(
            AppDimensions.coteCardRadius - AppDimensions.coteRule,
          ),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          IconButton.outlined(
            tooltip: l10n.coteOnePrevious,
            onPressed: index == 0 ? null : () => _go(-1),
            icon: const Icon(Icons.chevron_left_rounded),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
              backgroundColor: AppColors.surfaceRaised,
              foregroundColor: AppColors.bleuProfond,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppDimensions.coteCourseCellRadius,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: FilledButton.icon(
              onPressed: !last
                  ? () => _go(1)
                  : next == null
                  ? null
                  : widget.onGoNext,
              iconAlignment: IconAlignment.end,
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: AppDimensions.detailMiniIconSize,
              ),
              label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.bleuArdoise,
                foregroundColor: AppColors.textOnDark,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.coteCourseCellRadius,
                  ),
                ),
                textStyle: AppTypography.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Un trait par élève : vert une fois renseigné, ocre à vérifier, rouge à
/// corriger, bleu pour celui qu'on saisit.
class _Progress extends StatelessWidget {
  final CoteCourseSheetData data;
  final int index;

  const _Progress({required this.data, required this.index});

  Color _ink(CoteEleve eleve) => switch (data.row(eleve).status) {
    CoteRowStatus.invalid => AppColors.error,
    _ when data.alert(eleve) != null => AppColors.warning,
    CoteRowStatus.complete => AppColors.vertSavane,
    _ => AppColors.rtbTrack,
  };

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        for (final (i, eleve) in data.eleves.indexed) ...[
          if (i > 0) const SizedBox(width: AppDimensions.coteOneDashGap),
          Expanded(
            child: Container(
              height: i == index
                  ? AppDimensions.coteOneDashCurrent
                  : AppDimensions.coteOneDash,
              decoration: BoxDecoration(
                color: i == index ? AppColors.bleuArdoise : _ink(eleve),
                borderRadius: BorderRadius.circular(
                  AppDimensions.coteOneDashCurrent,
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
