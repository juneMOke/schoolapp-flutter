import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_name_order.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_view.dart';

/// Le tableau de bord calculé **sur la tablette**, quand le réseau manque :
/// mêmes règles que le serveur, verrouillées par les vecteurs partagés
/// (`staff-dashboard-vectors.json`). L'écran l'annonce comme tel.
///
/// [documentsVisible] : un compte sans `hr.document.read` n'a pas les pièces
/// sur sa tablette — les dossiers sont alors absents, jamais « incomplets ».
class HrLocalDashboard {
  final String _today;
  final String? _yearStart;
  final bool _documentsVisible;
  final List<StaffFileRow> _rows;

  HrLocalDashboard._(
    this._today,
    this._yearStart,
    this._documentsVisible,
    this._rows,
  );

  /// [today] : le jour de l'école. [yearStart] : le premier jour de l'année
  /// scolaire courante, `null` si l'école n'en a pas.
  factory HrLocalDashboard.of(
    StaffFileSnapshot snapshot, {
    required String today,
    required String? yearStart,
    required bool documentsVisible,
  }) => HrLocalDashboard._(
    today,
    yearStart,
    documentsVisible,
    StaffFileView.build(
      snapshot,
      query: StaffFileQuery.none,
      today: today,
      documentsVisible: documentsVisible,
    ).all,
  );

  /// Peut-on dire quels dossiers sont incomplets ?
  bool get knowsDossiers => _dossiers() != null;

  HrStaffStats stats({DateTime? situationAt}) {
    final years = [
      for (final row in _rows)
        ?HrSeniority.yearsAt(row.member.entryDate, _today),
    ];
    return HrStaffStats(
      asOf: _today,
      headcount: _rows.length,
      sexes: _split(_rows),
      averageSeniority: _average(years),
      seniorityBase: years.length,
      dean: _dean(),
      categories: [
        for (final key in HrCategoryKey.values)
          if (_split(_rows.where((r) => _keyOf(r) == key)) case final split
              when split.total > 0)
            HrCategoryCount(key: key, split: split),
      ],
      seniorityBands: {
        for (final band in HrSeniorityBand.values)
          band: years.where((y) => HrSeniorityBand.of(y) == band).length,
      },
      seniorityUnknown: _rows.length - years.length,
      dossiers: _dossiers(),
      newThisYear: _newThisYear(),
      situationAt: situationAt,
      source: HrDashboardSource.tablet,
    );
  }

  HrStaffMembersPage members(
    HrRosterQuery query, {
    required int page,
    required int size,
  }) {
    final rows = query.apply(_rows, today: _today);
    return HrStaffMembersPage(
      totalElements: rows.length,
      page: page,
      size: size,
      items: [for (final row in rows.skip(page * size).take(size)) _rowOf(row)],
    );
  }

  HrStaffMemberRow _rowOf(StaffFileRow row) {
    final member = row.member;
    final dossier = row.dossier;
    return HrStaffMemberRow(
      id: member.id,
      staffNumber: member.staffNumber,
      lastName: member.lastName,
      middleName: member.middleName,
      firstName: member.firstName,
      sex: member.sex,
      category: _keyOf(row),
      jobTitle: member.jobTitle,
      branches: member.branches,
      entryDate: member.entryDate,
      seniorityYears: HrSeniority.yearsAt(member.entryDate, _today),
      contractKind: row.kind,
      dossier: dossier == null || !dossier.isKnown
          ? null
          : HrDossierCount(provided: dossier.done, required: dossier.total),
    );
  }

  static HrCategoryKey _keyOf(StaffFileRow row) =>
      HrCategoryKey.of(row.member.category);

  static HrSexSplit _split(Iterable<StaffFileRow> rows) {
    int of(StaffSex? sex) => rows.where((r) => r.member.sex == sex).length;
    return HrSexSplit(
      women: of(StaffSex.female),
      men: of(StaffSex.male),
      unknown: of(null),
    );
  }

  /// Au dixième, demi vers le haut, en entiers : `2.25` en virgule flottante
  /// ne s'arrondirait pas toujours comme au serveur.
  static double? _average(List<int> years) {
    if (years.isEmpty) return null;
    final sum = years.fold(0, (a, b) => a + b);
    return (sum * 20 + years.length) ~/ (2 * years.length) / 10;
  }

  /// L'agent entré le premier ; à date égale, l'ordre alphabétique.
  HrDean? _dean() {
    StaffMember? dean;
    DateTime? first;
    for (final row in _rows) {
      final entry = HrSeniority.entryOf(row.member.entryDate);
      if (entry == null) continue;
      final current = dean;
      if (first == null ||
          current == null ||
          entry.isBefore(first) ||
          (entry == first && HrNameOrder.compare(row.member, current) < 0)) {
        first = entry;
        dean = row.member;
      }
    }
    if (dean == null) return null;
    return HrDean(
      staffMemberId: dean.id,
      lastName: dean.lastName,
      middleName: dean.middleName,
      firstName: dean.firstName,
      entryDate: dean.entryDate!.trim(),
      years: HrSeniority.yearsAt(dean.entryDate, _today)!,
    );
  }

  HrDossierTotals? _dossiers() {
    if (!_documentsVisible) return null;
    // Pièces exigées pas encore descendues : on ne sait pas, on ne dit rien.
    if (_rows.any((r) => !(r.dossier?.isKnown ?? false))) return null;
    final incomplete = _rows.where((r) => r.isIncomplete).length;
    return HrDossierTotals(
      complete: _rows.length - incomplete,
      incomplete: incomplete,
    );
  }

  int? _newThisYear() {
    final start = HrSeniority.entryOf(_yearStart);
    final today = DateTime.tryParse(_today);
    if (start == null || today == null) return null;
    return _rows.where((row) {
      final entry = HrSeniority.entryOf(row.member.entryDate);
      return entry != null && !entry.isBefore(start) && !entry.isAfter(today);
    }).length;
  }
}
