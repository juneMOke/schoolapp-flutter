import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/open_school.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_switcher_menu.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'école ouverte, dans la barre du haut, et de quoi en changer (R15). Une
/// seule école : le même bloc, sans flèches et inerte.
class SchoolSwitcherButton extends StatelessWidget {
  const SchoolSwitcherButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Absent hors de l'application complète (écran monté seul).
    final cubit = context.read<MySchoolsCubit?>();
    if (cubit == null) return const SizedBox.shrink();
    final openId = context.select<AuthBloc, String?>(
      (bloc) => bloc.state.user?.schoolId,
    );
    return BlocBuilder<MySchoolsCubit, MySchoolsState>(
      bloc: cubit,
      buildWhen: (a, b) =>
          a.schools != b.schools || a.enteringId != b.enteringId,
      builder: (context, state) {
        final schools = state.schools?.value;
        final look = openId == null || schools == null
            ? null
            : SchoolLook.of(schools.schools)[openId];
        if (schools == null || look == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: _Button(
            look: look,
            canSwitch: schools.needsChoice,
            isBusy: state.enteringId != null,
            onTap: () => _open(context, openId!),
          ),
        );
      },
    );
  }

  Future<void> _open(BuildContext context, String openId) async {
    final choice = await showSchoolSwitcherMenu(context, currentId: openId);
    if (choice == null || !context.mounted) return;
    if (choice.schoolId == openId) return;
    if (!await mayLeaveSchool(context) || !context.mounted) return;
    final schoolId = choice.schoolId;
    if (schoolId == null) {
      context.read<AuthBloc>().add(const AuthSchoolListRequested());
    } else {
      await openSchool(context, schoolId);
    }
  }
}

class _Button extends StatelessWidget {
  final SchoolLook look;
  final bool canSwitch;
  final bool isBusy;
  final VoidCallback onTap;

  const _Button({
    required this.look,
    required this.canSwitch,
    required this.isBusy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isFull =
        MediaQuery.sizeOf(context).width >= MySchoolsDimensions.switcherFullMin;
    final radius = BorderRadius.circular(MySchoolsDimensions.switcherRadius);
    final active = canSwitch && !isBusy;
    return Semantics(
      container: true,
      button: canSwitch,
      enabled: active,
      label: canSwitch
          ? '${look.school.name}, ${l10n.msSwitchSchool}'
          : look.school.name,
      excludeSemantics: true,
      onTap: active ? onTap : null,
      child: Material(
        color: AppColors.textOnDark.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppColors.textOnDark.withValues(alpha: 0.24)),
        ),
        child: InkWell(
          borderRadius: radius,
          focusColor: AppColors.stateFocusOnDark,
          onTap: active ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.minTouchTarget,
              maxWidth: MySchoolsDimensions.switcherWidth,
            ),
            child: SizedBox(
              height: MySchoolsDimensions.switcherHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.tight,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isBusy)
                      const SizedBox.square(
                        dimension: MySchoolsDimensions.switcherBadge,
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.tight),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textOnDark,
                          ),
                        ),
                      )
                    else
                      SchoolBadge(
                        look: look,
                        size: MySchoolsDimensions.switcherBadge,
                      ),
                    if (isFull) ...[
                      const SizedBox(width: AppSpacing.sm + 2),
                      Flexible(child: _names()),
                    ],
                    if (canSwitch) ...[
                      SizedBox(width: isFull ? AppSpacing.sm + 2 : 2),
                      Icon(
                        Icons.unfold_more_rounded,
                        size: 16,
                        color: AppColors.textOnDark.withValues(alpha: 0.8),
                      ),
                    ],
                    if (isFull) const SizedBox(width: AppSpacing.tight),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _names() => MediaQuery.withNoTextScaling(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          look.shortName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.action.copyWith(
            letterSpacing: 0,
            fontSize: 13,
            height: 1.2,
            color: AppColors.textOnDark,
          ),
        ),
        if (look.site.isNotEmpty)
          Text(
            look.site,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              letterSpacing: 0,
              fontSize: 11.5,
              height: 1.2,
              color: AppColors.textOnDark.withValues(alpha: 0.72),
            ),
          ),
      ],
    ),
  );
}
