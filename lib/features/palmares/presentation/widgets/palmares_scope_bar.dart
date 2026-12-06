import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La portée du palmarès : l'année, une période, ou une de ses étapes. Les
/// étapes ne viennent que d'un serveur qui les donne.
class PalmaresScopeBar extends StatelessWidget {
  final List<PeriodeScolaire> periodes;
  final PalmaresPortee portee;
  final String? cibleId;
  final void Function(PalmaresPortee portee, String? id) onChanged;

  const PalmaresScopeBar({
    super.key,
    required this.periodes,
    required this.portee,
    required this.cibleId,
    required this.onChanged,
  });

  /// Le nom d'une portée, pour le résumé de la carte ; `null` si la cible
  /// n'est pas (encore) parmi les périodes connues.
  static String? label(
    AppLocalizations l10n,
    List<PeriodeScolaire> periodes,
    PalmaresPortee portee,
    String? id,
  ) {
    if (portee == PalmaresPortee.annee) return l10n.palmaresScopeYear;
    var numero = 0;
    for (final periode in periodes) {
      if (portee == PalmaresPortee.periode && periode.id == id) {
        return _periodeName(l10n, periode);
      }
      for (final etape in periode.sousPeriodes) {
        numero++;
        if (portee == PalmaresPortee.sousPeriode && etape.id == id) {
          return etape.intitule?.libelle ??
              (periode.unite.parEtape
                  ? l10n.coteEtapeLong(numero)
                  : l10n.coteColumnPeriodLong(numero));
        }
      }
    }
    return null;
  }

  static String _periodeName(AppLocalizations l10n, PeriodeScolaire periode) =>
      periode.libelle ??
      (periode.decoupage == Decoupage.trimestre
          ? l10n.coteGroupShortTrimester(periode.ordre)
          : l10n.coteGroupShortSemester(periode.ordre));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var numero = 0;
    final chips = <Widget>[
      _chip(
        l10n.palmaresScopeYear,
        portee == PalmaresPortee.annee,
        () => onChanged(PalmaresPortee.annee, null),
      ),
      for (final periode in periodes) ...[
        // Par étape, la période n'est qu'un rangement : pas de palmarès à elle.
        if (!periode.unite.parEtape)
          _chip(
            _periodeName(l10n, periode),
            portee == PalmaresPortee.periode && cibleId == periode.id,
            () => onChanged(PalmaresPortee.periode, periode.id),
          ),
        for (final etape in periode.sousPeriodes)
          _etapeChip(l10n, periode, etape, ++numero),
      ],
    ];
    return Semantics(
      container: true,
      label: l10n.palmaresScopeLabel,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: chips,
      ),
    );
  }

  Widget _etapeChip(
    AppLocalizations l10n,
    PeriodeScolaire periode,
    SousPeriodeResume etape,
    int n,
  ) => _chip(
    etape.intitule?.libelleCourt ??
        (periode.unite.parEtape
            ? l10n.coteEtapeLong(n)
            : l10n.coteColumnPeriod(n)),
    portee == PalmaresPortee.sousPeriode && cibleId == etape.id,
    () => onChanged(PalmaresPortee.sousPeriode, etape.id),
  );

  Widget _chip(String label, bool selected, VoidCallback onTap) =>
      EteeloFilterChip(
        label: label,
        selected: selected,
        color: AppColors.bleuArdoise,
        soft: AppColors.bleuArdoiseSoft,
        ink: AppColors.bleuArdoise,
        padTapTarget: true,
        onTap: onTap,
      );
}
