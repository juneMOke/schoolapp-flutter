import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bouton de format d'une ligne de rapport : l'icône dans son carré de 36,
/// et l'étiquette « PDF » ou « XLS » posée sur son coin. 48 au doigt.
class ReportMiniButton extends StatefulWidget {
  final CashReportFormat format;
  final VoidCallback? onPressed;

  const ReportMiniButton({
    super.key,
    required this.format,
    required this.onPressed,
  });

  @override
  State<ReportMiniButton> createState() => _ReportMiniButtonState();
}

class _ReportMiniButtonState extends State<ReportMiniButton> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onPressed = widget.onPressed;
    final up = _hovered && !etReduceMotion(context);
    final pdf = widget.format == CashReportFormat.pdf;
    final ink = onPressed == null
        ? AppColors.textMuted
        : pdf
        ? AppColors.exportPdfInk
        : AppColors.exportExcelInk;
    final fill = onPressed == null
        ? AppColors.surfaceAlt
        : pdf
        ? AppColors.exportPdfSoft
        : AppColors.exportExcelSoft;
    // Au survol, il monte de 2 px (M5) ; la zone de survol, elle, ne bouge pas.
    return AnimatedContainer(
      duration: etDuration(context, AppMotion.medium),
      curve: AppMotion.outCurve,
      transform: Matrix4.translationValues(
        0,
        up ? -AppDimensions.treasuryHoverRise : 0,
        0,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: pdf
                ? l10n.treasuryReportOpenPdf
                : l10n.treasuryReportOpenExcel,
            onPressed: onPressed,
            onHover: (h) => setState(() => _hovered = h),
            icon: Icon(
              pdf ? Icons.description_outlined : Icons.grid_view_outlined,
              size: AppSpacing.lg + 2,
            ),
            style: IconButton.styleFrom(
              foregroundColor: ink,
              disabledForegroundColor: ink,
              backgroundColor: fill,
              disabledBackgroundColor: fill,
              fixedSize: const Size.square(AppDimensions.rowEyeSquare),
              minimumSize: const Size.square(AppDimensions.rowEyeSquare),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.brMd,
                side: BorderSide(color: ink.withValues(alpha: 0.25)),
              ),
            ),
          ),
          PositionedDirectional(
            end: AppSpacing.xs / 2,
            bottom: AppSpacing.xs / 2,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.treasuryFormatBadgeRadius,
                    ),
                  ),
                  child: Text(
                    pdf ? l10n.treasuryReportPdf : l10n.treasuryReportXls,
                    textScaler: TextScaler.noScaling,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.surfaceRaised,
                      fontSize: AppDimensions.treasuryFormatBadgeSize,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
