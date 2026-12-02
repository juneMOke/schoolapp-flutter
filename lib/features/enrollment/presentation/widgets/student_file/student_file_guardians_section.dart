import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_utils.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_identity_sections.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_info_band.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// 4 · Parents / tuteurs : le tableau de la Fiche (Lien · Nom complet ·
/// Téléphone · E-mail) ; en mise en page étroite, une ligne par tuteur.
/// Le premier numéro est le principal (R11) ; chaque numéro lance l'appel.
class StudentFileGuardiansSection extends StatelessWidget {
  final List<ParentSummary> parents;
  final List<DossierGap> gaps;
  final StudentFileEditStep onEdit;

  const StudentFileGuardiansSection({
    super.key,
    required this.parents,
    required this.gaps,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = parents.isEmpty
        ? l10n.studentFileSectionGuardians
        : l10n.studentFileSectionGuardiansCount(parents.length);
    final narrow = studentFileIsNarrow(context);
    return StudentFileSection(
      number: 4,
      title: title,
      hasGap: gaps.contains(DossierGap.guardian),
      action: studentFileEditAction(
        l10n,
        section: l10n.studentFileSectionGuardians,
        step: EnrollmentWizardStep.guardian,
        onEdit: onEdit,
      ),
      child: parents.isEmpty
          ? _empty(l10n)
          : narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final p in parents) _line(l10n, p)],
            )
          : _table(l10n),
    );
  }

  Widget _empty(AppLocalizations l10n) {
    final onEdit = this.onEdit;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.studentFileNoGuardian,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.warningInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        StudentFileToCompleteTag(
          label: l10n.studentFileAddGuardian,
          onTap: onEdit == null
              ? null
              : () => onEdit(EnrollmentWizardStep.guardian),
        ),
      ],
    );
  }

  static String _name(ParentSummary p) => PersonNameFormat.full(
    lastName: p.lastName,
    surname: p.surname,
    firstName: p.firstName,
  );

  Widget _phones(AppLocalizations l10n, ParentSummary p) {
    final phones = p.allPhones;
    if (phones.isEmpty) return Text('—', style: _cell);
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, phone) in phones.indexed) ...[
          StudentFilePhoneLink(phone: phone, style: _cell),
          if (i == 0) _principal(l10n),
        ],
      ],
    );
  }

  Widget _principal(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.xs,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: const BoxDecoration(
      color: AppColors.terreCuiteSoft,
      borderRadius: AppRadius.brSm,
    ),
    child: Text(
      l10n.studentFileGuardianPrincipal.toUpperCase(),
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.terreCuiteDark,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  static final TextStyle _cell = AppTypography.bodySmall.copyWith(
    color: AppColors.textPrimary,
  );

  Widget _table(AppLocalizations l10n) {
    Widget head(String text) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: Text(text.toUpperCase(), style: studentFileLabelStyle()),
    );
    Widget cell(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
    const rule = BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    );
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(4),
        2: FlexColumnWidth(4),
        3: FlexColumnWidth(3),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: rule,
          children: [
            head(l10n.studentFileColRelation),
            head(l10n.studentFileColName),
            head(l10n.studentFileColPhone),
            head(l10n.studentFileColEmail),
          ],
        ),
        for (final p in parents)
          TableRow(
            decoration: rule,
            children: [
              cell(
                Text(
                  EnrollmentSummaryUtils.relationshipLabel(
                    p.relationshipType,
                    l10n,
                  ),
                  style: _cell,
                ),
              ),
              cell(
                Text(
                  _name(p),
                  style: _cell.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              cell(_phones(l10n, p)),
              cell(Text(p.email.trim().isEmpty ? '—' : p.email, style: _cell)),
            ],
          ),
      ],
    );
  }

  Widget _line(AppLocalizations l10n, ParentSummary p) => Container(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_name(p), style: _cell.copyWith(fontWeight: FontWeight.w700)),
        Text(
          [
            EnrollmentSummaryUtils.relationshipLabel(p.relationshipType, l10n),
            if (p.email.trim().isNotEmpty) p.email,
          ].join(' · '),
          style: _cell.copyWith(color: AppColors.textSecondary),
        ),
        _phones(l10n, p),
      ],
    ),
  );
}
