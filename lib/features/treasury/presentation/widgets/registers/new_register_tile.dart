import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';

/// La tuile « + Nouvelle caisse », au bout de la grille. Le promoteur seul la
/// voit, et seulement tant qu'une devise n'a pas sa caisse.
class NewRegisterTile extends StatelessWidget {
  /// `null` hors ligne : la tuile reste, grisée.
  final VoidCallback? onTap;

  /// Les devises encore sans caisse : la tuile dit laquelle manque.
  final List<TreasuryCurrency> missing;

  const NewRegisterTile({
    super.key,
    required this.onTap,
    required this.missing,
  });

  String _hint(AppLocalizations l10n) => switch (missing) {
    [TreasuryCurrency.usd] => l10n.treasuryNewRegisterUsd,
    [TreasuryCurrency.cdf] => l10n.treasuryNewRegisterCdf,
    _ => l10n.treasuryNewRegisterHint,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: '${l10n.treasuryNewRegister}, ${_hint(l10n)}',
        excludeSemantics: true,
        onTap: onTap,
        child: EtHoverLift(
          borderRadius: _radius,
          lift: onTap == null ? 0 : AppDimensions.treasuryHoverRise,
          builder: (context, hovered) => Material(
            color: AppColors.surfaceRaised,
            borderRadius: _radius,
            clipBehavior: Clip.antiAlias,
            child: CustomPaint(
              painter: const _HatchPainter(),
              foregroundPainter: DashedRRectPainter(
                color: hovered && onTap != null
                    ? AppColors.terreCuite
                    : AppColors.treasuryOpeningBorder,
                borderRadius: _radius,
                strokeWidth: 2,
              ),
              child: InkWell(
                onTap: onTap,
                borderRadius: AppRadius.brLg,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.treasuryNewRegisterMinHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          radius: AppDimensions.treasuryNewRegisterDot / 2,
                          backgroundColor: AppColors.terreCuite,
                          child: Icon(Icons.add, color: AppColors.textOnDark),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.treasuryNewRegister,
                          textAlign: TextAlign.center,
                          style: AppTypography.titleSmall.copyWith(
                            color: TreasuryTones.opening.ink,
                          ),
                        ),
                        Text(
                          _hint(l10n),
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(AppDimensions.treasuryPanelRadius),
  );
}

/// Hachures terre cuite à 3,5 % (spec C1).
class _HatchPainter extends CustomPainter {
  const _HatchPainter();

  static const double _gap = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.terreCuite.withValues(alpha: 0.035)
      ..strokeWidth = 4;
    for (var x = -size.height; x < size.width; x += _gap) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HatchPainter old) => false;
}

/// La note « Bon à savoir », sur toute la largeur, sous la grille.
class GoodToKnowNote extends StatelessWidget {
  const GoodToKnowNote({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.treasuryNoteBg,
        borderRadius: BorderRadius.circular(AppDimensions.treasuryPanelRadius),
        border: Border.all(color: AppColors.treasuryNoteBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.terreCuite),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.treasuryGoodToKnowLead} ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: l10n.treasuryGoodToKnow),
                ],
              ),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.treasuryNoteText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
