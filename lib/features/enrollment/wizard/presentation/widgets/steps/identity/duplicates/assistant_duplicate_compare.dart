import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// R6 : « Dossier existant / Votre saisie », ligne à ligne.
class AssistantDuplicateCompare extends StatelessWidget {
  final EnrollmentDuplicateCandidate candidate;
  final AssistantIdentity typed;

  const AssistantDuplicateCompare({
    super.key,
    required this.candidate,
    required this.typed,
  });

  /// Le style des libellés et métadonnées de la fenêtre.
  static final meta = AppTypography.bodySmall.copyWith(
    color: AppColors.textSecondary,
  );

  /// « NOM POST-NOM Prénom », sans les parts vides.
  static String nameOf(String last, String surname, String first) => [
    last,
    surname,
    first,
  ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final id = candidate.identity;
    final t = typed;
    final d = candidate.details;
    String sex(String? g) => switch (g) {
      'MALE' => l10n.asstDupBoy,
      'FEMALE' => l10n.asstDupGirl,
      _ => '—',
    };
    String date(String? iso) => iso == null || iso.trim().isEmpty
        ? '—'
        : AssistantDateField.display(iso.split('T').first);
    final rows = [
      (
        l10n.asstDupFullName,
        nameOf(id.lastName, id.surname, id.firstName),
        nameOf(t.lastName, t.surname, t.firstName),
      ),
      (l10n.asstDupBorn, date(id.dateOfBirth), date(t.dateOfBirth)),
      (l10n.asstSex, sex(d?.gender), sex(t.gender)),
      (l10n.asstDupClass, [?d?.levelName, ?d?.levelGroupName].join(' · '), '—'),
      (l10n.asstDupGuardian, d?.guardianLine ?? '—', '—'),
      (l10n.asstDupEnrolledOn, date(d?.enrollmentDate), '—'),
    ];
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(3),
        2: FlexColumnWidth(3),
      },
      children: [
        TableRow(
          children: [
            const SizedBox.shrink(),
            Text(l10n.asstDupExisting, style: meta),
            Text(l10n.asstDupYours, style: meta),
          ],
        ),
        for (final (label, existing, yours) in rows)
          TableRow(
            children: [
              _cell(Text(label, style: meta)),
              _cell(
                Text(
                  existing.isEmpty ? '—' : existing,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _cell(Text(yours, style: meta)),
            ],
          ),
      ],
    );
  }

  static Widget _cell(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
    child: child,
  );
}
