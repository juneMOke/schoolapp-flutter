import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_local_list_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/class_reenrollment_plan.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration/adjourned_students_dialog.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration/class_reenrollment_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bandeau « Réinscrire la classe » au-dessus des résultats d'une classe de
/// l'année précédente (R23, R24) : « 5ème primaire : 3 admis à réinscrire en
/// 6ème primaire · 1 ajourné exclu · 2 déjà réinscrits », puis le bouton,
/// ou « Classe réinscrite » quand il ne reste personne.
class ClassReenrollmentBanner extends StatefulWidget {
  const ClassReenrollmentBanner({super.key});

  @override
  State<ClassReenrollmentBanner> createState() =>
      _ClassReenrollmentBannerState();
}

class _ClassReenrollmentBannerState extends State<ClassReenrollmentBanner> {
  /// Garde du double appui : un seul lot à la fois depuis ce bandeau.
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final listState = context.watch<EnrollmentLocalListBloc>().state;
    final query = listState.lastSummariesQuery;
    // Seule une recherche PAR CLASSE porte un lot.
    if (query == null ||
        (query.schoolLevelId ?? '').trim().isEmpty ||
        listState.summariesStatus != EnrollmentLoadStatus.success) {
      return const SizedBox.shrink();
    }
    final yearContext = context.select(
      (AcademicYearContextBloc b) => b.state.context,
    );
    if (yearContext == null) return const SizedBox.shrink();
    final today = SchoolTime.today(DateTime.now());
    final plan = ClassReenrollmentPlan.of(
      context.read<EnrollmentLocalListBloc>().allSummaries,
      referential: yearContext.schoolLevelGroups,
      targetAcademicYearId: yearContext.academicYear.id,
      enrollmentDate:
          '${today.year.toString().padLeft(4, '0')}-'
          '${today.month.toString().padLeft(2, '0')}-'
          '${today.day.toString().padLeft(2, '0')}',
    );
    if (plan.isEmpty) return const SizedBox.shrink();

    final parts = <String>[
      if (plan.admitted.isNotEmpty)
        plan.previousLevelName != null && plan.targetLevelName != null
            ? l10n.classReenrollAdmitted(
                plan.previousLevelName!,
                plan.admitted.length,
                plan.targetLevelName!,
              )
            : l10n.classReenrollAdmittedNoLevel(plan.admitted.length),
      if (plan.adjourned.isNotEmpty)
        l10n.classReenrollAdjournedExcluded(plan.adjourned.length),
      if (plan.alreadyReenrolled > 0)
        l10n.classReenrollAlreadyDone(plan.alreadyReenrolled),
    ];

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text(
            parts.join(' · '),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          PermissionGate.access(
            kEnrollmentSubmitAccess,
            child: SessionWriteGate(
              child: EteeloButton.secondary(
                label: l10n.adjournedManageAction,
                icon: Icons.hourglass_top_rounded,
                fullWidth: false,
                onPressed: _submitting ? null : () => _manageAdjourned(context),
              ),
            ),
          ),
          if (plan.admitted.isEmpty)
            EteeloButton.secondary(
              label: l10n.classReenrollDone,
              icon: Icons.check_rounded,
              fullWidth: false,
              onPressed: null,
            )
          else
            PermissionGate.access(
              kEnrollmentSubmitAccess,
              child: SessionWriteGate(
                child: EteeloButton.primary(
                  label: l10n.classReenrollAction(plan.admitted.length),
                  icon: Icons.groups_rounded,
                  fullWidth: false,
                  onPressed: _submitting
                      ? null
                      : () => _confirmAndQueue(context, plan, l10n),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _manageAdjourned(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final rows = context.read<EnrollmentLocalListBloc>().allSummaries;
    final gestures = await showAdjournedStudentsDialog(context, rows);
    if (!mounted || gestures == null || gestures.isEmpty) return;
    final result = await getIt<RecordEnrollmentOutcomesUseCase>()(gestures);
    if (!mounted) return;
    result.fold(
      (_) => AppSnackBar.showError(context, l10n.classReenrollFailed),
      (_) {
        AppSnackBar.showSuccess(context, l10n.adjournedManageSaved);
        context.read<EnrollmentLocalListBloc>().add(
          const LocalListRefreshRequested(),
        );
      },
    );
  }

  Future<void> _confirmAndQueue(
    BuildContext context,
    ClassReenrollmentPlan plan,
    AppLocalizations l10n,
  ) async {
    setState(() => _submitting = true);
    final confirmed = await showClassReenrollmentDialog(context, plan);
    if (!mounted) return;
    if (!confirmed) {
      setState(() => _submitting = false);
      return;
    }
    final yearId = plan.admitted.first.line.academicYearId;
    final result = await getIt<ReenrollClassUseCase>()([
      for (final e in plan.admitted) e.line,
    ], targetAcademicYearId: yearId);
    if (!mounted) return;
    setState(() => _submitting = false);
    result.fold(
      (_) => AppSnackBar.showError(context, l10n.classReenrollFailed),
      (count) {
        AppSnackBar.showSuccess(context, l10n.classReenrollQueued(count));
        context.read<EnrollmentLocalListBloc>().add(
          const LocalListRefreshRequested(),
        );
      },
    );
  }
}
