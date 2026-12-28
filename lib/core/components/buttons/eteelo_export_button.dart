import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum _ExportFormat { pdf, excel }

/// Le bouton d'export de toute l'app : **PDF** (rouge) ou **Excel** (vert),
/// fond teinté, bordure à 25 %, 36 dp à l'œil et 48 au doigt — le bouton des
/// rapports de la Trésorerie, devenu commun pour que chaque écran exporte de
/// la même façon.
///
/// Il se pose dans le coin droit de l'en-tête d'une carte
/// (`EteeloStatsCard(actionsBeside: true, actions: [...])`).
///
/// - [onPressed] nul : désarmé (rien à exporter, attente imposée par le
///   serveur…).
/// - [busy] : un rendu est en cours — un indicateur remplace l'icône, à la
///   même place, et le bouton est désarmé.
/// - [label] / [icon] remplacent le libellé (« Préparation… ») ou l'icône
///   (sablier d'une attente) sans changer de bouton.
class EteeloExportButton extends StatelessWidget {
  final _ExportFormat _format;
  final VoidCallback? onPressed;
  final bool busy;
  final String? label;
  final String? tooltip;
  final IconData? icon;

  /// Pastille neutre (gris clair, encre foncée, Excel au glyphe de
  /// téléchargement), comme la maquette de Première inscription v2. `false`
  /// — le défaut — : le vert et le rouge communs.
  final bool plain;

  /// Pastille blanche cernée, à l'encre de son format (maquettes Finances v2).
  /// `false` — le défaut — : l'allure habituelle.
  final bool outlined;

  /// Le rendu vient d'aboutir (« PDF prêt ») : fond vert, coche, bouton au
  /// repos le temps de le lire ([EteeloExportStatusButton]). `false` — le
  /// défaut — : l'allure habituelle.
  final bool done;

  const EteeloExportButton.pdf({
    super.key,
    required this.onPressed,
    this.busy = false,
    this.label,
    this.tooltip,
    this.icon,
    this.plain = false,
    this.outlined = false,
    this.done = false,
  }) : _format = _ExportFormat.pdf;

  const EteeloExportButton.excel({
    super.key,
    required this.onPressed,
    this.busy = false,
    this.label,
    this.tooltip,
    this.icon,
    this.plain = false,
    this.outlined = false,
    this.done = false,
  }) : _format = _ExportFormat.excel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pdf = _format == _ExportFormat.pdf;
    final ink = done
        ? AppColors.exportExcelInk
        : plain && !outlined
        ? AppColors.textPrimary
        : pdf
        ? AppColors.exportPdfInk
        : AppColors.exportExcelInk;
    final fill = done
        ? AppColors.exportExcelSoft
        : outlined
        ? AppColors.surfaceRaised
        : plain
        ? AppColors.surfaceAlt
        : pdf
        ? AppColors.exportPdfSoft
        : AppColors.exportExcelSoft;
    final text = label ?? (pdf ? l10n.exportPdf : l10n.exportExcel);
    final glyph = done
        ? Icons.check_rounded
        : icon ??
              (pdf
                  ? Icons.description_outlined
                  : plain
                  ? Icons.download_rounded
                  : Icons.grid_on_rounded);
    return Tooltip(
      message: tooltip ?? (pdf ? l10n.exportOpenPdf : l10n.exportOpenExcel),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: fill,
          disabledForegroundColor: busy || done ? ink : AppColors.textMuted,
          disabledBackgroundColor: busy || done ? fill : AppColors.surfaceAlt,
          side: outlined && !done
              ? const BorderSide(color: AppColors.border)
              : plain && !done
              ? BorderSide.none
              : BorderSide(color: ink.withValues(alpha: 0.25)),
          minimumSize: const Size(0, AppDimensions.exportButtonHeight),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: plain || outlined
              ? const StadiumBorder()
              : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.exportButtonRadius,
                  ),
                ),
          textStyle: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: busy || done ? null : onPressed,
        icon: busy
            ? SizedBox.square(
                dimension: AppSpacing.md,
                child: CircularProgressIndicator(
                  strokeWidth: AppDimensions.exportButtonSpinnerStroke,
                  color: ink,
                ),
              )
            : Icon(glyph, size: AppSpacing.lg),
        label: Text(text),
      ),
    );
  }
}
