import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_choice_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_cohort_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où était l'élève l'an dernier (R8) : « Déjà chez nous », « Dans une autre
/// école », « Première scolarisation ». Mêmes cartes à l'inscription et en
/// modification du dossier.
class AssistantSchoolingCards extends StatelessWidget {
  final PreviousSchooling value;

  /// Le choix ne se défait plus ici (dossier de l'an dernier rattaché).
  final bool locked;
  final ValueChanged<PreviousSchooling> onChoose;

  const AssistantSchoolingCards({
    super.key,
    required this.value,
    required this.onChoose,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    AssistantChoiceCard card(
      PreviousSchooling choice,
      IconData icon,
      String title,
      String hint,
    ) => AssistantChoiceCard(
      icon: icon,
      title: title,
      hint: hint,
      selected: value == choice,
      // I6 : un second clic sur le choix retenu l'annule.
      onTap: () {
        if (locked) return;
        onChoose(value == choice ? PreviousSchooling.unknown : choice);
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WizardEqualCards(
          cards: [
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
          ],
        ),
        if (value != PreviousSchooling.unknown && !locked)
          AssistantClearChoice(
            onClear: () => onChoose(PreviousSchooling.unknown),
          ),
      ],
    );
  }
}
