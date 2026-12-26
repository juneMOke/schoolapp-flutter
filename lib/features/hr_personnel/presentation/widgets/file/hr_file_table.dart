import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_row_scope.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_row_identity.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_sync_pill.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_dossier_meter.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/list/staff_table_sort_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le Fichier en liste : un tableau, ou des lignes empilées — sans en-tête ni
/// fonction — quand ses colonnes ne tiennent plus. Le liseré dit la catégorie.
class HrFileTable extends StatelessWidget {
  final List<StaffFileRow> rows;

  /// Le compte voit-il les pièces ? Sinon, pas de colonne « Dossier ».
  final bool showDossier;
  final bool sending;
  final HrRowFlash? flash;
  final ValueChanged<StaffFileRow> onOpen;
  final ValueChanged<StaffFileRow> onResend;

  /// L'en-tête « Agent » inverse l'ordre alphabétique.
  final VoidCallback onAgentSort;
  final bool agentDescending;
  final Object? replayKey;

  const HrFileTable({
    super.key,
    required this.rows,
    required this.showDossier,
    required this.sending,
    required this.onOpen,
    required this.onResend,
    required this.onAgentSort,
    required this.agentDescending,
    this.flash,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppDimensions.hrFileTableMinWidth
        ? _stacked(context)
        : _table(context),
  );

  EteeloColumnTableRow _row(
    StaffFileRow row,
    List<double?> widths,
    List<Widget> cells,
  ) {
    final lit = flash?.agentId == row.member.id;
    return EteeloColumnTableRow(
      widths: widths,
      onTap: () => onOpen(row),
      padding: _rowPadding,
      accent: HrPersonnelLabels.categoryColor(
        HrCategoryKey.of(row.member.category),
      ),
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      flash: lit ? AppColors.success : null,
      flashTrigger: lit ? flash : null,
      cells: cells,
    );
  }

  static const _rowPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.sm,
  );

  Widget _cascade(int index, StaffFileRow row, Widget child) => ResultsCascade(
    key: ValueKey(row.member.id),
    index: index,
    stagger: AppMotion.rowStagger,
    replayKey: replayKey,
    child: child,
  );

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final widths = <double?>[
      null,
      AppDimensions.hrFileJobWidth,
      AppDimensions.hrFileContractWidth,
      if (showDossier) AppDimensions.hrFileDossierWidth,
      AppDimensions.hrFileSyncWidth,
      AppDimensions.minTouchTarget,
    ];
    return EteeloColumnTable(
      minWidth: AppDimensions.hrFileTableMinWidth,
      widths: widths,
      tone: ListingTones.financeTable,
      raised: true,
      // Le tri de l'en-tête a déjà la hauteur d'une cible.
      headerPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      headerWidgets: {
        0: StaffTableSortHeader(
          label: Text(
            l10n.staffTableAgent.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: ListingTones.financeTable.headerInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          descending: agentDescending,
          onTap: onAgentSort,
        ),
      },
      headers: [
        l10n.staffTableAgent,
        l10n.staffTableJob,
        l10n.staffContractLabel,
        if (showDossier) l10n.staffTableDossier,
        l10n.staffTableSync,
        '',
      ],
      rowCount: rows.length,
      row: (context, i) {
        final row = rows[i];
        return _cascade(
          i,
          row,
          _row(row, widths, [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: HrFileRowIdentity(row: row),
            ),
            HrFileRowJob(row: row),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StaffContractBadge(kind: row.kind),
            ),
            if (showDossier) _dossier(row),
            _sync(row),
            _eye(row, l10n),
          ]),
        );
      },
    );
  }

  Widget _stacked(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = ListingTones.financeTable;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: tone.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed)
            _cascade(
              i,
              row,
              EteeloColumnRowScope(
                zebra: i.isOdd ? tone.zebra : null,
                child: _row(row, const [null], [_lines(row, l10n)]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _lines(StaffFileRow row, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      HrFileRowIdentity(row: row),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StaffContractBadge(kind: row.kind),
                if (row.dossier case final dossier? when dossier.isKnown)
                  StaffDossierMeter(dossier: dossier),
                ..._syncParts(row),
              ],
            ),
          ),
          _eye(row, l10n),
        ],
      ),
    ],
  );

  Widget _dossier(StaffFileRow row) {
    final dossier = row.dossier;
    if (dossier == null || !dossier.isKnown) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: StaffDossierMeter(dossier: dossier),
    );
  }

  List<Widget> _syncParts(StaffFileRow row) => [
    HrFileSyncPill(state: row.sync, sending: sending),
    if (row.sync == RecordSyncState.failed)
      HrFileResendButton(
        name: row.member.fullName,
        onPressed: () => onResend(row),
      ),
  ];

  Widget _sync(StaffFileRow row) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: _syncParts(row),
  );

  Widget _eye(StaffFileRow row, AppLocalizations l10n) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(
      tooltip: l10n.hrJoin(l10n.hrRosterOpen, row.member.fullName),
      onPressed: () => onOpen(row),
      rowIsTarget: true,
    ),
  );
}
