import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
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

  static const _widths = <double?>[
    null,
    AppDimensions.finBillColLevel,
    AppDimensions.finBillColMoney,
    AppDimensions.finBillColMoney,
    AppDimensions.finBillColAction,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloColumnTable(
      tone: ListingTones.financeTable,
      minWidth: AppDimensions.finBillTableMinWidth,
      widths: _widths,
      headers: [
        l10n.finBillColStudent,
        l10n.finBillColLevel,
        l10n.finBillColPaid,
        l10n.finBillColRemaining,
        '',
      ],
      endAligned: const {2, 3, 4},
      rowCount: students.length,
      row: (context, i) => _row(students[i]),
    );
  }

  EteeloColumnTableRow _row(CashierStudent s) {
    final name = CashierText.fullName(s);
    return EteeloColumnTableRow(
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      onTap: () => onOpen(s),
      flash: s.studentId == flashId ? AppColors.rowHoverWarm : null,
      flashTrigger: s.studentId == flashId ? flashTrigger : null,
      widths: _widths,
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
    final code = student.cycleCode ?? student.cycleName ?? '';
    return Row(
      children: [
        Icon(Icons.circle, size: AppSpacing.sm, color: cycleColorForCode(code)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            student.levelName ?? '—',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.financeBodyInk,
            ),
          ),
        ),
      ],
    );
  }
}
