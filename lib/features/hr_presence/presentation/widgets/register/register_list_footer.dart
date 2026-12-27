import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_page_size_picker.dart';

/// « 1–10 sur 14 agents · Afficher [10] par page », et les pages à droite.
class RegisterListFooter extends StatelessWidget {
  final String range;
  final int size;
  final int page;
  final int pages;
  final ValueChanged<int> onSize;
  final ValueChanged<int> onPage;

  const RegisterListFooter({
    super.key,
    required this.range,
    required this.size,
    required this.page,
    required this.pages,
    required this.onSize,
    required this.onPage,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.lg,
    runSpacing: AppSpacing.sm,
    children: [
      Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            range,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          HrPageSizePicker(value: size, onChanged: onSize),
        ],
      ),
      if (pages > 1)
        EteeloPageNumbers(
          currentPage: page,
          totalPages: pages,
          onPageSelected: onPage,
        ),
    ],
  );
}
