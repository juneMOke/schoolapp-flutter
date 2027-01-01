import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois champs du bandeau (R1) : « 1 · Cycle », « 2 · Classe » (actif
/// une fois le cycle choisi), « 3 · Élève ». Dès 760 de large, sur une ligne
/// (200 · 220 · reste) ; au-dessous, Cycle et Classe côte à côte, l'élève
/// dessous (§04.1).
class CashierSearchFields extends StatelessWidget {
  final CashierQuery query;
  final List<CashierCycle> cycles;
  final ValueChanged<CashierQuery> onQuery;

  /// Le champ « 3 · Élève » (saisie assistée).
  final Widget student;

  const CashierSearchFields({
    super.key,
    required this.query,
    required this.cycles,
    required this.onQuery,
    required this.student,
  });

  /// « Tous » : le sélecteur prend `null` pour « rien de choisi ».
  static const _all = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cycle = _labelled(
      l10n.finBillCycleLabel,
      null,
      _framed(_cycle(l10n), chosen: query.cycleId != null),
    );
    final level = _labelled(
      l10n.finBillLevelLabel,
      null,
      _framed(
        _level(l10n),
        chosen: query.levelId != null,
        enabled: query.cycleId != null,
      ),
    );
    final scope = query.levelId != null
        ? l10n.finBillAssistedLevel
        : query.cycleId != null
        ? l10n.finBillAssistedCycle
        : l10n.finBillAssistedSchool;
    final name = _labelled(l10n.finBillStudentLabel, scope, student);
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= AppBreakpoints.detailCompactMax) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: AppDimensions.finBillCycleField, child: cycle),
              const SizedBox(width: AppSpacing.md),
              SizedBox(width: AppDimensions.finBillLevelField, child: level),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: name),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cycle),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: level),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            name,
          ],
        );
      },
    );
  }

  Widget _labelled(String label, String? note, Widget field) {
    final strong = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOn,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label, style: strong),
              if (note != null)
                TextSpan(
                  text: ' · $note',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xs),
        field,
      ],
    );
  }

  /// Choisi : bord or ; inactif : il s'efface dans le bandeau (maquette).
  static Widget _framed(
    Widget field, {
    required bool chosen,
    bool enabled = true,
  }) => Opacity(
    opacity: enabled ? 1 : AppDimensions.finBillFieldOff,
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AppRadius.brSm,
        border: Border.all(
          color: chosen ? AppColors.orDoux : Colors.transparent,
        ),
      ),
      child: field,
    ),
  );

  Widget _cycle(AppLocalizations l10n) => EteeloSelectInput<String>(
    label: l10n.finBillCycleLabel,
    hideLabel: true,
    value: query.cycleId ?? _all,
    searchable: false,
    items: [
      EteeloSelectItem(value: _all, label: l10n.finBillAllCycles),
      for (final c in cycles) EteeloSelectItem(value: c.id, label: c.name),
    ],
    onChanged: (id) =>
        onQuery(query.withCycle(id == null || id == _all ? null : id)),
  );

  Widget _level(AppLocalizations l10n) {
    final cycle = cycles.where((c) => c.id == query.cycleId).firstOrNull;
    return EteeloSelectInput<String>(
      label: l10n.finBillLevelLabel,
      hideLabel: true,
      enabled: cycle != null,
      value: query.levelId,
      placeholder: cycle == null
          ? l10n.finBillLevelNeedsCycle
          : l10n.finBillWholeLevel,
      searchable: false,
      items: [
        for (final level in cycle?.levels ?? const <CashierLevel>[])
          EteeloSelectItem(value: level.id, label: level.name),
      ],
      onChanged: (id) => onQuery(query.withLevel(id)),
    );
  }
}
