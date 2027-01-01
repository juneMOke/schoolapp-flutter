import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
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
        final Widget button;
        final bool canLeave;
        if (openId == null || schools == null) {
          button = const SizedBox.shrink();
          canLeave = false;
        } else {
          // Accès retiré : l'école ouverte n'est plus dans la liste, et le
          // bouton reste la seule sortie vers les autres.
          final look = SchoolLook.of(schools.schools)[openId];
          canLeave =
              schools.needsChoice ||
              (look == null && schools.schools.isNotEmpty);
          button = look == null && !canLeave
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: _Button(
                    look: look,
                    allLabel: _allLabel(context, schools),
                    canSwitch: canLeave,
                    isBusy: state.enteringId != null,
                    onTap: () => _open(context, openId),
                  ),
                );
        }
        final sync = context.read<SyncStatusCubit?>();
        if (sync == null) return button;
        return BlocListener<SyncStatusCubit, SyncStatusState>(
          bloc: sync,
          listenWhen: (a, b) =>
              a.status != b.status && b.status == SyncStatus.accessRevoked,
          listener: (context, _) => _tellRevoked(
            context,
            leaveLabel: canLeave ? _allLabel(context, schools!) : null,
          ),
          child: button,
        );
      },
    );
  }

  static String _allLabel(BuildContext context, MySchools schools) {
    final l10n = AppLocalizations.of(context)!;
    return schools.isPlatform ? l10n.msAllClients : l10n.msAllMine;
  }

  /// L'accès retiré se dit, avec le chemin vers les autres écoles : la pastille
  /// seule n'expliquerait pas pourquoi plus rien ne part.
  void _tellRevoked(BuildContext context, {required String? leaveLabel}) {
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final l10n = AppLocalizations.of(context)!;
    final auth = context.read<AuthBloc>();
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.msOpenRevoked),
          // La pastille, elle, reste : le message ne suit pas dans les autres
          // écoles.
          persist: false,
          duration: const Duration(seconds: 10),
          action: leaveLabel != null
              ? SnackBarAction(
                  label: leaveLabel,
                  onPressed: () => auth.add(const AuthSchoolListRequested()),
                )
              : null,
        ),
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
  /// `null` : l'école ouverte n'est plus dans la liste.
  final SchoolLook? look;
  final String allLabel;
  final bool canSwitch;
  final bool isBusy;
  final VoidCallback onTap;

  const _Button({
    required this.look,
    required this.allLabel,
    required this.canSwitch,
    required this.isBusy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = this.look;
    final name = look?.school.name ?? allLabel;
    final isFull =
        MediaQuery.sizeOf(context).width >= MySchoolsDimensions.switcherFullMin;
    final radius = BorderRadius.circular(MySchoolsDimensions.switcherRadius);
    final active = canSwitch && !isBusy;
    return Semantics(
      container: true,
      button: canSwitch,
      enabled: active,
      label: canSwitch ? '$name, ${l10n.msSwitchSchool}' : name,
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
                    else if (look == null)
                      const Icon(
                        Icons.apps_rounded,
                        size: 20,
                        color: AppColors.textOnDark,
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
          look?.shortName ?? allLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.action.copyWith(
            letterSpacing: 0,
            fontSize: 13,
            height: 1.2,
            color: AppColors.textOnDark,
          ),
        ),
        if (look?.site case final site? when site.isNotEmpty)
          Text(
            site,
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
