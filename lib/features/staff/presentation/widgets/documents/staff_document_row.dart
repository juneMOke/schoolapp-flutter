import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_type.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_document_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une pièce du dossier : versée, elle se voit, se remplace ; manquante, elle
/// se numérise ou s'importe.
class StaffDocumentRow extends StatelessWidget {
  final StaffDocumentType type;

  /// La pièce versée, ou `null`.
  final StaffDocument? document;

  /// Prise pendant une création : elle attend la fiche en mémoire.
  final bool held;

  /// Gardée ([held]), mais la fiche écrite n'a pas pu la recevoir.
  final bool unfiled;
  final bool memberPending;

  /// `null` : le compte n'y a pas droit, ou un geste est en cours.
  final VoidCallback? onView;
  final VoidCallback? onImport;
  final VoidCallback? onScan;
  final VoidCallback? onRetry;

  const StaffDocumentRow({
    super.key,
    required this.type,
    required this.document,
    required this.memberPending,
    this.held = false,
    this.unfiled = false,
    this.onView,
    this.onImport,
    this.onScan,
    this.onRetry,
  });

  bool get _missing => document == null && !held;

  /// Refusée par le serveur, ou pas même enregistrée : la ligne est rouge.
  bool get _failed =>
      unfiled || (!held && document?.syncState == RecordSyncState.failed);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.gridGap),
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.gridGap),
      decoration: BoxDecoration(
        color: _failed
            ? AppColors.feeStatusDueSoft
            : _missing
            ? AppColors.staffMissingRow
            : AppColors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: _failed
              ? AppColors.error
              : _missing
              ? AppColors.staffMissingBorder
              : AppColors.border,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final actions = _actions(AppLocalizations.of(context)!);
          final what = Row(
            children: [
              _tile(),
              const SizedBox(width: AppSpacing.gridGap),
              Expanded(child: _text(AppLocalizations.of(context)!)),
            ],
          );
          final narrow =
              constraints.maxWidth <
              MediaQuery.textScalerOf(
                context,
              ).scale(AppBreakpoints.formGridTwoColMin);
          if (actions.isEmpty) return what;
          final buttons = Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.end,
            children: actions,
          );
          return narrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    what,
                    const SizedBox(height: AppSpacing.md),
                    buttons,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: what),
                    const SizedBox(width: AppSpacing.md),
                    buttons,
                  ],
                );
        },
      ),
    ),
  );

  Widget _tile() {
    final icon = Icon(
      StaffDocumentTexts.icon(type.code),
      size: 22,
      color: _failed
          ? AppColors.error
          : _missing
          ? AppColors.staffPartialInk
          : AppColors.bleuArdoise,
    );
    const size = AppDimensions.staffRowIcon;
    return _missing
        ? CustomPaint(
            painter: const DashedRRectPainter(
              color: AppColors.staffMissingBorder,
              borderRadius: AppRadius.brMd,
              dash: 4,
            ),
            child: SizedBox.square(dimension: size, child: icon),
          )
        : Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: AppColors.border),
            ),
            child: icon,
          );
  }

  Widget _text(AppLocalizations l10n) {
    final document = this.document;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(type.label, style: AppTypography.titleSmall),
            if (held)
              StaffPill(
                child: RecordSyncPill(
                  state: unfiled
                      ? RecordSyncState.failed
                      : RecordSyncState.pending,
                ),
              )
            else if (document != null)
              StaffPill(child: RecordSyncPill(state: document.syncState))
            else
              StaffPill(
                color: AppColors.staffMissingSoft,
                border: AppColors.staffMissingBorder,
                child: Text(
                  l10n.hrAgentDocumentMissing,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.staffPartialInk,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          unfiled
              ? l10n.hrAgentDocumentUnfiled
              : held
              ? l10n.hrAgentDocumentHeld
              : document == null
              ? StaffDocumentTexts.help(l10n, type.code)
              : StaffDocumentTexts.details(
                  l10n,
                  document,
                  memberPending: memberPending,
                ),
          style: AppTypography.bodySmall.copyWith(
            color: _failed ? AppColors.error : AppColors.textMutedAa,
          ),
        ),
      ],
    );
  }

  List<Widget> _actions(AppLocalizations l10n) => [
    if (onRetry != null)
      EteeloButton.secondary(
        label: l10n.hrAgentRetry,
        icon: Icons.refresh,
        fullWidth: false,
        onPressed: onRetry,
      ),
    if (onView != null)
      EteeloButton.outline(
        label: l10n.staffDocumentView,
        icon: Icons.visibility_outlined,
        fullWidth: false,
        tooltip: '${l10n.staffDocumentView} · ${type.label}',
        onPressed: onView,
      ),
    if (onImport != null)
      IconButton.outlined(
        constraints: const BoxConstraints.tightFor(
          width: AppDimensions.minTouchTarget,
          height: AppDimensions.minTouchTarget,
        ),
        style: IconButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.outlineQuiet),
        ),
        tooltip: '${l10n.hrAgentDocumentImport} · ${type.label}',
        onPressed: onImport,
        icon: const Icon(Icons.upload_rounded, size: 18),
      ),
    if (onScan != null)
      _missing
          ? EteeloButton.primary(
              label: l10n.hrAgentDocumentScan,
              icon: Icons.document_scanner_outlined,
              fullWidth: false,
              tooltip: '${l10n.hrAgentDocumentScan} · ${type.label}',
              onPressed: onScan,
            )
          : TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceAlt,
                foregroundColor: AppColors.textSecondary,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                shape: const StadiumBorder(),
                textStyle: AppTypography.labelMedium,
              ),
              onPressed: onScan,
              icon: const Icon(Icons.document_scanner_outlined, size: 18),
              label: Text(l10n.staffDocumentReplace),
            ),
  ];
}

/// Une petite pastille blanche ou teintée : l'état d'une pièce, d'une fiche.
class StaffPill extends StatelessWidget {
  final Widget child;
  final Color color;
  final Color border;

  const StaffPill({
    super.key,
    required this.child,
    this.color = AppColors.surfaceRaised,
    this.border = AppColors.border,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: border),
    ),
    child: child,
  );
}
