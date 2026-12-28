import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_legend_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La légende-filtre (spec §4.6 L, maquette `CalDetail`) : une puce à
/// compteur par nature — pleine de sa couleur quand elle est montrée, barrée
/// quand elle est masquée (I8) — et à droite la clé « national / interne ».
/// Les compteurs suivent la source ([elements] est déjà filtré par elle, I9).
///
/// En [compact] (sous 600) : les puces tiennent sur une ligne qui défile de
/// côté, et la clé passe dessous (« plein » / « tirets »). Au-delà, elles
/// passent à la ligne.
class CalendarLegend extends StatelessWidget {
  final List<CalendarElement> elements;
  final Set<CalendarNature> hidden;
  final ValueChanged<CalendarNature> onToggle;
  final bool compact;

  const CalendarLegend({
    super.key,
    required this.elements,
    required this.hidden,
    required this.onToggle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final touch = !expectsPhysicalKeyboard;
    final chips = [
      for (final nature in CalendarNature.values)
        CalendarLegendChip(
          label: CalendarLabels.natureShort(l10n, nature),
          count: elements.where((e) => e.nature == nature).length,
          shown: !hidden.contains(nature),
          nature: nature,
          touch: touch || compact,
          onTap: () => onToggle(nature),
        ),
    ];
    if (!compact) {
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        children: [
          Wrap(spacing: AppSpacing.tight, children: chips),
          const CalendarSourceKey(compact: false),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (i, chip) in chips.indexed) ...[
                if (i > 0)
                  const SizedBox(width: AppSpacing.xs + AppSpacing.xs / 2),
                chip,
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        const CalendarSourceKey(compact: true),
      ],
    );
  }
}
