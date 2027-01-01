import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un message de la page Imprimante de tickets : ce qui se passe, ce que ça
/// change, et le geste qui le règle. Il monte en apparaissant et s'annonce
/// aux lecteurs d'écran.
class TicketPrinterNotice extends StatelessWidget {
  final EtTone tone;
  final IconData icon;
  final String text;

  /// Une précision, en petit sous le texte.
  final String? detail;
  final List<Widget> actions;

  const TicketPrinterNotice({
    super.key,
    required this.tone,
    required this.icon,
    required this.text,
    this.detail,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) => EtRiseIn(
    duration: AppMotion.tabContent,
    offset: const Offset(0, AppDimensions.finFeesNoticeRise),
    child: Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: AppRadius.brMd,
          border: Border.all(
            color: tone.strong.withValues(
              alpha: AppDimensions.ticketPrinterNoticeBorder,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: AppDimensions.finFeesPanelGlyph,
              color: tone.strong,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: AppTypography.finance.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.financeInk,
                    ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: actions,
                    ),
                  ],
                  if (detail case final detail?) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      detail,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
