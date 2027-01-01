/// Les réponses du serveur pour les quatre écoles de la maquette, au
/// vendredi 11 décembre 2026.
Map<String, dynamic> mySchoolsJson({int count = 4, bool team = false}) => {
  'audience': team ? 'PLATFORM' : 'MEMBER',
  'group': {'id': 'g1', 'name': 'Groupe scolaire Eteelo'},
  'schools': [
    for (final s in _schools.take(count))
      {
        'id': s.id,
        'name': s.name,
        'municipality': s.town,
        'province': s.province,
        'logo': null,
        'role': team ? null : 'DIRECTOR',
        'title': team || s.id == 'go' ? null : 'Promoteur',
        'isDefault': s.id == 'go',
        'lastOpenedAt': s.id == 'go' ? '2026-12-10T08:00:00Z' : null,
      },
  ],
};

typedef _School = ({String id, String name, String town, String province});

const List<_School> _schools = [
  (
    id: 'go',
    name: 'Complexe scolaire Eteelo · Gombe',
    town: 'Gombe',
    province: 'Kinshasa-Lukunga',
  ),
  (
    id: 'li',
    name: 'Complexe scolaire Eteelo · Limete',
    town: 'Limete',
    province: 'Kinshasa-Mont-Amba',
  ),
  (
    id: 'ng',
    name: 'Complexe scolaire Eteelo · Ngaliema',
    town: 'Ngaliema',
    province: 'Kinshasa-Lukunga',
  ),
  (
    id: 'ki',
    name: 'École primaire Eteelo · Kintambo',
    town: 'Kintambo',
    province: 'Kinshasa-Lukunga',
  ),
];

Map<String, dynamic> issueJson(
  String code,
  String severity,
  String theme,
  Map<String, dynamic> values, [
  Map<String, dynamic>? target,
]) => {
  'code': code,
  'severity': severity,
  'theme': theme,
  'values': values,
  'target': target ?? _targets[code],
};

/// La caisse d'hier n'a pas de cible : un constat.
const _targets = {
  'SERIOUS_INCIDENT': {'page': 'DISCIPLINE', 'filter': 'SERIOUS_OPEN'},
  'PAYROLL_UNPAID': {'page': 'PAYROLL', 'filter': 'UNPAID'},
  'LOW_RECOVERY': {'page': 'RECOVERY', 'filter': null},
  'EXPENSES_TO_APPROVE': {'page': 'EXPENSES', 'filter': 'PENDING'},
  'REPORT_CARDS_READY': {'page': 'REPORT_CARDS', 'filter': null},
  'EXAM_GRADES_LOW': {'page': 'GRADE_ENTRY', 'filter': null},
};

Map<String, dynamic> _figures(
  String id, {
  required String state,
  required int students,
  required int delta,
  required List<(String, int)> recovery,
  required String recoveryLevel,
  bool open = false,
  required List<Map<String, dynamic>> issues,
}) => {
  'id': id,
  'state': state,
  'computedAt': '2026-12-11T09:00:00Z',
  'students': {
    'count': students,
    'sinceStart': delta,
    'attendancePercent': 95,
    'level': 'GOOD',
  },
  'recovery': {
    'level': recoveryLevel,
    'byCurrency': [
      for (final (currency, percent) in recovery)
        {'currency': currency, 'percent': percent},
    ],
  },
  'registers': {
    'lastDay': '2026-12-10',
    'status': open ? 'OPEN' : 'CLOSED',
    'level': open ? 'ALERT' : 'GOOD',
    'open': open ? 1 : 0,
    'openSince': open ? '2026-12-10' : null,
    'balances': <Object>[],
  },
  'issues': issues,
};

Map<String, dynamic> dashboardJson() => {
  'computedAt': '2026-12-11T09:00:00Z',
  'academicYear': '2026-2027',
  'period': {'code': 'CURRENT_MONTH', 'from': '2026-12-01', 'to': '2026-12-11'},
  'thresholds': <String, dynamic>{},
  'totals': {
    'students': 2229,
    'issues': {'total': 10, 'urgent': 3},
    'money': <Object>[],
  },
  'schools': [
    _figures(
      'go',
      state: 'ACTIVE',
      students: 612,
      delta: 14,
      recovery: [('USD', 74)],
      recoveryLevel: 'GOOD',
      issues: [
        issueJson('EXPENSES_TO_APPROVE', 'TODO', 'MONEY', {'count': 2}),
      ],
    ),
    _figures(
      'li',
      state: 'WATCH',
      students: 948,
      delta: 17,
      recovery: [('USD', 63), ('CDF', 71)],
      recoveryLevel: 'WATCH',
      open: true,
      issues: [
        issueJson('SERIOUS_INCIDENT', 'URGENT', 'PEDAGOGY', {
          'count': 1,
          'date': '2026-12-09',
        }),
        issueJson('REGISTER_NOT_CLOSED', 'URGENT', 'MONEY', {
          'count': 1,
          'date': '2026-12-10',
        }),
        issueJson('EXPENSES_TO_APPROVE', 'TODO', 'MONEY', {'count': 3}),
        issueJson('REPORT_CARDS_READY', 'TODO', 'PEDAGOGY', {
          'stage': '1er trimestre',
        }),
      ],
    ),
    _figures(
      'ng',
      state: 'WATCH',
      students: 431,
      delta: -15,
      recovery: [('USD', 47)],
      recoveryLevel: 'ALERT',
      issues: [
        issueJson('PAYROLL_UNPAID', 'URGENT', 'MONEY', {
          'count': 12,
          'month': '2026-11-01',
        }),
        issueJson('LOW_RECOVERY', 'IMPORTANT', 'MONEY', {
          'percent': 47,
          'currency': 'USD',
        }),
        issueJson('EXPENSES_TO_APPROVE', 'TODO', 'MONEY', {'count': 1}),
        issueJson('EXAM_GRADES_LOW', 'TODO', 'PEDAGOGY', {
          'percent': 52,
          'stage': '1er trimestre',
        }),
      ],
    ),
    _figures(
      'ki',
      state: 'ACTIVE',
      students: 238,
      delta: 12,
      recovery: [('USD', 69)],
      recoveryLevel: 'WATCH',
      issues: [
        issueJson('EXAM_GRADES_LOW', 'TODO', 'PEDAGOGY', {
          'percent': 38,
          'stage': '1er trimestre',
        }),
      ],
    ),
  ],
};

/// Les chiffres complets de la maquette du tableau de bord : tout ce que la
/// direction a le droit de voir.
Map<String, dynamic> fullDashboardJson({String period = 'CURRENT_MONTH'}) {
  final json = dashboardJson();
  List<Map<String, dynamic>> amounts(int usd, int cdf) => [
    {'currency': 'USD', 'amountInCents': usd * 100},
    {'currency': 'CDF', 'amountInCents': cdf * 100},
  ];
  const rows = [
    // personnel, présence, encaissé $/FC, dû $/FC, caisses $/FC, dépenses $,
    // notes saisies, réussite, incidents
    (
      'go',
      46,
      96,
      8430,
      1204000,
      29770,
      1200000,
      3330,
      884000,
      5200,
      82,
      72,
      3,
    ),
    (
      'li',
      64,
      93,
      12120,
      1600000,
      70150,
      4100000,
      5240,
      1190000,
      8100,
      74,
      66,
      6,
    ),
    ('ng', 33, 90, 4150, 735000, 48400, 2300000, 2100, 640000, 3900, 52, 58, 4),
    ('ki', 17, 97, 2360, 384000, 10800, 1095000, 1400, 393000, 1250, 38, 0, 1),
  ];
  const months = {
    'go': [33900, 21900, 20490, 8430],
    'li': [46600, 31700, 29100, 12120],
    'ng': [15900, 12100, 10770, 4150],
    'ki': [10400, 5800, 5390, 2360],
  };
  String level(int value, int good, int alert) => value >= good
      ? 'GOOD'
      : value < alert
      ? 'ALERT'
      : 'WATCH';
  for (final school in (json['schools'] as List).cast<Map<String, dynamic>>()) {
    final r = rows.firstWhere((r) => r.$1 == school['id']);
    final unpaid = r.$1 == 'ng' ? 33 : 0;
    (school['registers'] as Map<String, dynamic>)['balances'] = amounts(
      r.$8,
      r.$9,
    );
    school.addAll({
      'principal': 'Moke Junior',
      'staff': {
        'count': r.$2,
        'presencePercent': r.$3,
        'level': level(r.$3, 95, 85),
      },
      'collected': amounts(r.$4, r.$5),
      'outstanding': amounts(r.$6, r.$7),
      'expenses': amounts(r.$10, 0),
      'payroll': {
        'month': '2026-11',
        'status': unpaid == 0 ? 'PAID' : 'UNPAID',
        'level': unpaid == 0 ? 'GOOD' : 'ALERT',
        'unpaidStaff': unpaid,
      },
      'results': {
        'gradesPercent': r.$11,
        'gradesLevel': level(r.$11, 90, 60),
        'stage': '1er trimestre',
        'successPercent': r.$12 == 0 ? null : r.$12,
        'successLevel': r.$12 == 0 ? null : level(r.$12, 70, 50),
        'lastSealedStage': r.$12 == 0 ? null : 'Période 2',
      },
      'incidents': {'month': r.$13, 'open': 0, 'level': null},
      'monthly': [
        for (final (index, usd) in months[r.$1]!.indexed) ...[
          {
            'month': '2026-${(9 + index).toString().padLeft(2, '0')}',
            'currency': 'USD',
            'amountInCents': usd * 100,
            'current': index == 3,
          },
          {
            'month': '2026-${(9 + index).toString().padLeft(2, '0')}',
            'currency': 'CDF',
            'amountInCents': usd * 15000,
            'current': index == 3,
          },
        ],
      ],
    });
  }
  return json
    ..['period'] = {'code': period}
    ..['thresholds'] = {
      'recovery': {'good': 70, 'alert': 50},
      'studentAttendance': {'good': 92, 'alert': 85},
      'staffPresence': {'good': 95, 'alert': 88},
      'grades': {'good': 90, 'alert': 60},
      'success': {'good': 70, 'alert': 50},
    }
    ..['totals'] = {
      'students': 2229,
      'studentsSinceStart': 28,
      'attendancePercent': 95,
      'staff': 160,
      'staffPresencePercent': 94,
      'openRegisters': 1,
      'gradesPercent': 68,
      'successPercent': 66,
      'incidentsThisMonth': 14,
      'issues': {'total': 10, 'urgent': 3},
      'money': [
        {
          'currency': 'USD',
          'collectedInCents': 2706000,
          'outstandingInCents': 15912000,
          'balanceInCents': 1207000,
          'expensesInCents': 1845000,
          'recoveryPercent': 64,
        },
        {
          'currency': 'CDF',
          'collectedInCents': 392300000,
          'outstandingInCents': 869500000,
          'balanceInCents': 310700000,
          'expensesInCents': 0,
          'recoveryPercent': 71,
        },
      ],
    };
}

/// Des écoles clientes pour l'équipe ETEELO : la première est à l'arrêt et
/// porte une urgence, l'effectif décroît.
Map<String, dynamic> teamSchoolsJson({int count = 24}) => {
  'audience': 'PLATFORM',
  'group': null,
  'schools': [
    for (var i = 0; i < count; i++)
      {
        'id': 's$i',
        'name': 'École $i',
        'municipality': i.isEven ? 'Gombe' : 'Kalamu',
        // Deux casses d'une même province.
        'province': i.isEven
            ? (i % 4 == 0 ? 'Kinshasa-Lukunga' : 'kinshasa-lukunga')
            : 'Funa',
        'role': null,
        'title': null,
        'isDefault': false,
        'lastOpenedAt': null,
      },
  ],
};

Map<String, dynamic> teamDashboardJson({int count = 24}) {
  final member = fullDashboardJson();
  final models = (member['schools'] as List).cast<Map<String, dynamic>>();
  return {
    ...member,
    'schools': [
      for (var i = 0; i < count; i++)
        {
          ...models[i % models.length],
          'id': 's$i',
          'state': i % 12 == 0
              ? 'STOPPED'
              : i.isEven
              ? 'WATCH'
              : 'ACTIVE',
          'principal': i == 0 ? 'Kitenge Banza Paul' : 'Direction $i',
          'students': {
            'count': 1000 - i,
            'sinceStart': 3,
            'attendancePercent': 94,
            'level': 'GOOD',
          },
          'issues': [
            if (i % 12 == 0)
              issueJson('NO_ACTIVITY', 'URGENT', 'USAGE', {
                'days': 5,
                'lastEntryAt': '2026-12-04T09:00:00Z',
              }),
            if (i.isEven)
              issueJson('EXPENSES_TO_APPROVE', 'TODO', 'MONEY', {'count': 2}),
          ],
          'usage': {
            'lastEntryAt': i % 12 == 0
                ? '2026-12-05T09:00:00Z'
                : '2026-12-11T07:00:00Z',
            'idleSchoolDays': i % 12 == 0 ? 5 : 0,
            'level': i % 12 == 0 ? 'ALERT' : 'GOOD',
          },
        },
    ],
  };
}
