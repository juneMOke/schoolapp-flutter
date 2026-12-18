import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Il paie en » : $ · Dollars | FC · Francs (R6). L'option qui n'est pas la
/// devise du frais porte « converti » ; choisie, elle passe au vert savane
/// (maquette 17) — sans taux du jour, elle reste fermée.
class CollectCurrencySwitch extends StatelessWidget {
  final String feeCurrency;
  final String value;
  final bool canConvert;
  final ValueChanged<String> onChanged;

  const CollectCurrencySwitch({
    super.key,
    required this.feeCurrency,
    required this.value,
    required this.canConvert,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget option(String currency, String label) {
      final converted = currency != feeCurrency;
      return Expanded(
        child: _Option(
          label: label,
          tag: converted ? l10n.finCollectConverted : null,
          selected: value == currency,
          fill: converted ? AppColors.vertSavane : AppColors.bleuArdoise,
          onTap: converted && !canConvert ? null : () => onChanged(currency),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: const BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: AppRadius.brMd,
      ),
      child: Row(
        children: [
          option(CurrencyCode.usd, l10n.finCollectDollars),
          option(CurrencyCode.cdf, l10n.finCollectFrancs),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final String label;
  final String? tag;
  final bool selected;
  final Color fill;
  final VoidCallback? onTap;

  const _Option({
    required this.label,
    required this.tag,
    required this.selected,
    required this.fill,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected
        ? AppColors.textOnDark
        : onTap == null
        ? AppColors.textMuted
        : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: InkWell(
        onTap: selected ? null : onTap,
        borderRadius: AppRadius.brSm,
        child: AnimatedContainer(
          duration: etDuration(context, AppMotion.fast),
          curve: AppMotion.outCurve,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? fill : Colors.transparent,
            borderRadius: AppRadius.brSm,
          ),
          alignment: Alignment.center,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: label),
                if (tag case final t?)
                  TextSpan(
                    text: ' $t',
                    style: AppTypography.labelSmall.copyWith(color: ink),
                  ),
              ],
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMedium.copyWith(
              color: ink,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
