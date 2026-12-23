import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un repère du bandeau (R7) : liseré gauche coloré, icône et libellé dans
/// sa teinte, la valeur (une ou deux devises, ou un texte), le détail et une
/// flèche. Toucher retrouve le frais lié (M3).
class FinFeesMarkerTile extends StatefulWidget {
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

  /// Deux par ligne au téléphone : valeur plus petite.
  final bool compact;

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
    this.compact = false,
  });

  @override
  State<FinFeesMarkerTile> createState() => _FinFeesMarkerTileState();
}

class _FinFeesMarkerTileState extends State<FinFeesMarkerTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final l10n = AppLocalizations.of(context)!;
    final valueStyle = TextStyle(
      fontFamily: 'Inter',
      fontWeight: FontWeight.w700,
      fontSize: widget.compact
          ? AppDimensions.finFeesMarkerValueCompact
          : AppDimensions.finFeesMarkerValue,
      color: AppColors.kubaBannerOn,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final plain = _plainValue();
    return Semantics(
      label: l10n.finFeesMarkerA11y(widget.label, plain, widget.detail),
      excludeSemantics: true,
      button: onTap != null,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: EtPressable(
          onTap: onTap,
          borderRadius: AppRadius.brMd,
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.medium),
            curve: AppMotion.easeOut,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.finFeesMarkerMinHeight,
            ),
            decoration: BoxDecoration(
              color: _hover && onTap != null
                  ? AppColors.kubaBannerTileHover
                  : AppColors.kubaBannerTile,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: AppColors.kubaBannerTile),
            ),
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  top: AppDimensions.finFeesMarkerFiletInset,
                  bottom: AppDimensions.finFeesMarkerFiletInset,
                  width: AppDimensions.finFeesMarkerFilet,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.tone,
                      borderRadius: AppRadius.brPill,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppDimensions.finFeesMarkerFiletInset,
                    AppSpacing.lg,
                    AppDimensions.finFeesMarkerFiletInset,
                  ),
                  child: _content(valueStyle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(TextStyle valueStyle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            widget.icon,
            size: AppDimensions.finFeesMarkerIcon,
            color: widget.tone,
          ),
          const SizedBox(width: AppSpacing.tight),
          Expanded(
            child: Text(
              widget.label,
              style: AppTypography.labelMedium.copyWith(
                color: widget.tone,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppDimensions.finFeesPillPadV),
      _value(valueStyle),
      const SizedBox(height: AppDimensions.finFeesPillPadV),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              widget.detail,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.kubaBannerOnMuted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          if (widget.onTap != null)
            const Icon(
              Icons.arrow_forward,
              size: AppDimensions.finFeesMarkerArrow,
              color: AppColors.kubaBannerOnMuted,
            ),
        ],
      ),
    ],
  );

  String _plainValue() => widget.amounts.isEmpty
      ? (widget.text ?? '—')
      : widget.amounts.map(MoneyFormat.compact).join(' + ');

  /// Un montant (ou une date) ne se coupe jamais : il rétrécit.
  static Widget _whole(Widget child) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );

  Widget _value(TextStyle style) {
    if (widget.amounts.isEmpty) {
      return _whole(Text(widget.text ?? '—', style: style));
    }
    final parts = [
      for (final (i, m) in widget.amounts.indexed) ...[
        if (i > 0) Text(' + ', style: style),
        EtCountUp(
          key: ValueKey('${m.currency}-${widget.countKey}'),
          value: m.amountInCents,
          format: (v) => MoneyFormat.compact(Money(v.round(), m.currency)),
          style: style,
        ),
      ],
    ];
    // Deux devises : une ligne au poste, l'une sous l'autre au téléphone.
    return widget.compact
        ? Wrap(children: [for (final p in parts) _whole(p)])
        : _whole(Row(children: parts));
  }
}
