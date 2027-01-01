import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/documents/domain/printing/ticket_copies.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Combien d'exemplaires sortent d'un geste : le compteur, et les tickets
/// qui se posent ou se retirent en face. Réglé sur l'appareil, le réglage de
/// l'école reste à un bouton.
class TicketCopiesPanel extends StatelessWidget {
  final int copies;
  final bool fromDevice;
  final ValueChanged<int> onChanged;
  final VoidCallback onUseSchool;

  const TicketCopiesPanel({
    super.key,
    required this.copies,
    required this.fromDevice,
    required this.onChanged,
    required this.onUseSchool,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FinFeesPanel(
      icon: Icons.content_copy_outlined,
      warm: true,
      title: l10n.ticketCopiesDefaultTitle,
      subtitle: l10n.finPrinterCopiesPanelHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StepButton(
                    icon: Icons.remove_rounded,
                    tooltip: l10n.ticketCopiesDecrease,
                    onPressed: copies > TicketCopies.min
                        ? () => onChanged(copies - 1)
                        : null,
                  ),
                  SizedBox(
                    width: AppDimensions.ticketPrinterCopiesWidth,
                    child: EtBump(
                      trigger: copies,
                      child: Text(
                        '$copies',
                        key: const ValueKey('ticketCopiesValue'),
                        textAlign: TextAlign.center,
                        style: AppTypography.titleLarge.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  _StepButton(
                    icon: Icons.add_rounded,
                    tooltip: l10n.ticketCopiesIncrease,
                    onPressed: copies < TicketCopies.max
                        ? () => onChanged(copies + 1)
                        : null,
                  ),
                ],
              ),
              _Papers(copies: copies),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.ticketCopiesDefaultHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          EteeloDisclosure(
            open: fromDevice,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: ReaderButton(
                label: l10n.ticketCopiesUseSchool,
                icon: Icons.undo_rounded,
                height: AppDimensions.finReceiptSmallButton,
                onPressed: onUseSchool,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      foregroundColor: AppColors.financeInk,
      backgroundColor: AppColors.surfaceRaised,
      fixedSize: const Size.square(AppDimensions.minTouchTarget),
      side: const BorderSide(color: AppColors.finReceiptButtonBorder),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
    ),
  );
}

/// Un petit ticket par exemplaire possible : posé, ou en attente (pâle).
/// Un dessin : le nombre se lit, et se règle, à côté.
class _Papers extends StatelessWidget {
  final int copies;

  const _Papers({required this.copies});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < TicketCopies.max; i++)
          _paper(context, on: i < copies),
      ],
    ),
  );

  Widget _paper(BuildContext context, {required bool on}) {
    final duration = etReduceMotion(context) ? Duration.zero : AppMotion.layout;
    return AnimatedSlide(
      duration: duration,
      curve: AppMotion.spring,
      offset: Offset(0, on ? 0 : AppDimensions.ticketPrinterPaperDrop),
      child: AnimatedOpacity(
        duration: duration,
        opacity: on ? 1 : AppDimensions.ticketPrinterPaperOff,
        child: Container(
          width: AppDimensions.ticketPrinterPaperWidth,
          height: AppDimensions.ticketPrinterPaperHeight,
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brSm,
            border: Border.all(color: AppColors.finReceiptButtonBorder),
            boxShadow: const [
              BoxShadow(
                color: AppColors.finReceiptPaperShadow,
                blurRadius: AppSpacing.xs,
                offset: Offset(0, AppSpacing.xs / 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final part in AppDimensions.ticketPrinterPaperLines)
                FractionallySizedBox(
                  widthFactor: part,
                  child: const SizedBox(
                    height: AppDimensions.ticketPrinterPaperLine,
                    child: ColoredBox(color: AppColors.finReceiptIcon),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
