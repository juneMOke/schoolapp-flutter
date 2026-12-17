import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les encadrés de la scolarité : l'année précédente, la classe demandée.
class _Box extends StatelessWidget {
  final Color tone;
  final String eyebrow;
  final List<Widget> children;

  const _Box({
    required this.tone,
    required this.eyebrow,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: PdTones.faint(tone),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: PdTones.line(tone)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: AppTypography.eyebrow.copyWith(color: tone),
        ),
        const SizedBox(height: AppSpacing.xs),
        ...children,
      ],
    ),
  );
}

class DossierPreviousBox extends StatelessWidget {
  final LocalEnrollment enrollment;
  final Color tone;

  const DossierPreviousBox({
    super.key,
    required this.enrollment,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final e = enrollment;
    final year = (e.previousAcademicYear ?? '').trim();
    final level = (e.previousSchoolLevel ?? '').trim();
    final school = (e.previousSchoolName ?? '').trim();
    final rate = e.previousRate;
    final rank = e.previousRank;
    final validated = e.validatedPreviousYear;
    return _Box(
      tone: tone,
      eyebrow: year.isEmpty
          ? l10n.pdPreviousYearEyebrowNoYear
          : l10n.pdPreviousYearEyebrow(year),
      children: [
        if (level.isNotEmpty) Text(level, style: _title),
        if (school.isNotEmpty)
          Text(
            school,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.sm,
          children: [
            if (rate != null)
              _Stat(
                l10n.pdAverage,
                l10n.pdPercent(_rate(rate)),
                tone: AppColors.vertSavane,
              ),
            if (rank != null)
              _Stat(
                l10n.pdRank,
                l10n.pdRankValue(rank),
                tone: AppColors.bleuProfond,
              ),
            if (validated != null)
              _Stat(
                l10n.pdYearResult,
                validated ? l10n.pdValidated : l10n.pdNotValidated,
                tone: validated ? AppColors.vertSavane : AppColors.error,
                small: true,
              ),
          ],
        ),
      ],
    );
  }

  static String _rate(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color tone;
  final bool small;

  const _Stat(this.label, this.value, {required this.tone, this.small = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      Text(
        value,
        style: (small ? AppTypography.titleSmall : AppTypography.titleLarge)
            .copyWith(color: tone, fontWeight: FontWeight.w700),
      ),
    ],
  );
}

final _title = AppTypography.titleMedium.copyWith(
  fontWeight: FontWeight.w700,
  color: AppColors.bleuProfond,
);

class DossierTargetBox extends StatelessWidget {
  final DossierFacts facts;

  /// « Changer de classe » (G3), sous « Inscrit le … ».
  final Widget? action;

  const DossierTargetBox({super.key, required this.facts, this.action});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final texts = DossierTexts(l10n);
    final view = facts.view;
    final e = view.detail.enrollment;
    final at = view.recordedAt ?? DateTime.tryParse(e.enrollmentDate.trim());
    final gender = DossierTexts.genderKey(view.detail.student.gender);
    final date = at == null
        ? texts.orDash(e.enrollmentDate)
        : l10n.pdLongDate(at);
    final agent = view.confirmedBy;
    final enrolled = agent != null && agent.hasName
        ? l10n.pdEnrolledOnBy(gender, date, agent.name!.trim())
        : l10n.pdEnrolledOn(gender, date);
    final sub = [?facts.cycleName, ?facts.schoolLabel].join(' · ');
    return _Box(
      tone: facts.cycleTone,
      eyebrow: facts.yearName == null
          ? l10n.pdTargetEyebrowNoYear
          : l10n.pdTargetEyebrow(facts.yearName!),
      children: [
        Text(texts.orDash(facts.levelName), style: _title),
        if (sub.isNotEmpty)
          Text(
            sub,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          enrolled,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
        ),
        if (action case final action?) ...[
          const SizedBox(height: AppSpacing.md),
          Align(alignment: AlignmentDirectional.centerStart, child: action),
        ],
      ],
    );
  }
}
