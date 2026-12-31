import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/copie_diffusion.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/copie/copie_state.dart';
import 'package:school_app_flutter/features/academics/presentation/export/sujet_copie_pdf.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/copie_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/copie_options.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/copie/copie_viewer.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/copy_sheet_preview.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une copie imprimée ou partagée : la nature du geste, et si c'était le
/// corrigé.
typedef CopyDiffused = ({CopieKind kind, bool corrige});

/// La copie à imprimer : ce qu'elle montre, son aperçu, ce qui en a été fait.
class CopyPanel extends StatefulWidget {
  final SujetCopieContent content;
  final CopieState state;
  final ValueChanged<CopyDiffused> onDiffused;

  const CopyPanel({
    super.key,
    required this.content,
    required this.state,
    required this.onDiffused,
  });

  @override
  State<CopyPanel> createState() => _CopyPanelState();
}

class _CopyPanelState extends State<CopyPanel> {
  CopieOptions _options = const CopieOptions();

  /// La copie se prépare : un second appui n'en ouvre pas une autre.
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    final options = _options;
    setState(() => _opening = true);
    await openCopieViewer(
      context,
      content: widget.content,
      options: options,
      onDiffused: (kind) =>
          widget.onDiffused((kind: kind, corrige: options.reponses)),
    );
    if (mounted) setState(() => _opening = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = widget.content.sujet.questions.isNotEmpty;
    return ResultsPanel(
      icon: Icons.print_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.crsEdCopyTitle,
      subtitle: ready ? l10n.crsEdCopyHint : l10n.crsEdNeedsQuestion,
      action: KubaButton(
        label: l10n.crsEdOpenCopy,
        icon: Icons.print_outlined,
        tone: KubaButtonTone.secondary,
        squared: true,
        busy: _opening,
        onPressed: ready && !_opening ? _open : null,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final choices = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              _switches(l10n),
              if (_options.reponses)
                EteeloNotice.warning(l10n.crsEdCopyIsAnswers),
              _history(context, l10n),
            ],
          );
          final preview = _preview(l10n, ready);
          return box.maxWidth < AppDimensions.crsCopySideMin
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [choices, preview],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.lg,
                  children: [
                    Expanded(flex: 6, child: choices),
                    Expanded(flex: 7, child: preview),
                  ],
                );
        },
      ),
    );
  }

  Widget _switches(AppLocalizations l10n) {
    final o = _options;
    final rows = [
      (
        Icons.format_list_bulleted_rounded,
        l10n.copieOptionProgramme,
        o.programme,
        (bool v) => o.copyWith(programme: v),
      ),
      (
        Icons.percent_rounded,
        l10n.copieOptionPoints,
        o.points,
        (bool v) => o.copyWith(points: v),
      ),
      (
        Icons.info_outline_rounded,
        l10n.copieOptionConsignes,
        o.consignes,
        (bool v) => o.copyWith(consignes: v),
      ),
      (
        Icons.schedule_rounded,
        l10n.copieOptionDuree,
        o.duree,
        (bool v) => o.copyWith(duree: v),
      ),
      (
        Icons.check_circle_outline_rounded,
        l10n.copieOptionReponses,
        o.reponses,
        (bool v) => o.copyWith(reponses: v),
      ),
    ];
    return Material(
      color: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, (icon, label, value, change)) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            SwitchListTile(
              dense: true,
              secondary: Icon(
                icon,
                size: AppDimensions.agendaActionIcon,
                color: AppColors.textSecondary,
              ),
              title: Text(label, style: AppTypography.bodyLarge),
              value: value,
              activeTrackColor: AppColors.vertSavane,
              onChanged: (v) => setState(() => _options = change(v)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _preview(AppLocalizations l10n, bool ready) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: const BoxDecoration(
      color: AppColors.crsDesk,
      borderRadius: AppRadius.brLg,
    ),
    child: Column(
      spacing: AppSpacing.md,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.crsCopySheetShown,
          ),
          child: CopySheetPreview(content: widget.content, options: _options),
        ),
        if (ready)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: KubaButton(
              label: l10n.crsEdEnlarge,
              icon: Icons.zoom_in_rounded,
              tone: KubaButtonTone.secondary,
              squared: true,
              dense: true,
              onPressed: _opening ? null : _open,
            ),
          ),
      ],
    ),
  );

  Widget _history(BuildContext context, AppLocalizations l10n) {
    final log = widget.state.log;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(l10n.crsEdHistory, style: AppTypography.titleSmall),
        if (log.isEmpty)
          Text(
            l10n.crsEdHistoryNone,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        for (final d in log)
          Row(
            spacing: AppSpacing.md,
            children: [
              Container(
                width: AppDimensions.crsStepDot,
                height: AppDimensions.crsStepDot,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.bleuArdoiseSoft,
                  borderRadius: AppRadius.brMd,
                ),
                child: Icon(
                  d.kind == CopieKind.print
                      ? Icons.print_outlined
                      : Icons.share_outlined,
                  size: AppDimensions.agendaActionIcon,
                  color: AppColors.bleuArdoise,
                ),
              ),
              Expanded(
                child: Text(_event(l10n, d), style: AppTypography.bodyMedium),
              ),
              Text(
                MaterialLocalizations.of(
                  context,
                ).formatCompactDate(d.occurredAt.toLocal()),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }

  static String _event(AppLocalizations l10n, CopieDiffusion d) =>
      switch ((d.kind, d.corrige)) {
        (CopieKind.print, false) => l10n.crsEdLogPrinted,
        (CopieKind.print, true) => l10n.crsEdLogPrintedAnswers,
        (CopieKind.share, false) => l10n.crsEdLogShared(
          copieCanalLabel(l10n, d.canal),
        ),
        (CopieKind.share, true) => l10n.crsEdLogSharedAnswers(
          copieCanalLabel(l10n, d.canal),
        ),
      };
}
