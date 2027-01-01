import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_voucher_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La vignette du bon. Une image qui ne se décode pas ne compte pas comme
/// vue : [onBroken] referme « Viser ».
class ExpenseVisaThumb extends StatelessWidget {
  final ExpenseVoucherLoad load;
  final VoidCallback onTap;
  final VoidCallback onBroken;

  const ExpenseVisaThumb({
    super.key,
    required this.load,
    required this.onTap,
    required this.onBroken,
  });

  @override
  Widget build(BuildContext context) => EtPressable(
    onTap: onTap,
    borderRadius: AppRadius.brSm,
    semanticLabel: AppLocalizations.of(context)!.expenseVoucherLabel,
    child: ClipRRect(
      borderRadius: AppRadius.brSm,
      child: Container(
        width: AppDimensions.depSheetThumb,
        height: AppDimensions.depSheetThumb,
        color: AppColors.surfaceAlt,
        alignment: Alignment.center,
        child: switch (load) {
          ExpenseVoucherLoading() => const EteeloSkeletonBox(
            height: AppDimensions.depSheetThumb,
          ),
          ExpenseVoucherLoaded(:final image?) when image.isPdf => const Icon(
            Icons.picture_as_pdf_outlined,
            color: AppColors.terreCuite,
          ),
          ExpenseVoucherLoaded(:final image?) => Image.memory(
            image.bytes,
            width: AppDimensions.depSheetThumb,
            height: AppDimensions.depSheetThumb,
            // La vignette n'a pas besoin des pixels de la photo entière.
            cacheWidth: AppDimensions.depSheetThumb.round() * 3,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) {
              onBroken();
              return const Icon(
                Icons.broken_image_outlined,
                color: AppColors.textMuted,
              );
            },
          ),
          _ => const Icon(
            Icons.no_photography_outlined,
            color: AppColors.textMuted,
          ),
        },
      ),
    ),
  );
}
