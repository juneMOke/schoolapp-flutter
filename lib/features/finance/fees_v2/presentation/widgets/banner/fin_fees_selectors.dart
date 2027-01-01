import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte blanche du bandeau : Cycle puis Classe (I1). Changer de cycle
/// prend sa première classe.
class FinFeesSelectors extends StatelessWidget {
  final FeeScheduleData data;
  final String? cycleId;
  final String? levelId;
  final ValueChanged<String> onCycle;
  final ValueChanged<String> onLevel;

  const FinFeesSelectors({
    super.key,
    required this.data,
    required this.cycleId,
    required this.levelId,
    required this.onCycle,
    required this.onLevel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cycle = data.cycles.where((c) => c.group.id == cycleId).firstOrNull;
    return Container(
      constraints: const BoxConstraints(
        maxWidth: AppDimensions.finFeesSelectorsMaxWidth,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.finFeesMarkerGap,
        AppSpacing.xs,
        AppDimensions.finFeesMarkerGap,
        AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: EteeloSelectInput<String>(
              label: l10n.finFeesCycle,
              minWidth: 0,
              items: [
                for (final c in data.cycles)
                  EteeloSelectItem(value: c.group.id, label: c.group.name),
              ],
              value: cycle?.group.id,
              onChanged: (v) {
                if (v != null) onCycle(v);
              },
            ),
          ),
          const SizedBox(width: AppDimensions.finFeesMarkerGap),
          Expanded(
            flex: 6,
            child: EteeloSelectInput<String>(
              label: l10n.finFeesClass,
              minWidth: 0,
              items: [
                for (final l in cycle?.levels ?? const [])
                  EteeloSelectItem(value: l.id, label: l.name),
              ],
              value: levelId,
              onChanged: (v) {
                if (v != null) onLevel(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
