import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_cells.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_row_layout.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Au-delà, les cycles arrivent repliés (R6).
const int insTdbFoldAbove = 8;

/// C · Effectif par classe (R6, I4) : Tout déplier / Tout replier, PDF et
/// Excel du tableau entier, puis le tableau. Hors ligne, les exports
/// attendent le réseau (Q3).
class InsTdbClassesPanel extends StatefulWidget {
  final EnrollmentClassesTable table;
  final bool arrears;
  final bool compact;
  final bool offline;
  final ValueChanged<ClassRow> onClass;
  final ValueChanged<CashReportFormat> onExport;

  const InsTdbClassesPanel({
    super.key,
    required this.table,
    required this.arrears,
    required this.compact,
    required this.offline,
    required this.onClass,
    required this.onExport,
  });

  @override
  State<InsTdbClassesPanel> createState() => _InsTdbClassesPanelState();
}

class _InsTdbClassesPanelState extends State<InsTdbClassesPanel> {
  late Set<String> _open = _initial();

  Set<String> _initial() => widget.table.classCount > insTdbFoldAbove
      ? <String>{}
      : {for (final c in widget.table.cycles) c.cycleId};

  bool get _allOpen =>
      widget.table.cycles.every((c) => _open.contains(c.cycleId));

  void _toggle(String id) => setState(() => _open = {..._open}..toggle(id));

  void _toggleAll() => setState(
    () => _open = _allOpen
        ? <String>{}
        : {for (final c in widget.table.cycles) c.cycleId},
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const tone = DashboardSense.encaisse;
    final reason = widget.offline ? l10n.insTdbExportsOffline : null;
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _FoldAllButton(open: _allOpen, onPressed: _toggleAll),
        EteeloExportButton.pdf(
          tooltip: reason,
          onPressed: widget.offline
              ? null
              : () => widget.onExport(CashReportFormat.pdf),
        ),
        EteeloExportButton.excel(
          tooltip: reason,
          onPressed: widget.offline
              ? null
              : () => widget.onExport(CashReportFormat.xlsx),
        ),
      ],
    );
    final layout = InsTdbRowLayout(
      compact: widget.compact,
      columns: InsTdbCountColumn.of(arrears: widget.arrears),
    );
    return ResultsPanel(
      icon: Icons.school_outlined,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, _toneSoftPercent),
      title: l10n.insTdbClassesTitle,
      subtitle: l10n.insTdbClassesSubtitle(
        formatCount(widget.table.school.total),
      ),
      // Sous 760, les actions passent sous l'en-tête (capture à 360) : à
      // côté, elles écraseraient le titre.
      action: widget.compact ? null : actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.compact) ...[
            actions,
            const SizedBox(height: AppSpacing.md),
          ],
          InsTdbClassesTable(
            table: widget.table,
            layout: layout,
            openCycles: _open,
            onToggle: _toggle,
            onClass: widget.onClass,
          ),
          if (widget.compact) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.insTdbClassesNarrowNote,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

const int _toneSoftPercent = 12;

extension on Set<String> {
  void toggle(String id) => contains(id) ? remove(id) : add(id);
}

/// « Tout déplier » / « Tout replier » : un bouton gris arrondi (§4.5 C).
class _FoldAllButton extends StatelessWidget {
  final bool open;
  final VoidCallback onPressed;

  const _FoldAllButton({required this.open, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        backgroundColor: AppColors.surfaceAlt,
        side: const BorderSide(color: AppColors.border),
        // La taille des boutons d'export voisins : 36 à l'œil, 48 au doigt.
        minimumSize: const Size(0, AppDimensions.exportButtonHeight),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.exportButtonRadius),
        ),
        textStyle: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      icon: Icon(
        open ? Icons.expand_less : Icons.expand_more,
        size: AppSpacing.lg,
      ),
      label: Text(open ? l10n.insTdbCollapseAll : l10n.insTdbExpandAll),
    );
  }
}
