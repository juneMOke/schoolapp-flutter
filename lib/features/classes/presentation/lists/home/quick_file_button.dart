import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « PDF » ou « Excel » d'une carte : la liste simple, tout de suite. Un
/// second appui pendant la préparation ne redemande rien.
class QuickFileButton extends StatefulWidget {
  final String name;
  final ClassListFormat format;

  /// Faux : la classe n'a pas d'élève.
  final bool enabled;

  /// Reçoit de quoi relancer d'un geste, sous la même garde.
  final Future<void> Function(VoidCallback retry) onDownload;

  const QuickFileButton({
    super.key,
    required this.name,
    required this.format,
    required this.enabled,
    required this.onDownload,
  });

  @override
  State<QuickFileButton> createState() => _QuickFileButtonState();
}

class _QuickFileButtonState extends State<QuickFileButton> {
  bool _busy = false;

  Future<void> _run() async {
    if (_busy || !mounted) return;
    if (!widget.enabled) {
      AppSnackBar.showInfo(
        context,
        AppLocalizations.of(context)!.clsListEmptyClassFile,
      );
      return;
    }
    setState(() => _busy = true);
    await widget.onDownload(_run);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pdf = widget.format == ClassListFormat.pdf;
    final label = pdf ? l10n.clsListPdf : l10n.clsListExcel;
    final ink = !widget.enabled
        ? AppColors.textMuted
        : pdf
        ? AppColors.terreCuiteInk
        : AppColors.clsListXlsxInk;
    final fill = !widget.enabled
        ? AppColors.clsListTrack
        : pdf
        ? AppColors.clsListGirlsSoft
        : AppColors.clsListXlsxSoft;
    final spoken = widget.enabled
        ? l10n.clsListDownloadOne(widget.name, label)
        : l10n.clsListEmptyClassFile;
    return Tooltip(
      message: spoken,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: widget.enabled && !_busy,
        label: spoken,
        onTap: _run,
        excludeSemantics: true,
        child: InkWell(
          onTap: _run,
          borderRadius: AppRadius.brSm,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
              minWidth: AppDimensions.minTouchTarget,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Container(
                margin: const EdgeInsetsDirectional.only(
                  start: AppSpacing.tight,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.tight,
                ),
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: AppRadius.brSm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    if (_busy)
                      SizedBox.square(
                        dimension: AppSpacing.md,
                        child: CircularProgressIndicator(
                          strokeWidth: AppDimensions.finCollectCheckBorder,
                          color: ink,
                        ),
                      )
                    else
                      Icon(
                        Icons.file_download_outlined,
                        size: AppDimensions.detailMiniIconSize,
                        color: ink,
                      ),
                    Text(
                      label,
                      style: AppTypography.labelMedium.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
