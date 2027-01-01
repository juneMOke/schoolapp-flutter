import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Une liste sans en-tête : qui à gauche, ce qui le concerne à droite, l'un
/// sous l'autre faute de place.
class TeacherRows extends StatelessWidget {
  final int count;
  final Widget Function(BuildContext context, int index) lead;
  final Widget Function(BuildContext context, int index) detail;
  final Widget Function(BuildContext context, int index) action;
  final ValueChanged<int> onOpen;

  const TeacherRows({
    super.key,
    required this.count,
    required this.lead,
    required this.detail,
    required this.action,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide =
          box.maxWidth >=
          MediaQuery.textScalerOf(context).scale(AppDimensions.tjnRowMin);
      return Material(
        color: AppColors.surfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brLg,
          side: BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              InkWell(
                onTap: () => onOpen(i),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: wide
                      ? Row(
                          spacing: AppSpacing.lg,
                          children: [
                            Expanded(child: lead(context, i)),
                            Expanded(child: detail(context, i)),
                            // Une largeur à elle : les lignes restent alignées.
                            SizedBox(
                              width: MediaQuery.textScalerOf(
                                context,
                              ).scale(AppDimensions.opgColActions),
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: action(context, i),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.md,
                          children: [
                            lead(context, i),
                            detail(context, i),
                            action(context, i),
                          ],
                        ),
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}
