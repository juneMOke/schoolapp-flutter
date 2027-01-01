import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';

/// Lecture des réponses de `/my-schools`. Tolérante aux valeurs inconnues : un
/// serveur plus récent ajoute un point ou un état, il ne casse pas la page.
abstract final class MySchoolsWire {
  static MySchools list(Map<String, dynamic> json) => MySchools(
    isPlatform: json['audience'] == 'PLATFORM',
    groupName: _map(json['group'])?['name'] as String?,
    schools: [
      for (final entry in _maps(json['schools']))
        MySchool(
          id: entry['id'] as String,
          name: entry['name'] as String,
          municipality: _text(entry['municipality']),
          province: _text(entry['province']),
          role: _text(entry['role']),
          title: _text(entry['title']),
          isDefault: entry['isDefault'] == true,
          lastOpenedAt: _date(entry['lastOpenedAt']),
        ),
    ],
  );

  static SchoolsDashboard dashboard(Map<String, dynamic> json) {
    final period = _map(json['period']) ?? const {};
    final totals = _map(json['totals']) ?? const {};
    final issues = _map(totals['issues']) ?? const {};
    return SchoolsDashboard(
      computedAt: DateTime.parse(json['computedAt'] as String),
      academicYear: _text(json['academicYear']),
      period: CollectionPeriod.values.firstWhere(
        (p) => p.wire == period['code'],
        orElse: () => CollectionPeriod.currentMonth,
      ),
      periodFrom: _date(period['from']),
      periodTo: _date(period['to']),
      thresholds: {
        for (final MapEntry(:key, :value)
            in (_map(json['thresholds']) ?? const {}).entries)
          if (value case {'good': final num good, 'alert': final num alert})
            key: ThresholdBounds(good: good, alert: alert),
      },
      totals: SchoolsTotals(
        students: _int(totals['students']),
        studentsSinceStart: _int(totals['studentsSinceStart']),
        attendancePercent: _int(totals['attendancePercent']),
        staff: _int(totals['staff']),
        staffPresencePercent: _int(totals['staffPresencePercent']),
        openRegisters: _int(totals['openRegisters']),
        gradesPercent: _int(totals['gradesPercent']),
        successPercent: _int(totals['successPercent']),
        incidentsThisMonth: _int(totals['incidentsThisMonth']),
        issues: _int(issues['total']) ?? 0,
        urgentIssues: _int(issues['urgent']) ?? 0,
        money: [
          for (final m in _byCurrency(totals['money']))
            MoneyTotals(
              currency: m['currency'] as String,
              collected: _int(m['collectedInCents']),
              outstanding: _int(m['outstandingInCents']),
              balance: _int(m['balanceInCents']),
              expenses: _int(m['expensesInCents']),
              recoveryPercent: _int(m['recoveryPercent']),
            ),
        ],
      ),
      schools: [for (final s in _maps(json['schools'])) school(s)],
    );
  }

  static SchoolFigures school(Map<String, dynamic> json) => SchoolFigures(
    id: json['id'] as String,
    state: switch (json['state']) {
      'STOPPED' => SchoolState.stopped,
      'WATCH' => SchoolState.watch,
      _ => SchoolState.active,
    },
    computedAt: _date(json['computedAt']),
    principal: _text(json['principal']),
    phone: _text(json['phone']),
    cycles: [...?(json['cycles'] as List<dynamic>?)?.whereType<String>()],
    students: _section(
      json,
      'students',
      (m) => StudentFigures(
        count: _int(m['count']),
        sinceStart: _int(m['sinceStart']),
        attendancePercent: _int(m['attendancePercent']),
        level: _level(m['level']),
      ),
      const StudentFigures(),
    ),
    staff: _section(
      json,
      'staff',
      (m) => StaffFigures(
        count: _int(m['count']),
        presencePercent: _int(m['presencePercent']),
        level: _level(m['level']),
      ),
      const StaffFigures(),
    ),
    recovery: _section(
      json,
      'recovery',
      (m) => RecoveryFigures(
        level: _level(m['level']),
        byCurrency: [
          for (final c in _byCurrency(m['byCurrency']))
            CurrencyRate(c['currency'] as String, _int(c['percent']) ?? 0),
        ],
      ),
      const RecoveryFigures(byCurrency: []),
    ),
    collected: _money(json, 'collected'),
    outstanding: _money(json, 'outstanding'),
    registers: _section(
      json,
      'registers',
      (m) => RegisterFigures(
        lastDay: _date(m['lastDay']),
        isOpen: m['status'] == 'OPEN',
        level: _level(m['level']),
        open: _int(m['open']) ?? 0,
        openSince: _date(m['openSince']),
        balances: _amounts(m['balances']),
      ),
      null,
    ),
    expenses: _money(json, 'expenses'),
    payroll: _section(
      json,
      'payroll',
      (m) => PayrollFigures(
        month: _month(m['month']),
        isPaid: m['status'] == 'PAID',
        level: _level(m['level']),
        unpaidStaff: _int(m['unpaidStaff']) ?? 0,
      ),
      null,
    ),
    results: _section(
      json,
      'results',
      (m) => ResultFigures(
        gradesPercent: _int(m['gradesPercent']),
        gradesLevel: _level(m['gradesLevel']),
        stage: _text(m['stage']),
        successPercent: _int(m['successPercent']),
        successLevel: _level(m['successLevel']),
        lastSealedStage: _text(m['lastSealedStage']),
      ),
      const ResultFigures(),
    ),
    incidents: _section(
      json,
      'incidents',
      (m) => IncidentFigures(
        month: _int(m['month']) ?? 0,
        open: _int(m['open']) ?? 0,
        level: _level(m['level']),
      ),
      null,
    ),
    monthly: json['monthly'] == null
        ? null
        : [
            for (final m in _maps(json['monthly']))
              if (_month(m['month']) case final month?)
                MonthlyCollection(
                  month: month,
                  amount: MoneyAmount(
                    m['currency'] as String,
                    _int(m['amountInCents']) ?? 0,
                  ),
                  isCurrent: m['current'] == true,
                ),
          ],
    issues: [for (final issue in _maps(json['issues'])) ?_issue(issue)],
    usage: _section(
      json,
      'usage',
      (m) => UsageFigures(
        lastEntryAt: _date(m['lastEntryAt']),
        idleSchoolDays: _int(m['idleSchoolDays']) ?? 0,
        level: _level(m['level']),
      ),
      null,
    ),
  );

  /// Un point que cette version ne sait pas nommer est ignoré.
  static SchoolIssue? _issue(Map<String, dynamic> json) {
    final code = _byWire(IssueCode.values, json['code']);
    if (code == null) return null;
    final target = _map(json['target']);
    final page = _byWire(IssuePage.values, target?['page']);
    return SchoolIssue(
      code: code,
      severity:
          _byWire(IssueSeverity.values, json['severity']) ?? IssueSeverity.todo,
      theme: _byWire(IssueTheme.values, json['theme']) ?? IssueTheme.money,
      values: _map(json['values']) ?? const {},
      target: page == null
          ? null
          : IssueTarget(
              page,
              filter: _byWire(IssueFilter.values, target?['filter']),
            ),
    );
  }

  /// `REPORT_CARDS_READY` → `reportCardsReady`.
  static T? _byWire<T extends Enum>(List<T> values, Object? wire) {
    if (wire is! String) return null;
    final flat = wire.replaceAll('_', '').toLowerCase();
    for (final value in values) {
      if (value.name.toLowerCase() == flat) return value;
    }
    return null;
  }

  static FigureLevel? _level(Object? wire) => _byWire(FigureLevel.values, wire);

  /// Clé absente = pas le droit (`null`) ; clé à `null` = [empty], une rubrique
  /// permise mais sans valeur.
  static T? _section<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic>) read,
    T? empty,
  ) {
    if (!json.containsKey(key)) return null;
    final section = _map(json[key]);
    return section == null ? empty : read(section);
  }

  static List<MoneyAmount>? _money(Map<String, dynamic> json, String key) =>
      json.containsKey(key) ? _amounts(json[key]) : null;

  static List<MoneyAmount> _amounts(Object? list) => [
    for (final m in _byCurrency(list))
      MoneyAmount(m['currency'] as String, _int(m['amountInCents']) ?? 0),
  ];

  static Map<String, dynamic>? _map(Object? value) =>
      value is Map<String, dynamic> ? value : null;

  /// Une ligne par monnaie, les dollars d'abord : l'ordre de tous les écrans
  /// d'argent. Le serveur, lui, les range par code.
  static List<Map<String, dynamic>> _byCurrency(Object? value) {
    final rows = _maps(value).toList();
    return [
      ...rows.where((m) => m['currency'] == 'USD'),
      ...rows.where((m) => m['currency'] != 'USD'),
    ];
  }

  static Iterable<Map<String, dynamic>> _maps(Object? value) =>
      value is List ? value.whereType<Map<String, dynamic>>() : const [];

  static int? _int(Object? value) => value is num ? value.round() : null;

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  /// `2026-11` → 1er novembre 2026.
  static DateTime? _month(Object? value) =>
      value is String ? DateTime.tryParse('$value-01') : null;
}
