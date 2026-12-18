import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_filet_box.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un repère du bandeau (R7) : liseré gauche coloré, icône et libellé dans
/// sa teinte, la valeur (une ou deux devises, ou un texte), le détail et une
/// flèche. Toucher retrouve le frais lié (M3).
class FinFeesMarkerTile extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final String label;

  /// Les montants, dans l'ordre des devises ; vide : [text].
  final List<Money> amounts;
  final String? text;
  final String detail;
  final VoidCallback? onTap;

  /// Change à chaque écriture : les montants recomptent depuis zéro (M6).
  final int countKey;

  const FinFeesMarkerTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.label,
    this.amounts = const [],
    this.text,
    required this.detail,
    required this.onTap,
    this.countKey = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const valueStyle = TextStyle(
      fontFamily: 'Inter',
      fontWeight: FontWeight.w700,
      fontSize: AppDimensions.finFeesMarkerValue,
      color: AppColors.kubaBannerOn,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    final plain = _plainValue();
    return Semantics(
      label: l10n.finFeesMarkerA11y(label, plain, detail),
      excludeSemantics: true,
      button: onTap != null,
      child: EtPressable(
        onTap: onTap,
        borderRadius: AppRadius.brMd,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.finFeesMarkerMinHeight,
          ),
          child: FinFeesFiletBox(
            color: AppColors.kubaBannerTile,
            border: AppColors.kubaBannerOnFaint,
            filet: tone,
            filetWidth: AppDimensions.finFeesMarkerFilet,
            radius: AppRadius.brMd,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      icon,
                      size: AppDimensions.finFeesMarkerIcon,
                      color: tone,
                    ),
                    const SizedBox(width: AppSpacing.tight),
                    Expanded(
                      child: Text(
                        label,
                        style: AppTypography.labelMedium.copyWith(color: tone),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                _value(valueStyle),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        detail,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.kubaBannerOnMuted,
                        ),
                      ),
                    ),
                    if (onTap != null)
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: AppDimensions.finFeesMarkerArrow,
                        color: AppColors.kubaBannerOnMuted,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _plainValue() => amounts.isEmpty
      ? (text ?? '—')
      : amounts.map(MoneyFormat.compact).join(' + ');

  Widget _value(TextStyle style) {
    if (amounts.isEmpty) return Text(text ?? '—', style: style);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, m) in amounts.indexed) ...[
          if (i > 0) Text(' + ', style: style),
          EtCountUp(
            key: ValueKey('${m.currency}-$countKey'),
            value: m.amountInCents,
            format: (v) => MoneyFormat.compact(Money(v.round(), m.currency)),
            style: style,
          ),
        ],
      ],
    );
  }
}
