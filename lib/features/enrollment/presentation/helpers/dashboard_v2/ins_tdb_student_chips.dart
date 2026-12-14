import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une puce effaçable : son texte et le filtre sans elle.
typedef InsTdbChip = ({String label, InsTdbStudentFilter without});

/// Les puces des filtres posés, dans l'ordre des champs : « Inscrits
/// {période} », recherche, classe, type, sexe, dossier, « Il manque :
/// {motif} », tuteur, arriérés.
List<InsTdbChip> insTdbChips(
  InsTdbStudentFilter f,
  AppLocalizations l10n, {
  required String? Function(String id) className,
}) {
  final window = _window(f.window, l10n);
  return [
    if (window != null) (label: window, without: f.copyWith(window: const {})),
    if (f.q.isNotEmpty)
      (label: l10n.insTdbChipSearch(f.q), without: f.copyWith(q: '')),
    if (f.classroomId case final id?)
      (
        label: className(id) ?? l10n.insTdbFilterClass,
        without: f.copyWith(classroomId: null),
      ),
    if (f.type case final t?)
      (
        label: t == DirectoryType.newStudent
            ? l10n.insTdbLegendNew
            : l10n.insTdbLegendFormer,
        without: f.copyWith(type: null),
      ),
    if (f.gender case final g?)
      (
        label: g == 'FEMALE' ? l10n.insTdbChipGirls : l10n.insTdbChipBoys,
        without: f.copyWith(gender: null),
      ),
    if (f.dossier case final d?)
      (
        label: switch (d) {
          DirectoryDossier.complete => l10n.insTdbChipComplete,
          DirectoryDossier.incomplete => l10n.insTdbChipIncomplete,
          DirectoryDossier.deactivated => l10n.insTdbChipDeactivated,
          DirectoryDossier.noGuardian => l10n.insTdbGuardianWithout,
        },
        without: f.copyWith(dossier: null),
      ),
    if (f.missing case final m?)
      (
        label: l10n.insTdbChipMissing(
          DossierGapLabels.of(l10n, m).toLowerCase(),
        ),
        without: f.copyWith(missing: null),
      ),
    if (f.guardian case final g?)
      (
        label: g == DirectoryGuardian.withoutGuardian
            ? l10n.insTdbGuardianWithout
            : l10n.insTdbGuardianWith,
        without: f.copyWith(guardian: null),
      ),
    if (f.arrears case final a?)
      (
        label: a == DirectoryArrears.withArrears
            ? l10n.insTdbArrearsWith
            : l10n.insTdbArrearsUpToDate,
        without: f.copyWith(arrears: null),
      ),
  ];
}

/// « Inscrits aujourd’hui », « Inscrits du 31/08/2026 au 05/09/2026 »…
String? _window(Map<String, String> w, AppLocalizations l10n) {
  if (w.isEmpty) return null;
  final from = w['from'];
  final to = w['to'];
  if (w['date'] case final day?) return l10n.insTdbChipOn(formatIsoDay(day));
  if (from != null && to != null) {
    return from == to
        ? l10n.insTdbChipOn(formatIsoDay(from))
        : l10n.insTdbChipRange(formatIsoDay(from), formatIsoDay(to));
  }
  return switch (w['period']) {
    'today' => l10n.insTdbChipToday,
    'week' => l10n.insTdbChipWeek,
    'month' => l10n.insTdbChipMonth,
    'opening' => l10n.insTdbChipOpening,
    _ => l10n.insTdbChipPeriod,
  };
}
