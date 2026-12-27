import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_progress_ring.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// « 29 % · 4 / 14 · 10 à pointer · 2 sur la tablette ».
class RegisterProgress extends StatelessWidget {
  final StaffDayRegister register;

  /// Le détail sur deux lignes, à côté de l'anneau : le bandeau tient alors
  /// sur une seule rangée.
  final bool tight;

  const RegisterProgress({
    super.key,
    required this.register,
    this.tight = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final toMark = register.unmarked.length;
    final detail = [
      if (toMark == 0)
        l10n.hrPresRegEveryoneMarked
      else
        l10n.presenceMarkBadgeToMark(toMark),
      if (register.pending > 0) l10n.presenceMarkOnTablet(register.pending),
    ].join(tight ? '\n' : ' · ');
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RegisterProgressRing(
            marked: register.marked,
            total: register.expected.length,
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: '${register.marked}',
                    children: [
                      TextSpan(
                        text: ' / ${register.expected.length}',
                        style: const TextStyle(
                          color: AppColors.kubaBannerOnMuted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// L'horaire et l'avancement pendant la première lecture : rien n'est connu,
/// leur place se garde.
class RegisterProgressGhost extends StatelessWidget {
  const RegisterProgressGhost({super.key});

  static Widget _box(double width, double height, [double? radius]) =>
      EteeloSkeletonBox(
        width: width,
        height: height,
        borderRadius: BorderRadius.circular(radius ?? height),
        baseColor: AppColors.kubaBannerTile,
        highlightColor: AppColors.kubaBannerOnFaint,
      );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _box(AppDimensions.hrPresRegRing, AppDimensions.hrPresRegRing),
        const SizedBox(width: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            _box(AppDimensions.hrPresRegRing, AppSpacing.lg),
            _box(AppDimensions.hrPresRegRing * 2, AppSpacing.md),
          ],
        ),
      ],
    ),
  );
}
