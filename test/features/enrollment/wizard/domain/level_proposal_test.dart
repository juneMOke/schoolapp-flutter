import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/level_proposal.dart';

SchoolLevel _l(String id, int order) => SchoolLevel(
  id: id,
  name: id,
  code: id,
  displayOrder: order,
  splitIntoClassrooms: false,
);

void main() {
  // Volontairement dans le désordre : la règle trie elle-même.
  final structure = [
    LevelGroupOption(
      group: const SchoolLevelGroup(
        id: 'sec',
        name: 'Secondaire',
        code: 'S',
        displayOrder: 2,
      ),
      levels: [_l('s2', 2), _l('s1', 1)],
    ),
    LevelGroupOption(
      group: const SchoolLevelGroup(
        id: 'pri',
        name: 'Primaire',
        code: 'P',
        displayOrder: 1,
      ),
      levels: [_l('p6', 6), _l('p5', 5), _l('p1', 1)],
    ),
  ];

  LevelProposal? propose(String? level, bool? passed) =>
      LevelProposalResolver.propose(
        structure: structure,
        previousLevelId: level,
        validatedPreviousYear: passed,
      );

  test('année réussie : niveau suivant dans le cycle', () {
    expect(propose('p5', true)?.level.id, 'p6');
  });

  test('fin de cycle réussie : premier niveau du cycle suivant', () {
    final p = propose('p6', true)!;
    expect(p.level.id, 's1');
    expect(p.group.id, 'sec');
  });

  test('redoublement : même niveau', () {
    expect(propose('p5', false)?.level.id, 'p5');
  });

  test(
    'rien à proposer : sans niveau, inconnu, réussite non dite, dernier niveau',
    () {
      expect(propose(null, true), isNull);
      expect(propose('zz', true), isNull);
      expect(propose('p5', null), isNull);
      expect(propose('s2', true), isNull);
    },
  );
}
