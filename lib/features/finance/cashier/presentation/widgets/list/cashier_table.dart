import 'dart:math';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/helpers/cashier_cycle_tone.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/helpers/cashier_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_identity.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/list/cashier_money_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste en colonnes (dès 760, R2) : Élève (matricule) · Classe · Déjà
/// payé · Reste à payer · l'œil. Toute la ligne ouvre le compte (I2) ;
/// [flashId] clignote après un encaissement (R10).
class CashierTable extends StatelessWidget {
  final List<CashierStudent> students;
  final String query;
  final ValueChanged<CashierStudent> onOpen;
  final String? flashId;
  final Object? flashTrigger;

  const CashierTable({
    super.key,
    required this.students,
    required this.query,
    required this.onOpen,
    this.flashId,
    this.flashTrigger,
  });

  /// Le nom et la classe se partagent la place que laissent les montants :
  /// sur un grand écran, les colonnes s'écartent en proportion.
  static List<double?> _widthsFor(double width) {
    const fixed =
        AppDimensions.finBillColPaid +
        AppDimensions.finBillColLeft +
        AppDimensions.finBillColEye +
        2 * AppDimensions.finBillRowInset;
    final free = max(width, AppDimensions.finBillTableMinWidth) - fixed;
    return [
      null,
      free * (1 - AppDimensions.finBillNameShare),
      AppDimensions.finBillColPaid,
      AppDimensions.finBillColLeft,
      AppDimensions.finBillColEye,
    ];
  }

  static const _inset = EdgeInsets.symmetric(
    horizontal: AppDimensions.finBillRowInset,
    vertical: AppSpacing.md - AppSpacing.xs / 4,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) => _table(l10n, _widthsFor(box.maxWidth)),
    );
  }

  Widget _table(AppLocalizations l10n, List<double?> widths) =>
      EteeloColumnTable(
        tone: ListingTones.financeTable,
        minWidth: AppDimensions.finBillTableMinWidth,
        headerPadding: _inset,
        flush: true,
        widths: widths,
        headers: [
          l10n.finBillColStudent,
          l10n.finBillColLevel,
          l10n.finBillColPaid,
          l10n.finBillColRemaining,
          '',
        ],
        endAligned: const {2, 3, 4},
        rowCount: students.length,
        row: (context, i) => _row(students[i], widths),
      );

  EteeloColumnTableRow _row(CashierStudent s, List<double?> widths) {
    final name = CashierText.fullName(s);
    return EteeloColumnTableRow(
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      onTap: () => onOpen(s),
      flash: s.studentId == flashId ? AppColors.gestureInfoSoft : null,
      flashTrigger: s.studentId == flashId ? flashTrigger : null,
      widths: widths,
      padding: _inset,
      cells: [
        CashierIdentity(student: s, meta: s.matricule, query: query),
        _LevelCell(student: s),
        CashierPaidCell(student: s),
        CashierRemainingCell(student: s),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: CashierOpenButton(name: name, onOpen: () => onOpen(s)),
        ),
      ],
    );
  }
}

class _LevelCell extends StatelessWidget {
  final CashierStudent student;

  const _LevelCell({required this.student});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.circle,
          size: AppSpacing.sm,
          color: financeCycleTone(
            name: student.cycleName,
            code: student.cycleCode,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            student.levelName ?? '—',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.finance.copyWith(
              color: AppColors.financeBodyInk,
            ),
          ),
        ),
      ],
    );
  }
}
