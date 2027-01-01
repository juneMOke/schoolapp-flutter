/// Le fil du serveur, comme le contrat le décrit : les tests passent par la
/// vraie lecture.
typedef Wire = Map<String, dynamic>;

const saleId = '11111111-1111-4111-8111-111111111111';
const otherSaleId = '22222222-2222-4222-8222-222222222222';
const cancelledSaleId = '33333333-3333-4333-8333-333333333333';
const poloId = '44444444-4444-4444-8444-444444444444';

Wire usd(int cents) => {'amountInCents': cents, 'currency': 'USD'};
Wire cdf(int cents) => {'amountInCents': cents, 'currency': 'CDF'};

String _day(DateTime d) => d.toIso8601String().substring(0, 10);

Wire dashboardWire({bool empty = false, String period = 'MONTH'}) => {
  'situationAt': '2026-09-05T13:20:00Z',
  'period': period,
  'from': '2026-09-01',
  'to': '2026-09-05',
  'comparedFrom': period == 'YEAR' ? null : '2026-08-01',
  'comparedTo': period == 'YEAR' ? null : '2026-08-05',
  'tiles': {
    'revenue': empty ? <Wire>[] : [usd(184200), cdf(126500000)],
    'saleCount': empty ? 0 : 74,
    'articleCount': empty ? 0 : 212,
    'studentCount': empty ? 0 : 68,
    'toDeliver': {'articleCount': empty ? 0 : 12, 'saleCount': empty ? 0 : 7},
    'stockAlerts': {'outOfStock': empty ? 0 : 3, 'low': empty ? 0 : 5},
  },
  'todo': {
    'overdueDeliveries': empty ? 0 : 4,
    'outOfStock': {
      'count': empty ? 0 : 3,
      'items': empty
          ? <Wire>[]
          : [
              {'label': 'Polo Lacoste', 'size': 'AGE_6'},
              {'label': 'Pull', 'size': 'M'},
              {'label': 'Journal de classe', 'size': null},
            ],
    },
    'cancelledSales': {
      'count': empty ? 0 : 2,
      'reasonCodes': empty ? <String>[] : ['WRONG_ARTICLE', 'DUPLICATE'],
    },
    'inventoryGaps': empty ? 0 : 1,
    'anomalies': empty ? 0 : 2,
  },
  'rhythm': empty
      ? <Wire>[]
      : [
          for (final (currency, unit) in [('USD', 100), ('CDF', 100000)])
            {
              'currency': currency,
              'totalInCents': 1500 * unit,
              'previousInCents': 1200 * unit,
              'granularity': 'DAY',
              'buckets': [
                for (var i = 0; i < 5; i++)
                  {
                    'from': _day(DateTime.utc(2026, 9, 1 + i)),
                    'to': _day(DateTime.utc(2026, 9, 1 + i)),
                    'amountInCents': (i + 1) * 100 * unit,
                    'cancelledInCents': i == 3 ? 50 * unit : 0,
                  },
              ],
            },
        ],
  'families': empty
      ? <Wire>[]
      : [
          {'family': 'UNIFORME', 'quantity': 120},
          {'family': 'FOURNITURES', 'quantity': 60},
          {'family': 'ACTES', 'quantity': 32},
        ],
  'topArticles': empty
      ? <Wire>[]
      : [
          {
            'articleId': poloId,
            'label': 'Polo Lacoste',
            'family': 'UNIFORME',
            'quantity': 80,
          },
          {
            'articleId': otherSaleId,
            'label': 'Journal de classe',
            'family': 'FOURNITURES',
            'quantity': 60,
          },
        ],
  'sizes': empty
      ? <Wire>[]
      : [
          {'size': 'AGE_6', 'quantity': 22},
          {'size': 'AGE_8', 'quantity': 31},
          {'size': 'M', 'quantity': 9},
        ],
};

Wire _item(String label, String? size, int quantity, int remaining) => {
  'label': label,
  'size': size,
  'quantity': quantity,
  'remaining': remaining,
};

Wire journalWire({bool empty = false, bool byStudent = false}) => {
  'situationAt': '2026-09-05T13:20:00Z',
  'from': '2026-09-01',
  'to': '2026-09-05',
  'page': 0,
  'size': 25,
  'totalElements': empty ? 0 : 3,
  'counts': {
    'all': empty ? 0 : 3,
    'delivered': empty ? 0 : 1,
    'toDeliver': empty ? 0 : 1,
    'cancelled': empty ? 0 : 1,
  },
  'collected': empty ? <Wire>[] : [usd(5700), cdf(4200000)],
  'items': empty
      ? <Wire>[]
      : byStudent
      ? [
          {
            'studentId': 'e1',
            'fullName': 'MOKE Junior',
            'classLabel': '7ème CTEB A',
            'lastSaleId': saleId,
            'lines': [_item('Polo Lacoste', 'AGE_6', 2, 1)],
          },
        ]
      : [
          {
            'saleId': saleId,
            'soldAt': '2026-09-05T09:12:00Z',
            'receiptNumber': 'RV-2026-000074',
            'status': 'TO_DELIVER',
            'payerName': 'KABEYA Marie',
            'students': [
              {'id': 'e1', 'fullName': 'MOKE Junior'},
            ],
            'lines': [
              _item('Polo Lacoste', 'AGE_6', 2, 1),
              _item('Journal de classe', null, 1, 0),
            ],
            'collected': [usd(3500)],
          },
          {
            'saleId': otherSaleId,
            'soldAt': '2026-09-04T09:12:00Z',
            'receiptNumber': 'RV-2026-000073',
            'status': 'DELIVERED',
            'payerName': null,
            'students': <Wire>[],
            'lines': [_item('Livre de lecture', null, 1, 0)],
            'collected': [usd(2200), cdf(4200000)],
            'changeGiven': [cdf(50000)],
          },
          {
            'saleId': cancelledSaleId,
            'soldAt': '2026-09-03T09:12:00Z',
            'receiptNumber': 'RV-2026-000070',
            'status': 'CANCELLED',
            'payerName': 'ILUNGA Paul',
            'students': <Wire>[],
            'lines': [_item('Pull', 'M', 1, 0)],
            'collected': [usd(2500)],
          },
        ],
};

Wire saleWire({
  bool cancellable = true,
  String? refusal,
  int remaining = 1,
  bool cancelled = false,
}) => {
  'saleId': saleId,
  'soldAt': '2026-09-05T09:12:00Z',
  'receiptNumber': 'RV-2026-000074',
  'receiptDocumentId': null,
  'payerName': 'KABEYA Marie',
  'payerPhoneNumber': '+243810000001',
  'cashierName': 'MBUYI Anne',
  'students': [
    {'id': 'e1', 'fullName': 'MOKE Junior', 'classLabel': '7ème CTEB A'},
  ],
  'lines': [
    {
      'id': 'L1',
      'articleId': poloId,
      'label': 'Polo Lacoste',
      'family': 'UNIFORME',
      'size': 'AGE_6',
      'quantity': 2,
      'remaining': remaining,
      'studentId': 'e1',
      'unitPriceInCents': 1500,
      'lineTotalInCents': 3000,
      'currency': 'USD',
      'deliverable': remaining > 0,
      'deliveries': [
        {'deliveredAt': '2026-09-05T09:12:00Z', 'quantity': 1},
      ],
    },
    {
      'id': 'L2',
      'articleId': otherSaleId,
      'label': 'Journal de classe',
      'family': 'FOURNITURES',
      'size': null,
      'quantity': 1,
      'remaining': 0,
      'studentId': null,
      'unitPriceInCents': 500,
      'lineTotalInCents': 500,
      'currency': 'USD',
      'deliverable': false,
      'deliveries': <Wire>[],
    },
  ],
  'collected': [cdf(9800000)],
  'tenders': [
    {...cdf(9800000), 'pivotCurrency': 'USD', 'rate': '2800'},
  ],
  'cancellation': cancelled ? cancellationWire() : null,
  'cancellable': cancellable,
  'cancelRefusal': refusal,
};

Wire cancellationWire() => {
  'cancelledAt': '2026-09-05T10:00:00Z',
  'cancelledByName': 'MOKE Junior',
  'reasonCode': 'WRONG_ARTICLE',
  'note': null,
  'stockLevels': [
    {
      'productId': 'P',
      'size': 'AGE_6',
      'onHand': 9,
      'reserved': 0,
      'opened': true,
      'version': 7,
    },
  ],
};
