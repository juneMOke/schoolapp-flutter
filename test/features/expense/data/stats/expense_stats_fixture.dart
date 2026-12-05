/// Une réponse de `/expense-stats/dashboard` telle que le contrat la décrit
/// (`DEPENSES_TABLEAU_CONTRAT_BACK.md` §2), fabriquée en `Map` comme Dio la
/// rend.
Map<String, dynamic> expenseStatsJson({
  Map<String, dynamic>? usd,
  Map<String, dynamic>? cdf,
  Map<String, dynamic>? backlog,
}) => {
  'context': {
    'schoolYear': '2026-2027',
    'period': 'month',
    'periodStart': '2026-12-01',
    'periodEnd': '2026-12-31',
    'generatedAt': '2026-12-22T14:03:11Z',
  },
  'academicYearId': 'year-1',
  'zone': 'Africa/Kinshasa',
  'today': '2026-12-22',
  'granularity': 'day',
  'currencies': [
    cdf ?? expenseBlockJson('CDF'),
    usd ?? expenseBlockJson('USD'),
  ],
  'backlog':
      backlog ??
      {
        'currencies': [
          {'currency': 'CDF', 'amount': 0, 'count': 0},
          {'currency': 'USD', 'amount': 26450, 'count': 3},
        ],
        'oldest': {
          'expenseId': 'exp-1',
          'expenseNumber': 'DEP-000123',
          'expenseDate': '2026-10-14',
          'amount': 12000,
          'currency': 'USD',
        },
      },
  'visa': {'toVisa': 2, 'flagged': 1},
};

Map<String, dynamic> _tally(int amount, int count) => {
  'amount': amount,
  'count': count,
};

Map<String, dynamic> expenseBlockJson(
  String currency, {
  int disbursed = 0,
  int committed = 0,
  int pending = 0,
  int transfers = 0,
  List<Map<String, dynamic>> byType = const [],
  int miscPercent = 0,
  Map<String, dynamic>? trend,
}) => {
  'currency': currency,
  'disbursed': _tally(disbursed, disbursed == 0 ? 0 : 1),
  'committed': _tally(committed, committed == 0 ? 0 : 1),
  'total': _tally(
    disbursed + committed,
    (disbursed == 0 ? 0 : 1) + (committed == 0 ? 0 : 1),
  ),
  'pending': _tally(pending, pending == 0 ? 0 : 1),
  'ofWhichStaffAdvances': _tally(0, 0),
  'transfers': _tally(transfers, transfers == 0 ? 0 : 1),
  'averageAmount': 0,
  'trend':
      trend ??
      {
        'percent': null,
        'unavailableReason': 'PREVIOUS_PERIOD_EMPTY',
        'current': {'from': '2026-12-01', 'to': '2026-12-22', 'amount': 0},
        'previous': {'from': '2026-11-01', 'to': '2026-11-22', 'amount': 0},
      },
  'series': [
    {'key': '2026-12-21', 'disbursed': 0, 'committed': 0, 'current': false},
    {
      'key': '2026-12-22',
      'disbursed': disbursed,
      'committed': committed,
      'current': true,
    },
  ],
  'byType': byType,
  'miscShare': {'amount': 0, 'count': 0, 'sharePercent': miscPercent},
};
