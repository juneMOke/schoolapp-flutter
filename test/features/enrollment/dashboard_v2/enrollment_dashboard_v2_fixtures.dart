/// Fixtures du tableau de bord v2, recopiées de la forme du contrat
/// (`INSCRIPTIONS_TDB_V2_CONTRAT_BACK.md`). Les nombres se tiennent : les
/// classes et les non-affectés font l'école (A2), et la réinscription est
/// équilibrée (A8). Chaque appel rend une copie neuve, modifiable.
library;

Map<String, dynamic> rowCounts(
  int girls,
  int boys,
  int newStudents,
  int incomplete,
  int withoutGuardian,
  int? arrears,
) => {
  'girls': girls,
  'boys': boys,
  'total': girls + boys,
  'newStudents': newStudents,
  'formerStudents': girls + boys - newStudents,
  'incomplete': incomplete,
  'withoutGuardian': withoutGuardian,
  'arrears': arrears,
};

Map<String, dynamic> overviewJson({bool arrearsAvailable = true}) {
  int? a(int v) => arrearsAvailable ? v : null;
  return {
    'situationAt': '2026-09-05T14:12:09Z',
    'academicYear': {
      'id': 'ay-26',
      'name': '2026-2027',
      'startDate': '2026-09-01',
    },
    'formerStudentSource': 'REENROLLMENT_MODULE',
    'arrearsAvailable': arrearsAvailable,
    'headcount': {
      'total': 203,
      'addedToday': 4,
      'addedThisWeek': 12,
      'girls': 98,
      'boys': 105,
      'otherGender': 0,
      'girlsPercent': 48,
      'newStudents': 65,
      'formerStudents': 138,
      'newPercent': 32,
      'completeDossiers': 178,
      'incompleteDossiers': 25,
      'completePercent': 88,
      'deactivated': 3,
    },
    'toProcess': {
      'withoutGuardian': 15,
      'incompleteDossiers': 25,
      'missing': [
        {'code': 'GUARDIAN', 'count': 15},
        {'code': 'ADDRESS', 'count': 12},
        {'code': 'PREVIOUS_YEAR', 'count': 6},
        {'code': 'FIRST_NAME', 'count': 2},
      ],
      'deactivated': 3,
      'reenrollment': {
        'previousAcademicYearName': '2025-2026',
        'pending': 30,
        'notReenrolled': 0,
        'deadline': '2026-09-15',
        'daysToDeadline': 10,
        'deadlinePassed': false,
      },
      'arrears': arrearsAvailable
          ? {
              'students': 7,
              'totalsByCurrency': [
                {'amountInCents': 588000, 'currency': 'USD'},
                {'amountInCents': 125000000, 'currency': 'CDF'},
              ],
            }
          : null,
    },
    'classes': {
      'cycles': [
        {
          'cycleId': 'c-mat',
          'code': 'MATERNELLE',
          'label': 'Maternelle',
          'classCount': 1,
          'percentOfSchool': 19,
          'totals': rowCounts(20, 18, 30, 4, 2, a(1)),
          'classes': [
            {
              'classroomId': 'k-1m',
              'name': '1ère M',
              'levelId': 'l-1m',
              'levelLabel': '1ère maternelle',
              'counts': rowCounts(20, 18, 30, 4, 2, a(1)),
            },
          ],
        },
        {
          'cycleId': 'c-pri',
          'code': 'PRIMAIRE',
          'label': 'Primaire',
          'classCount': 2,
          'percentOfSchool': 79,
          'totals': rowCounts(75, 85, 30, 16, 8, a(6)),
          'classes': [
            {
              'classroomId': 'k-1a',
              'name': '1ère A',
              'levelId': 'l-1p',
              'levelLabel': '1ère primaire',
              'counts': rowCounts(35, 49, 20, 10, 5, a(4)),
            },
            {
              'classroomId': 'k-2a',
              'name': '2ème A',
              'levelId': 'l-2p',
              'levelLabel': '2ème primaire',
              'counts': rowCounts(40, 36, 10, 6, 3, a(2)),
            },
          ],
        },
      ],
      'unassigned': {'counts': rowCounts(3, 2, 5, 5, 5, a(0))},
      'school': rowCounts(98, 105, 65, 25, 15, a(7)),
    },
  };
}

/// La semaine de la maquette : du lundi 31 au samedi 5, 57 inscriptions.
Map<String, dynamic> rhythmWeekJson() {
  const days = [
    '2026-08-31',
    '2026-09-01',
    '2026-09-02',
    '2026-09-03',
    '2026-09-04',
    '2026-09-05',
  ];
  const added = [11, 4, 6, 8, 15, 13];
  var headcount = 411;
  return {
    'situationAt': '2026-09-05T14:12:09Z',
    'period': 'week',
    'from': '2026-08-31',
    'to': '2026-09-05',
    'granularity': 'DAY',
    'buckets': [
      for (var i = 0; i < days.length; i++)
        {
          'key': days[i],
          'start': days[i],
          'end': days[i],
          'newStudents': added[i],
          'formerStudents': 0,
          'headcountAtEnd': headcount += added[i],
          'current': i == days.length - 1,
        },
    ],
    'before': null,
    'after': null,
    'unknownHour': null,
    'totals': {'enrolled': 57, 'newStudents': 57, 'formerStudents': 0},
    'latest': [
      {
        'enrollmentId': 'e-2',
        'studentId': 's-2',
        'lastName': 'MBUYI',
        'surname': 'KABEYA',
        'firstName': 'Grâce',
        'classroomName': '1ère A',
        'levelLabel': '1ère primaire',
        'kind': 'NEW',
        'gender': 'FEMALE',
        'enrollmentDate': '2026-09-05',
        'recordedAt': '2026-09-05T13:40:00Z',
      },
      {
        'enrollmentId': 'e-1',
        'studentId': 's-1',
        'lastName': 'ILUNGA',
        'surname': null,
        'firstName': 'Patrick',
        'classroomName': null,
        'levelLabel': null,
        'kind': 'FORMER',
        'gender': 'MALE',
        'enrollmentDate': '2026-09-04',
        'recordedAt': null,
      },
    ],
    'studentsQuery': {
      'period': 'custom',
      'from': '2026-08-31',
      'to': '2026-09-05',
    },
  };
}

Map<String, dynamic> reCounts(
  int expected,
  int reenrolled,
  int pending,
  int notReenrolled,
  int adjourned,
) => {
  'expected': expected,
  'reenrolled': reenrolled,
  'pending': pending,
  'notReenrolled': notReenrolled,
  'adjourned': adjourned,
};

Map<String, dynamic> reenrollmentJson() => {
  'situationAt': '2026-09-05T14:12:09Z',
  'previousAcademicYear': {'id': 'ay-25', 'name': '2025-2026'},
  'deadline': '2026-09-15',
  'daysToDeadline': 10,
  'deadlinePassed': false,
  'counts': reCounts(160, 120, 30, 0, 10),
  'ratePercent': 75,
  'classes': [
    {
      'previousClassroomId': 'k-1a-25',
      'previousClassroomName': '1ère A',
      'previousLevelLabel': '1ère primaire',
      'targetLevelLabel': '2ème primaire',
      'counts': reCounts(90, 70, 15, 0, 5),
      'ratePercent': 78,
    },
    {
      'previousClassroomId': 'k-2a-25',
      'previousClassroomName': '2ème A',
      'previousLevelLabel': '2ème primaire',
      'targetLevelLabel': null,
      'counts': reCounts(70, 50, 15, 0, 5),
      'ratePercent': 71,
    },
  ],
  'unassigned': null,
};

Map<String, dynamic> pendingJson() => {
  'situationAt': '2026-09-05T14:12:09Z',
  'previousAcademicYearId': 'ay-25',
  'previousAcademicYearName': '2025-2026',
  'deadline': '2026-09-15',
  'counts': {'pending': 30, 'notReenrolled': 0, 'adjourned': 10},
  'content': [
    {
      'studentId': 's-9',
      'previousEnrollmentId': 'pe-9',
      'matriculationNumber': 'M-009',
      'lastName': 'KASONGO',
      'surname': 'MWAMBA',
      'firstName': 'Ruth',
      'gender': 'FEMALE',
      'previousClassroomId': 'k-1a-25',
      'previousClassroomName': '1ère A',
      'previousLevelLabel': '1ère primaire',
      'previousCycleLabel': 'Primaire',
      'status': 'PENDING',
      'guardian': {
        'parentId': 'p-9',
        'lastName': 'KASONGO',
        'surname': null,
        'firstName': 'Jean',
        'phone': '+243810000009',
      },
      'targetLevelLabel': '2ème primaire',
      'arrears': [
        {'amountInCents': 4500, 'currency': 'USD'},
      ],
    },
  ],
  'page': 0,
  'size': 10,
  'totalElements': 1,
  'totalPages': 1,
};
