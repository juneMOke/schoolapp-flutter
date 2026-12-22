import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_schooling_boxes.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/level_proposal.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_cohort_parts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_fields.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_schooling_cards.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 3 en modification : l'an dernier, comme à l'étape de
/// l'assistant (« Déjà chez nous », « Dans une autre école », « Première
/// scolarisation », puis ses champs). La classe demandée reste en lecture : elle se
/// change par « Changer de classe » (Q7), qui recalcule le barème.
class DossierSchoolingForm extends StatefulWidget {
  final DossierFacts facts;

  const DossierSchoolingForm({super.key, required this.facts});

  @override
  State<DossierSchoolingForm> createState() => _DossierSchoolingFormState();
}

class _DossierSchoolingFormState extends State<DossierSchoolingForm> {
  late final DossierEditCubit _cubit = context.read<DossierEditCubit>();
  late final AssistantPreviousYear _initial = _cubit.state.previousYear;
  // Le nom d'une AUTRE école : le nôtre ne passe jamais par ce champ.
  late final _school = TextEditingController(
    text: _initial.schooling == PreviousSchooling.ourSchool
        ? ''
        : _initial.schoolName,
  );
  late final _rate = TextEditingController(text: _fmtRate(_initial.rate));
  late final _rank = TextEditingController(
    text: _initial.rank?.toString() ?? '',
  );

  static String _fmtRate(double? r) => r == null
      ? ''
      : (r == r.roundToDouble() ? r.toInt().toString() : r.toString());

  @override
  void initState() {
    super.initState();
    // Les champs naissent avec la section : la fermer ne relit plus rien.
    for (final c in [_school, _rate, _rank]) {
      c.text;
    }
  }

  @override
  void dispose() {
    for (final c in [_school, _rate, _rank]) {
      c.dispose();
    }
    super.dispose();
  }

  AssistantPreviousYear get _p => _cubit.state.previousYear;

  /// Une réinscription est « déjà chez nous » par nature : le choix ne se
  /// défait pas, seuls les renseignements de l'année se corrigent.
  bool get _locked =>
      _initial.schooling == PreviousSchooling.ourSchool &&
      widget.facts.view.detail.enrollment.enrollmentType ==
          EnrollmentType.reEnrollment;

  /// Un choix emporte son école : la nôtre pour « Déjà chez nous », celle
  /// saisie sinon. Revenir au choix du dossier lui rend son nom rangé.
  void _choose(PreviousSchooling value) => _cubit.updatePreviousYear(
    _p.copyWith(
      schooling: value,
      schoolName: value != PreviousSchooling.ourSchool
          ? _school.text
          : _initial.schooling == value
          ? _initial.schoolName
          : context.read<SchoolIdentityCubit?>()?.state.school?.name ?? '',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final year = context.watch<AcademicYearContextBloc>().state.context;
    return BlocBuilder<DossierEditCubit, DossierEditState>(
      buildWhen: (a, b) =>
          a.previousYear != b.previousYear || a.error != b.error,
      builder: (context, state) {
        final p = state.previousYear;
        final rateError = state.error?.kind == DossierEditErrorKind.rate
            ? l10n.asstErrorRate
            : null;
        AssistantPreviousFields fields({bool ourSchool = false}) =>
            AssistantPreviousFields(
              value: p,
              structure: [
                for (final b in year?.schoolLevelGroups ?? const [])
                  LevelGroupOption(group: b.group, levels: b.levels),
              ],
              yearName: year?.academicYear.name,
              rateError: rateError,
              school: _school,
              rate: _rate,
              rank: _rank,
              ourSchool: ourSchool,
              onChanged: _cubit.updatePreviousYear,
            );
        final previous = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AssistantSchoolingCards(
              value: p.schooling,
              locked: _locked,
              onChoose: _choose,
            ),
            if (_locked)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(l10n.pdSchoolingLocked, style: _note),
              ),
            const SizedBox(height: AppSpacing.md),
            switch (p.schooling) {
              PreviousSchooling.firstSchool => AssistantFirstSchoolNote(
                text: l10n.asstSchoolingFirstDone,
              ),
              PreviousSchooling.elsewhere => fields(),
              PreviousSchooling.ourSchool => fields(ourSchool: true),
              PreviousSchooling.unknown => const SizedBox.shrink(),
            },
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WizardFieldsGridScope(
              threeColumnMin: AppBreakpoints.asstFormGridThreeColMin,
              child: previous,
            ),
            const SizedBox(height: AppSpacing.lg),
            DossierTargetBox(facts: widget.facts),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.pdTargetLocked, style: _note),
          ],
        );
      },
    );
  }

  static final _note = AppTypography.bodySmall.copyWith(
    color: AppColors.textSecondary,
  );
}
