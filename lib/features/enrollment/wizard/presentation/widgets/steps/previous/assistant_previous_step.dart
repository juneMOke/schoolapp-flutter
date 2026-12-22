import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_choice_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_cohort_search.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_cohort_parts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_fields.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Écran 2 · Année précédente (facultative, R8) : « Déjà chez nous » (son
/// dossier de l'an dernier rattaché, ou son année précisée à la main), « Dans une autre école » ou
/// « Première scolarisation ». Le cycle et la classe se choisissent dans la
/// liste de l'école : leur id sert la proposition de classe (R9).
class AssistantPreviousStep extends StatefulWidget {
  const AssistantPreviousStep({super.key});

  /// Les dix années qui précèdent l'année en cours (« 2026-2027 »).
  static List<String> pastYears(String? current) {
    final start = int.tryParse((current ?? '').split('-').first.trim());
    if (start == null) return const [];
    return [for (var k = 1; k <= 10; k++) '${start - k}-${start - k + 1}'];
  }

  @override
  State<AssistantPreviousStep> createState() => _AssistantPreviousStepState();
}

class _AssistantPreviousStepState extends State<AssistantPreviousStep> {
  late final AssistantCubit _cubit;
  late final TextEditingController _school;
  late final TextEditingController _rate;
  late final TextEditingController _rank;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AssistantCubit>();
    final initial = _cubit.state.form.previousYear;
    // Le nom d'une AUTRE école : le nôtre ne passe jamais par ce champ.
    _school = TextEditingController(
      text: initial.schooling == PreviousSchooling.ourSchool
          ? ''
          : initial.schoolName,
    );
    _rate = TextEditingController(text: _fmtRate(initial.rate));
    _rank = TextEditingController(text: initial.rank?.toString() ?? '');
  }

  static String _fmtRate(double? r) => r == null
      ? ''
      : r == r.roundToDouble()
      ? r.toInt().toString()
      : r.toString();

  AssistantPreviousYear get _p => _cubit.state.form.previousYear;

  void _set(AssistantPreviousYear p) => _cubit.updatePreviousYear(p);

  /// Un choix emporte son école : la nôtre pour « Déjà chez nous » (l'année
  /// précédente est alors renseignée sans rien taper), celle saisie sinon.
  void _choose(PreviousSchooling value) => _set(
    _p.copyWith(
      schooling: value,
      schoolName: value == PreviousSchooling.ourSchool
          ? context.read<SchoolIdentityCubit?>()?.state.school?.name ?? ''
          : _school.text,
    ),
  );

  @override
  void dispose() {
    for (final c in [_school, _rate, _rank]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<AssistantCubit, AssistantState>(
      buildWhen: (a, b) =>
          a.form.previousYear != b.form.previousYear ||
          a.issues != b.issues ||
          a.returning.attached != b.returning.attached,
      builder: (context, state) {
        final p = state.form.previousYear;
        // Rattaché depuis la cohorte : le choix ne se défait plus ici.
        final locked =
            p.schooling == PreviousSchooling.ourSchool &&
            state.returning.attached != null;
        AssistantChoiceCard card(
          PreviousSchooling value,
          IconData icon,
          String title,
          String hint,
        ) => AssistantChoiceCard(
          icon: icon,
          title: title,
          hint: hint,
          selected: p.schooling == value,
          // I6 : un second clic sur le choix retenu l'annule.
          onTap: () {
            if (locked) return;
            _choose(p.schooling == value ? PreviousSchooling.unknown : value);
          },
        );
        final cards = [
          card(
            PreviousSchooling.ourSchool,
            Icons.home_outlined,
            l10n.asstSchoolingOurs,
            l10n.asstSchoolingOursHint,
          ),
          card(
            PreviousSchooling.elsewhere,
            Icons.menu_book_outlined,
            l10n.asstSchoolingElsewhere,
            l10n.asstSchoolingElsewhereHint,
          ),
          card(
            PreviousSchooling.firstSchool,
            Icons.auto_awesome_outlined,
            l10n.asstSchoolingFirst,
            l10n.asstSchoolingFirstHint,
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WizardEqualCards(cards: cards),
            if (p.schooling != PreviousSchooling.unknown && !locked)
              AssistantClearChoice(
                onClear: () => _choose(PreviousSchooling.unknown),
              ),
            const SizedBox(height: AppSpacing.md),
            switch (p.schooling) {
              PreviousSchooling.firstSchool => AssistantRise(
                child: AssistantFirstSchoolNote(
                  text: l10n.asstSchoolingFirstDone,
                ),
              ),
              PreviousSchooling.elsewhere => AssistantRise(
                child: AssistantPreviousFields(
                  state: state,
                  school: _school,
                  rate: _rate,
                  rank: _rank,
                ),
              ),
              PreviousSchooling.ourSchool =>
                locked
                    ? AssistantRise(
                        child: AssistantCohortAttached(state: state),
                      )
                    : AssistantRise(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AssistantCohortSearch(),
                            const SizedBox(height: AppSpacing.lg),
                            const AssistantOursManualHeading(),
                            const SizedBox(height: AppSpacing.md),
                            AssistantPreviousFields(
                              state: state,
                              school: _school,
                              rate: _rate,
                              rank: _rank,
                              ourSchool: true,
                            ),
                          ],
                        ),
                      ),
              PreviousSchooling.unknown => const SizedBox.shrink(),
            },
          ],
        );
      },
    );
  }
}
