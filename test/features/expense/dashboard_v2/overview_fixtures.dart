import 'package:school_app_flutter/features/expense/dashboard_v2/data/expense_overview_wire.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';

/// Le jour des tests : le 5 septembre 2026, comme la maquette.
final overviewToday = DateTime(2026, 9, 5);

Map<String, dynamic> _tally(int amount, int count) => {
  'amount': amount,
  'count': count,
};

Map<String, dynamic> _waiting(
  int cdf,
  int usd,
  int count, {
  int? oldest,
  int late = 0,
}) => {
  'currencies': [
    {'currency': 'CDF', ..._tally(cdf, cdf == 0 ? 0 : count)},
    {'currency': 'USD', ..._tally(usd, usd == 0 ? 0 : 1)},
  ],
  'oldestDays': oldest,
  'lateCount': late,
};

Map<String, dynamic> _todo(
  String code,
  int count, {
  int cdf = 0,
  int usd = 0,
  int? oldest,
  bool high = false,
  List<String>? ids = const ['e1', 'e2'],
}) => {
  'code': code,
  'count': count,
  'currencies': [
    {'currency': 'CDF', ..._tally(cdf, cdf == 0 ? 0 : 1)},
    {'currency': 'USD', ..._tally(usd, usd == 0 ? 0 : 1)},
  ],
  'oldestDays': oldest,
  'severity': high ? 'HIGH' : 'NORMAL',
  'expenseIds': ids,
};

const _months = [
  '2026-08', '2026-09', '2026-10', '2026-11', '2026-12', '2027-01', //
  '2027-02', '2027-03', '2027-04', '2027-05', '2027-06', '2027-07',
];

List<Map<String, dynamic>> _year(
  Map<int, (int, int, int)> months,
  List<int> previous,
) => [
  for (final (i, key) in _months.indexed)
    {
      'key': key,
      'disbursed': months[i]?.$1 ?? 0,
      'ofWhichSalaries': months[i]?.$2 ?? 0,
      'committed': months[i]?.$3 ?? 0,
      'previousYear': previous[i],
      'current': i == 1,
    },
];

/// Les chiffres de la maquette, en centimes.
Map<String, dynamic> overviewJson({
  bool salaries = true,
  bool daily = false,
  List<Map<String, dynamic>>? todo,
}) => {
  'context': {
    'schoolYear': '2026-2027',
    'period': daily ? 'month' : 'year',
    'periodStart': daily ? '2026-09-01' : '2026-08-01',
    'periodEnd': daily ? '2026-09-30' : '2027-07-31',
    'generatedAt': '2026-09-05T13:03:11Z',
  },
  'academicYearId': 'year-1',
  'zone': 'Africa/Kinshasa',
  'today': '2026-09-05',
  'granularity': daily ? 'day' : 'month',
  'salariesVisible': salaries,
  'currencies': [
    {
      'currency': 'CDF',
      'disbursed': _tally(238200000, 13),
      'ofWhichSalaries': salaries ? _tally(0, 0) : null,
      'trend': {
        'percent': -49,
        'unavailableReason': null,
        'current': {'from': '2026-08-01', 'to': '2026-09-05', 'amount': 1},
        'previous': {'from': '2025-08-01', 'to': '2025-09-05', 'amount': 2},
      },
      'series': daily
          ? [
              for (var d = 1; d <= 30; d++)
                {
                  'key': '2026-09-${d.toString().padLeft(2, '0')}',
                  'disbursed': d <= 5 ? d * 9000000 : 0,
                  'ofWhichSalaries': 0,
                  'committed': d == 3 ? 12000000 : 0,
                  'previousYear': null,
                  'current': d == 5,
                },
            ]
          : _year(
              const {0: (187750000, 0, 6050000), 1: (50450000, 0, 42000000)},
              const [
                410450000, 430000000, 220000000, 440000000, 443000000, //
                345000000, 352000000, 346000000, 370000000, 296000000,
                262000000, 410000000,
              ],
            ),
      'families': [
        {
          'code': 'PURCHASES',
          'label': 'Achats et consommables',
          'shortLabel': 'Achats',
          'accounts': '60',
          ..._tally(141700000, 8),
          'sharePercent': 59,
          'types': [
            {
              'typeId': 'elec',
              'code': 'ELECTRICITE',
              'label': 'Électricité & eau',
              ..._tally(95400000, 5),
              'sharePercent': 40,
            },
            {
              'typeId': 'carb',
              'code': 'CARBURANT',
              'label': 'Carburant & transport',
              ..._tally(46300000, 3),
              'sharePercent': 19,
            },
          ],
        },
        {
          'code': 'ACTIVITIES',
          'label': 'Activités et charges diverses',
          'shortLabel': 'Activités & divers',
          'accounts': '65',
          ..._tally(96500000, 5),
          'sharePercent': 41,
          'types': [
            {
              'typeId': 'div',
              'code': 'DIVERS',
              'label': 'Divers',
              ..._tally(96500000, 5),
              'sharePercent': 41,
            },
          ],
        },
      ],
      'sources': [
        {'code': 'CASH', ..._tally(157300000, 9)},
        {'code': 'BANK', ..._tally(61200000, 3)},
        {'code': 'MOBILE_MONEY', ..._tally(19700000, 1)},
      ],
      'miscShare': {..._tally(96500000, 5), 'sharePercent': 41},
    },
    {
      'currency': 'USD',
      'disbursed': _tally(450200, 34),
      'ofWhichSalaries': salaries ? _tally(219400, 21) : null,
      'trend': {
        'percent': daily ? null : 3,
        'unavailableReason': daily ? 'PREVIOUS_PERIOD_EMPTY' : null,
        'current': null,
        'previous': null,
      },
      'series': daily
          ? [
              for (var d = 1; d <= 30; d++)
                {
                  'key': '2026-09-${d.toString().padLeft(2, '0')}',
                  'disbursed': 0,
                  'ofWhichSalaries': salaries ? 0 : null,
                  'committed': 0,
                  'previousYear': null,
                  'current': d == 5,
                },
            ]
          : _year(
              const {0: (450200, 219400, 14000), 1: (0, 0, 193400)},
              const [
                210000, 155000, 252000, 250000, 200000, 330000, //
                203000, 175000, 248000, 167000, 212000, 223000,
              ],
            ),
      'families': [
        if (salaries)
          {
            'code': 'SALARIES',
            'label': 'Salaires (personnel)',
            'shortLabel': 'Salaires',
            'accounts': '66',
            ..._tally(219400, 21),
            'sharePercent': 49,
            'types': <Object>[],
          },
        {
          'code': 'SERVICES',
          'label': 'Services extérieurs',
          'shortLabel': 'Services',
          'accounts': '62-63',
          ..._tally(68100, 4),
          'sharePercent': 15,
          'types': [
            {
              'typeId': 'net',
              'code': 'INTERNET',
              'label': 'Internet',
              ..._tally(68100, 4),
              'sharePercent': 15,
            },
          ],
        },
      ],
      'sources': [
        {'code': 'CASH', ..._tally(266900, 17)},
        {'code': 'BANK', ..._tally(77800, 9)},
        {'code': 'MOBILE_MONEY', ..._tally(105500, 8)},
      ],
      'miscShare': {..._tally(0, 0), 'sharePercent': 0},
    },
  ],
  'toDate': {
    'toPay': _waiting(48050000, 234800, 11, oldest: 38, late: 4),
    'pending': _waiting(148600000, 223200, 23, oldest: 23, late: 10),
    'toVisa': _waiting(53500000, 0, 4, oldest: 5),
    'flagged': _waiting(1000000, 0, 7, oldest: 40, late: 7),
  },
  'todo':
      todo ??
      [
        _todo(
          'PENDING_LATE',
          10,
          cdf: 53800000,
          usd: 67400,
          oldest: 23,
          high: true,
        ),
        _todo('FLAGGED', 7, cdf: 1000000, oldest: 40, high: true),
        _todo('TO_VISA', 4, cdf: 53500000, oldest: 5),
        _todo('APPROVED_LATE', 4, cdf: 6050000, usd: 42000, oldest: 38),
        if (salaries) _todo('SALARIES_DUE', 12, usd: 154700, ids: null),
        _todo('RECURRING_DUE', 2, usd: 45000, oldest: 6),
        _todo('MISC_OVER_15', 5, cdf: 96500000),
        _todo('CODE_INCONNU', 1, cdf: 100),
        _todo('UNUSUAL_AMOUNT', 1, usd: 90000),
      ],
  'benchmarks': {
    'declarationCount': 10,
    'authorizationCount': 16,
    'declarationSharePercent': 38,
    'visaedCount': 6,
    'requestToDecisionDays': 1.0,
    'approvalToPaymentDays': 0.8,
    'salaries': salaries
        ? [
            {'currency': 'CDF', 'sharePercent': 0},
            {'currency': 'USD', 'sharePercent': 49},
          ]
        : null,
  },
};

ExpenseOverview overviewOf(Map<String, dynamic> json) =>
    ExpenseOverviewWire.overview(json);

/// Une école qui n'a encore rien dépensé.
Map<String, dynamic> emptyOverviewJson() {
  final json = overviewJson(todo: const []);
  for (final block
      in (json['currencies'] as List).cast<Map<String, dynamic>>()) {
    block['disbursed'] = _tally(0, 0);
    block['families'] = <Object>[];
    block['sources'] = <Object>[];
    for (final b in (block['series'] as List).cast<Map<String, dynamic>>()) {
      b['disbursed'] = 0;
      b['committed'] = 0;
      b['previousYear'] = null;
    }
  }
  json['toDate'] = {
    for (final key in ['toPay', 'pending', 'toVisa', 'flagged'])
      key: _waiting(0, 0, 0),
  };
  return json;
}
