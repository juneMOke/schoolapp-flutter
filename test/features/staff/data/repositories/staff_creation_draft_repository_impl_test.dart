import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_creation_draft_repository_impl.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_diploma.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';
import '../../staff_builders.dart' show completeDraft;

void main() {
  late Database db;
  late CurrentUserContext user;
  late StaffCreationDraftRepositoryImpl repo;

  setUp(() async {
    db = await openFullOfflineDb();
    user = CurrentUserContext()..set('u-1', schoolId: 'school-1');
    repo = StaffCreationDraftRepositoryImpl(db: db, currentUser: user);
  });
  tearDown(() async => db.close());

  Future<StaffCreationDraft?> load() async =>
      (await repo.load()).fold((f) => fail('$f'), (d) => d);

  final draft = StaffCreationDraft(
    step: 2,
    member: completeDraft().copyWith(
      birthDate: () => '1990-01-02',
      grade: 'L2',
      branches: ['Physique', 'Chimie'],
      // Un diplôme à moitié rempli : gardé tel quel, sans rien juger.
      diplomas: const [StaffDiploma(level: 'Licence', title: '')],
    ),
    contract: const StaffContractDraft(
      kind: StaffContractKind.vacataire,
      payMode: StaffPayMode.hourly,
      effectiveFrom: '2026-12-26',
      endsOn: '2027-07-02',
      amount: '12,5',
      currency: 'CDF',
    ),
  );

  test('gardé puis relu à l\'identique, contrat compris', () async {
    expect(await load(), isNull);
    await repo.save(draft);
    expect(await load(), draft);
  });

  test('un seul par compte : le dernier remplace, l\'abandon efface', () async {
    await repo.save(draft);
    final later = StaffCreationDraft(member: completeDraft());
    await repo.save(later);
    expect(await load(), later);
    expect(await db.query('staff_member_drafts'), hasLength(1));
    await repo.clear();
    expect(await load(), isNull);
  });

  test('jamais montré à un autre compte ni dans une autre école', () async {
    await repo.save(draft);
    user.set('u-2', schoolId: 'school-1');
    expect(await load(), isNull);
    await repo.clear();
    user.set('u-1', schoolId: 'school-2');
    expect(await load(), isNull);
    user.set('u-1', schoolId: 'school-1');
    expect(await load(), draft);
  });

  test('un brouillon abîmé se lit comme absent', () async {
    await repo.save(draft);
    await db.update('staff_member_drafts', {'payload': '{"step":1}'});
    expect(await load(), isNull);
  });
}
