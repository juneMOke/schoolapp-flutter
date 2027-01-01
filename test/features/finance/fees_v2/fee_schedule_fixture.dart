import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';

/// Les données de démonstration de la maquette : Complexe scolaire Eteelo,
/// 2026-2027, primaire de six classes, quatre frais par classe.
final demoYear = AcademicYear(
  id: 'ay-1',
  name: '2026-2027',
  startDate: DateTime(2026, 8, 31),
  endDate: DateTime(2027, 7, 2),
  current: true,
);

SchoolLevel _level(String id, String name, int order) => SchoolLevel(
  id: id,
  name: name,
  code: id.toUpperCase(),
  displayOrder: order,
  splitIntoClassrooms: false,
);

final demoCycles = [
  SchoolLevelGroupBundle(
    group: const SchoolLevelGroup(
      id: 'mat',
      name: 'Maternelle',
      code: 'MAT',
      displayOrder: 0,
    ),
    levels: [_level('m1', '1ère maternelle', 0)],
  ),
  SchoolLevelGroupBundle(
    group: const SchoolLevelGroup(
      id: 'pri',
      name: 'Primaire',
      code: 'PRI',
      displayOrder: 1,
    ),
    levels: [
      for (var i = 1; i <= 6; i++)
        _level('p$i', '${i == 1 ? '1ère' : '$ième'} primaire', i),
    ],
  ),
];

const _primary = ['p1', 'p2', 'p3', 'p4', 'p5', 'p6'];

FeeItem _item(
  String id,
  String name,
  String code,
  String currency,
  int order,
  List<(DateTime, int)> schedule, {
  List<String> levels = _primary,
}) => FeeItem(
  id: id,
  name: name,
  feeCode: code,
  currency: currency,
  sortOrder: order,
  byLevel: {
    for (final level in levels)
      level: [
        for (final (i, s) in schedule.indexed)
          FeeInstallment(
            tariffId: '$id-$level-${i + 1}',
            rank: i + 1,
            dueDay: s.$1,
            amountInCents: s.$2,
          ),
      ],
  },
);

final demoItems = [
  _item('fi-ins', "Frais d'inscription", 'REGISTRATION', 'CDF', 0, [
    (DateTime(2026, 8, 20), 8500000),
  ]),
  _item('fi-sco', 'Frais de scolarité', 'TUITION', 'USD', 1, [
    (DateTime(2026, 9, 1), 8000),
    (DateTime(2027, 1, 15), 8000),
    (DateTime(2027, 4, 15), 8000),
  ]),
  _item('fi-fou', 'Fournitures scolaires', 'BOOKS', 'USD', 2, [
    (DateTime(2026, 9, 1), 4000),
  ]),
  _item('fi-act', 'Activités parascolaires', 'OTHER', 'USD', 3, [
    (DateTime(2026, 10, 1), 1000),
    (DateTime(2027, 2, 1), 1000),
  ]),
];

final demoData = FeeScheduleData(
  year: demoYear,
  cycles: demoCycles,
  items: demoItems,
  natures: const [
    FeeNature(code: 'REGISTRATION', label: "Frais d'inscription"),
    FeeNature(code: 'TUITION', label: 'Frais de scolarité'),
    FeeNature(code: 'BOOKS', label: 'Fournitures scolaires'),
    FeeNature(code: 'OTHER', label: 'Autres frais'),
  ],
);
