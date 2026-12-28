import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

extension FilledText on String? {
  bool get isFilled => this?.trim().isNotEmpty ?? false;
}

/// Les lignes composées de l'écran Vérifier : ce qui manque ne laisse ni trou
/// ni séparateur orphelin.
abstract final class AssistantReviewLines {
  /// « Né le 14/01/2012 à Kinshasa · Congolaise ».
  static String born(AppLocalizations l10n, AssistantIdentity id) {
    final date = id.dateOfBirth == null
        ? l10n.asstReviewNone
        : AssistantDateField.display(id.dateOfBirth!);
    final gender = id.gender ?? '';
    return [
      id.birthPlace.isFilled
          ? l10n.asstReviewBornAt(gender, date, id.birthPlace)
          : l10n.asstReviewBornOn(gender, date),
      id.nationality,
    ].where((p) => p.isFilled).join(' · ');
  }

  /// « C.S. La Grâce · 5ème primaire · 74 % · réussie ».
  static String previous(AppLocalizations l10n, AssistantPreviousYear p) {
    final rate = p.rate;
    return [
      p.schoolName,
      p.levelName,
      p.academicYear,
      if (rate != null)
        l10n.pdPercent(
          (rate == rate.roundToDouble() ? '${rate.toInt()}' : '$rate')
              .replaceAll('.', l10n.localeName.startsWith('fr') ? ',' : '.'),
        ),
      if (p.validated case final passed?)
        passed ? l10n.asstReviewYearPassed : l10n.asstReviewYearFailed,
    ].where((t) => t.isFilled).join(' · ');
  }
}
