import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Frais · {classe} » : une carte par frais, puis le total de l'année par
/// devise (jamais additionné). Sans frais : l'état vide partagé.
class FeesPanel extends StatelessWidget {
  final FeeScheduleData data;
  final String levelName;
  final List<ClassFee> fees;
  final FinFeesState state;
  final DateTime today;
  final bool online;
  final VoidCallback? onCreate;
  final void Function(String feeItemId)? onEdit;
  final ValueChanged<String> onToggle;
  final ValueChanged<String?> onHover;

  const FeesPanel({
    super.key,
    required this.data,
    required this.levelName,
    required this.fees,
    required this.state,
    required this.today,
    required this.online,
    required this.onCreate,
    required this.onEdit,
    required this.onToggle,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onCreate = this.onCreate;
    final onEdit = this.onEdit;
    return ResultsPanel(
      icon: Icons.layers_outlined,
      tone: AppColors.insOcre,
      toneSoft: AppColors.finFeesTotalBand,
      title: l10n.finFeesPanelTitle(levelName),
      subtitle: l10n.finFeesPanelSubtitle,
      action: onCreate == null
          ? null
          : EteeloButton.secondary(
              label: l10n.finFeesNewFee,
              icon: Icons.add_rounded,
              fullWidth: false,
              tooltip: online ? null : l10n.finFeesNeedsNetwork,
              onPressed: online ? onCreate : null,
            ),
      child: fees.isEmpty
          ? EteeloEmptyResult(
              label: l10n.finFeesEmptyTitle,
              description: l10n.finFeesEmptyMessage,
              medallionIcon: Icons.layers_outlined,
              fullWidthCard: true,
              minHeight: AppDimensions.finFeesEmptyMinHeight,
              primaryAction: onCreate == null || !online
                  ? null
                  : EteeloButton.primary(
                      label: l10n.finFeesNewFee,
                      icon: Icons.add_rounded,
                      fullWidth: false,
                      onPressed: onCreate,
                    ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final f in fees) ...[
                  FeeCard(
                    key: ValueKey(f.item.id),
                    fee: f,
                    tone: FinFeesTone.ofFee(data, f.item.id),
                    collapsed: state.collapsed.contains(f.item.id),
                    today: today,
                    highlight: state.highlight,
                    onToggle: () => onToggle(f.item.id),
                    onEdit: onEdit == null || !online
                        ? null
                        : () => onEdit(f.item.id),
                    onHover: (v) => onHover(v ? f.item.id : null),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                _TotalBand(
                  label: l10n.finFeesYearTotal,
                  value: FinFeesText.bag(FeeScheduleRules.total(fees)),
                ),
              ],
            ),
    );
  }
}

class _TotalBand extends StatelessWidget {
  final String label;
  final String value;

  const _TotalBand({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.titleSmall.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.finFeesTotalBand,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.finFeesTotalBorder),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.md,
        children: [
          Text(label, style: style),
          Text(
            value,
            style: style.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
