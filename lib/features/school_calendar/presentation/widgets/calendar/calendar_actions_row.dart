import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_round_icon_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes que la vue d'un calendrier déclenche ; la page les branche sur
/// les sur-couches (O1-O7).
class CalendarActions {
  final ValueChanged<CalendarElement> openElement;
  final ValueChanged<DateTime?> addOn;

  /// Publier : `null` cache le bouton ; [publishEnabled] faux le grise (hors
  /// ligne).
  final VoidCallback? publish;
  final bool publishEnabled;
  final VoidCallback? duplicate;
  final VoidCallback? print;

  /// Le document officiel du ministère, joint au cadre (en ligne).
  final VoidCallback? officialDocument;
  final VoidCallback back;

  const CalendarActions({
    required this.openElement,
    required this.addOn,
    required this.back,
    this.publish,
    this.publishEnabled = true,
    this.duplicate,
    this.print,
    this.officialDocument,
  });
}

/// Les gestes à droite de la barre d'outils : Imprimer, le document du
/// ministère, Dupliquer, Ajouter, Publier. Ajouter est le geste principal,
/// sauf à côté de Publier.
class CalendarActionButtons extends StatelessWidget {
  final CalendarActions actions;
  final bool canWrite;

  const CalendarActionButtons({
    super.key,
    required this.actions,
    required this.canWrite,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = _size;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (actions.print case final print?)
          EteeloButton.ghost(
            label: l10n.schoolCalendarPrint,
            icon: Icons.print_outlined,
            size: size,
            fullWidth: false,
            onPressed: print,
          ),
        if (actions.officialDocument case final document?)
          CalendarRoundIconButton(
            icon: Icons.description_outlined,
            tooltip: l10n.schoolCalendarOfficialDocument,
            onPressed: document,
          ),
        if (actions.duplicate case final duplicate?)
          EteeloButton.secondary(
            label: l10n.schoolCalendarDuplicate,
            icon: Icons.copy_all_outlined,
            size: size,
            fullWidth: false,
            onPressed: duplicate,
          ),
        if (canWrite) _addButton(l10n, actions, fullWidth: false),
        if (actions.publish case final publish?)
          _publishButton(l10n, actions, publish, fullWidth: false),
      ],
    );
  }
}

/// Les mêmes gestes au téléphone, sous le bandeau : les seconds en icônes de
/// 48 dp, Ajouter et Publier se partagent le reste de la ligne.
class CalendarPhoneActions extends StatelessWidget {
  final CalendarActions actions;
  final bool canWrite;

  const CalendarPhoneActions({
    super.key,
    required this.actions,
    required this.canWrite,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        if (actions.print case final print?)
          CalendarRoundIconButton(
            icon: Icons.print_outlined,
            tooltip: l10n.schoolCalendarPrint,
            onPressed: print,
          ),
        if (actions.officialDocument case final document?)
          CalendarRoundIconButton(
            icon: Icons.description_outlined,
            tooltip: l10n.schoolCalendarOfficialDocument,
            onPressed: document,
          ),
        if (actions.duplicate case final duplicate?)
          CalendarRoundIconButton(
            icon: Icons.copy_all_outlined,
            tooltip: l10n.schoolCalendarDuplicateNextYear,
            onPressed: duplicate,
          ),
        if (canWrite)
          Expanded(child: _addButton(l10n, actions, fullWidth: true)),
        if (actions.publish case final publish?)
          Expanded(
            child: _publishButton(l10n, actions, publish, fullWidth: true),
          ),
      ],
    );
  }
}

EteeloButtonSize get _size => expectsPhysicalKeyboard
    ? EteeloButtonSize.compact
    : EteeloButtonSize.regular;

Widget _addButton(
  AppLocalizations l10n,
  CalendarActions actions, {
  required bool fullWidth,
}) {
  final size = fullWidth ? EteeloButtonSize.regular : _size;
  void add() => actions.addOn(null);
  return actions.publish == null
      ? EteeloButton.primary(
          label: l10n.schoolCalendarAdd,
          icon: Icons.add_rounded,
          size: size,
          fullWidth: fullWidth,
          onPressed: add,
        )
      : EteeloButton.secondary(
          label: l10n.schoolCalendarAdd,
          icon: Icons.add_rounded,
          size: size,
          fullWidth: fullWidth,
          onPressed: add,
        );
}

Widget _publishButton(
  AppLocalizations l10n,
  CalendarActions actions,
  VoidCallback publish, {
  required bool fullWidth,
}) => EteeloButton.primary(
  label: l10n.schoolCalendarPublish,
  icon: Icons.send_outlined,
  size: fullWidth ? EteeloButtonSize.regular : _size,
  fullWidth: fullWidth,
  onPressed: actions.publishEnabled ? publish : null,
);
