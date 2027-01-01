import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de « Mes écoles » : la personne, l'étendue de son accès, ce qui
/// l'attend, et les onglets.
class SchoolsBanner extends StatelessWidget {
  final String firstName;
  final MySchools schools;
  final Map<String, SchoolLook> looks;
  final SchoolsDashboard? dashboard;
  final DateTime now;

  /// `null` : la pastille des points se lit, sans mener nulle part.
  final VoidCallback? onTodo;
  final Widget? tabs;

  /// « Nouvelle école », pour l'équipe ETEELO.
  final Widget? action;

  const SchoolsBanner({
    super.key,
    required this.firstName,
    required this.schools,
    required this.looks,
    required this.dashboard,
    required this.now,
    this.onTodo,
    this.tabs,
    this.action,
  });

  /// À partir de cette heure, « Bonsoir ».
  static const int _eveningFrom = 18;

  static String _capitalized(String text) =>
      text.substring(0, 1).toUpperCase() + text.substring(1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < MySchoolsDimensions.narrowMax;
        final overtitle = schools.isPlatform
            ? l10n.msTeamScope
            : schools.groupName;
        final totals = dashboard?.totals;
        return KubaBanner(
          goldFilet: true,
          stripe: false,
          bottom: tabs == null ? AppSpacing.lg : 0,
          side: narrow ? AppSpacing.lg : AppSpacing.xxl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: narrow ? 0 : AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (overtitle != null) ...[
                          KubaBannerOvertitle(overtitle),
                          const SizedBox(height: AppSpacing.tight),
                        ],
                        Semantics(
                          header: true,
                          child: Text(
                            now.hour >= _eveningFrom
                                ? l10n.msGoodEvening(firstName)
                                : l10n.msHello(firstName),
                            style: AppTypography.serifTitle.copyWith(
                              fontSize: narrow ? 26 : 34,
                              height: 1.25,
                              color: AppColors.textOnDark,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _Scope(schools: schools, dashboard: dashboard),
                      ],
                    ),
                  ),
                  if (!narrow && action != null) action!,
                  if (!narrow && !schools.isPlatform)
                    for (final (index, school)
                        in schools.schools
                            .take(MySchoolsDimensions.bannerBadges)
                            .indexed)
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.tight),
                        child: EteeloEntrance(
                          index: index,
                          child: SchoolBadge(
                            look: looks[school.id]!,
                            size: MySchoolsDimensions.bannerBadge,
                          ),
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  KubaBannerPill(
                    icon: Icons.calendar_today_outlined,
                    text: _capitalized(DashLabels.weekdayLong(now, l10n)),
                  ),
                  if (totals != null && totals.issues > 0)
                    _TodoPill(totals: totals, onTap: onTodo),
                ],
              ),
              if (narrow && action != null) ...[
                const SizedBox(height: AppSpacing.md),
                Align(alignment: Alignment.centerLeft, child: action),
              ],
              if (tabs != null) ...[
                const SizedBox(height: 20),
                Divider(
                  height: 1,
                  color: AppColors.textOnDark.withValues(alpha: 0.12),
                ),
                tabs!,
              ],
            ],
          ),
        );
      },
    );
  }
}

/// « Vous avez accès à **4 écoles** · **2 229 élèves** · année scolaire … ».
class _Scope extends StatelessWidget {
  final MySchools schools;
  final SchoolsDashboard? dashboard;

  const _Scope({required this.schools, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strong = const TextStyle(
      fontWeight: FontWeight.w700,
      color: AppColors.textOnDark,
    );
    final count = schools.schools.length;
    final students = dashboard?.totals.students;
    final year = dashboard?.academicYear;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: schools.isPlatform ? l10n.msFollowLead : l10n.msAccessLead,
          ),
          TextSpan(
            text: schools.isPlatform
                ? l10n.msClientSchoolCount(count)
                : l10n.msSchoolCount(count),
            style: strong,
          ),
          if (students != null) ...[
            const TextSpan(text: ' · '),
            TextSpan(
              text: l10n.msStudentCount(formatCount(students)),
              style: strong,
            ),
          ],
          if (year != null) TextSpan(text: ' · ${l10n.msSchoolYear(year)}'),
        ],
      ),
      style: AppTextStyles.body.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textOnDark.withValues(alpha: 0.82),
      ),
    );
  }
}

class _TodoPill extends StatelessWidget {
  final SchoolsTotals totals;
  final VoidCallback? onTap;

  const _TodoPill({required this.totals, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final urgent = totals.urgentIssues;
    final tone = urgent > 0 ? SchoolTone.alert : SchoolTone.watch;
    return Semantics(
      button: onTap != null,
      child: Material(
        color: tone.soft,
        borderRadius: AppRadius.brPill,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brPill,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 5,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.fill,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 7),
                ),
                const SizedBox(width: AppSpacing.tight),
                Flexible(
                  child: Text(
                    urgent > 0
                        ? l10n.msTodoUrgent(totals.issues, urgent)
                        : l10n.msTodo(totals.issues),
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: tone.ink,
                    ),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: AppSpacing.tight),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: AppDimensions.detailMiniIconSize,
                    color: tone.ink,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
