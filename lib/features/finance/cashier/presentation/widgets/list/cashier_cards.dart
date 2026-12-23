import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/helpers/cashier_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_identity.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/list/cashier_money_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste en cartes sous 760 (img23) : l'élève et sa classe, l'œil, puis
/// « Déjà payé » à gauche et « Reste à payer » à droite.
class CashierCards extends StatelessWidget {
  final List<CashierStudent> students;
  final String query;
  final ValueChanged<CashierStudent> onOpen;
  final String? selectedId;

  /// Change au retour du compte : la carte quittée s'éclaire (M5).
  final Object? flashTrigger;

  const CashierCards({
    super.key,
    required this.students,
    required this.query,
    required this.onOpen,
    this.selectedId,
    this.flashTrigger,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, s) in students.indexed) ...[
        if (i > 0) const Divider(height: 1, color: AppColors.border),
        EteeloRowFlash(
          color: s.studentId == selectedId ? AppColors.gestureInfoSoft : null,
          trigger: flashTrigger,
          child: _Card(
            student: s,
            query: query,
            selected: s.studentId == selectedId,
            onOpen: () => onOpen(s),
          ),
        ),
      ],
    ],
  );
}

class _Card extends StatelessWidget {
  final CashierStudent student;
  final String query;
  final bool selected;
  final VoidCallback onOpen;

  const _Card({
    required this.student,
    required this.query,
    required this.selected,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Material(
      color: selected ? AppColors.rowHoverWarm : AppColors.surfaceRaised,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CashierIdentity(
                      student: student,
                      meta: student.levelName,
                      query: query,
                      monoMeta: false,
                    ),
                  ),
                  CashierOpenButton(
                    name: CashierText.fullName(student),
                    onOpen: onOpen,
                    emphasized: selected,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppDimensions.finBillCardIndent,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.finBillColPaid, style: label),
                          CashierPaidCell(
                            student: student,
                            alignment: CrossAxisAlignment.start,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(l10n.finBillColRemaining, style: label),
                          CashierRemainingCell(student: student),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
