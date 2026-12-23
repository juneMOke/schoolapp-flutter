import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Il paie en » : $ · Dollars | FC · Francs (R6). Le curseur glisse sous la
/// devise choisie et prend sa couleur, ardoise ou savane (M9). L'option qui
/// n'est pas la devise du frais porte « converti » ; sans taux du jour, elle
/// reste fermée.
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
    final duration = etDuration(context, AppMotion.confirmFade);
    Widget option(String currency, String label) {
      final converted = currency != feeCurrency;
      return Expanded(
        child: _Option(
          label: label,
          tag: converted ? l10n.finCollectConverted : null,
          selected: value == currency,
          onTap: converted && !canConvert ? null : () => onChanged(currency),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // Le rail et son curseur, qui glisse (M9).
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.finCollectSwitch,
              borderRadius: AppRadius.brMd,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.finCollectControlPad),
              child: AnimatedAlign(
                duration: duration,
                curve: AppMotion.spring,
                alignment: value == CurrencyCode.usd
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 1,
                  child: AnimatedContainer(
                    duration: duration,
                    decoration: BoxDecoration(
                      color: CollectLook.ink(value),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(
                          AppDimensions.finCollectCheckRadius * 1.5,
                        ),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.motionLiftShadow,
                          blurRadius: AppSpacing.sm,
                          offset: Offset(0, AppSpacing.xs / 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                option(CurrencyCode.usd, l10n.finCollectDollars),
                option(CurrencyCode.cdf, l10n.finCollectFrancs),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  final String label;
  final String? tag;
  final bool selected;
  final VoidCallback? onTap;

  const _Option({
    required this.label,
    required this.tag,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected
        ? AppColors.textOnDark
        : onTap == null
        ? AppColors.textMuted
        : AppColors.financeBodyInk;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: InkWell(
        onTap: selected ? null : onTap,
        borderRadius: AppRadius.brMd,
        child: Container(
          constraints: BoxConstraints(
            minHeight: CollectLook.target(
              context,
              AppDimensions.finCollectControl,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          alignment: Alignment.center,
          child: AnimatedDefaultTextStyle(
            duration: etDuration(context, AppMotion.confirmFade),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: CollectLook.text(
              ink,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: label),
                  if (tag case final t?)
                    TextSpan(
                      text: '  $t',
                      style: AppTypography.calendarCount.copyWith(
                        color: selected ? ink : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
