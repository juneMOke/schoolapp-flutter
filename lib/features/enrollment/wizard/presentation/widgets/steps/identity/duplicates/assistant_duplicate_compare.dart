import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « NOM Prénom · numéro » de la copie locale, le numéro lu par groupes.
String assistantGuardianLine(String? stored) =>
    stored?.replaceAllMapped(
      RegExp(r'\+\d{8,15}'),
      (m) => PhoneNumberFormat.display(m[0]!),
    ) ??
    '—';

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

  /// Le matricule, en chiffres de même chasse.
  static final matricule = AppTypography.bodySmall.copyWith(
    color: AppColors.textSecondary,
    fontFeatures: const [FontFeature.tabularFigures()],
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
      (l10n.asstDupGuardian, assistantGuardianLine(d?.guardianLine), '—'),
      (l10n.asstDupEnrolledOn, date(d?.enrollmentDate), '—'),
    ];
    // D6 : une valeur saisie identique au dossier existant est cochée.
    bool same(String a, String b) =>
        a != '—' && a.trim().toUpperCase() == b.trim().toUpperCase();
    const line = BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.border)),
    );
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(3),
        2: FlexColumnWidth(3),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      children: [
        TableRow(
          children: [
            const SizedBox.shrink(),
            _cell(Text(l10n.asstDupExisting, style: meta)),
            _cell(Text(l10n.asstDupYours, style: meta)),
          ],
        ),
        for (final (label, existing, yours) in rows)
          TableRow(
            decoration: line,
            children: [
              _cell(Text(label, style: meta)),
              _cell(
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: existing.isEmpty ? '—' : existing),
                      if (same(existing, yours))
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.xs),
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              size: AppTypography.labelMedium.fontSize,
                              color: AppColors.gestureOk,
                            ),
                          ),
                        ),
                    ],
                  ),
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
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
    padding: const EdgeInsets.symmetric(
      vertical: AppSpacing.sm,
      horizontal: AppSpacing.xs,
    ),
    child: child,
  );
}
