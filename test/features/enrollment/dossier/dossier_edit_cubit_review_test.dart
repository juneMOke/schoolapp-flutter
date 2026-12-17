import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_rules.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

import 'dossier_edit_harness.dart';
import 'dossier_fixtures.dart';
import 'dossier_review_fixtures.dart';

/// Un dépôt dont l'enregistrement attend [gate].
class _GatedRepository extends RecordingDossierRepository {
  final release = Completer<void>();

  _GatedRepository(super.view);

  @override
  Future<Either<Failure, Unit>> save(DossierEdit edit) async {
    saves.add(edit);
    await release.future;
    return const Right(unit);
  }
}

const _joseph = ConfirmParentDraft(
  id: 'p-joseph',
  firstName: 'Joseph',
  lastName: 'Ilunga',
  surname: 'Nsimba',
  phoneNumber: '+243823594368',
  relationshipType: 'MOTHER',
  primaryGuardian: true,
);

/// Benoît sans lieu de naissance : une identité incomplète, non touchée.
DossierView _incompleteIdentity() {
  final s = benoit().detail.student;
  return reshaped(
    benoit(),
    student: LocalStudent(
      id: s.id,
      firstName: s.firstName,
      lastName: s.lastName,
      surname: s.surname,
      gender: s.gender,
      dateOfBirth: s.dateOfBirth,
      nationality: s.nationality,
      matriculationNumber: s.matriculationNumber,
    ),
  );
}

void main() {
  late RecordingDossierRepository repo;
  late DossierEditCubit cubit;

  DossierEditCubit start(DossierView view, {RecordingDossierRepository? r}) {
    repo = r ?? RecordingDossierRepository(view);
    cubit = DossierEditCubit(repo)..viewChanged(view);
    addTearDown(cubit.close);
    addTearDown(repo.dispose);
    return cubit;
  }

  test('P5 « Modifier le dossier » : une identité incomplète non touchée '
      'ne bloque pas l’adresse modifiée', () async {
    start(_incompleteIdentity());
    cubit
      ..openAll()
      ..updateAddress(cubit.state.address.copyWith(neighborhood: 'Righini'));
    await cubit.saveAll();
    expect(cubit.state.error, isNull);
    expect(repo.saves.single.sections, {DossierSection.address});
  });

  test('P7 « Enregistrer » sans changement : fermé en silence', () async {
    start(benoit());
    cubit.open(DossierSection.identity);
    await cubit.save(DossierSection.identity);
    expect(repo.saves, isEmpty);
    expect(cubit.state.open, isEmpty);
    expect(cubit.state.savedTick, 0);
    expect(cubit.state.status, DossierSaveStatus.idle);
  });

  test('P8 moyenne hors bornes puis « première école » : enregistré', () async {
    start(benoit());
    cubit
      ..open(DossierSection.schooling)
      ..updatePreviousYear(
        const AssistantPreviousYear(
          schooling: PreviousSchooling.elsewhere,
          schoolName: 'C.S. La Grâce',
          rate: 140,
        ),
      )
      ..updatePreviousYear(
        const AssistantPreviousYear(
          schooling: PreviousSchooling.firstSchool,
          rate: 140,
        ),
      );
    await cubit.save(DossierSection.schooling);
    expect(cubit.state.error, isNull);
    expect(cubit.state.open, isEmpty);
  });

  test('P9 annuler pendant l’enregistrement est sans effet ; la base '
      'reprend la saisie ENVOYÉE', () async {
    final gated = _GatedRepository(benoit());
    start(benoit(), r: gated);
    cubit
      ..open(DossierSection.identity)
      ..updateIdentity(cubit.state.identity.copyWith(birthPlace: 'Likasi'));
    final saving = cubit.save(DossierSection.identity);
    expect(cubit.state.saving, isTrue);
    cubit
      ..cancel(DossierSection.identity)
      ..cancelAll()
      ..updateIdentity(cubit.state.identity.copyWith(birthPlace: 'Kolwezi'));
    expect(cubit.state.open, [DossierSection.identity]);
    gated.release.complete();
    await saving;
    cubit.open(DossierSection.identity);
    expect(cubit.state.identity.birthPlace, 'Likasi');
    expect(cubit.state.hasChanges, isFalse);
  });

  group('P2 tuteurs', () {
    test('la saisie est relue à l’enregistrement, même « non modifiée » '
        'pour l’étape (scénario A)', () async {
      start(benoit());
      cubit
        ..open(DossierSection.guardians)
        // Le rattachement a remis une copie avec le nom retouché…
        ..guardiansSubmitted([_joseph.copyWithName('Josèphe')])
        // … puis le nom est revenu : l'étape se dit non modifiée.
        ..guardiansReported(valid: true, dirty: false);
      final shown = [
        _joseph,
        const ConfirmParentDraft(id: 'p-c', lastName: 'Moke', firstName: 'C'),
      ];
      DossierGuardiansReport pull() =>
          DossierGuardiansReport(dirty: true, drafts: shown);
      cubit.bindGuardians(pull);
      await cubit.save(DossierSection.guardians);
      expect(repo.saves.single.guardians, shown);
    });

    test('jamais de tuteurs vides : une étape non touchée ne part pas, même '
        'après une copie remise (scénario B)', () async {
      start(benoit());
      cubit
        ..open(DossierSection.guardians)
        ..guardiansSubmitted(const []);
      DossierGuardiansReport pull() => const DossierGuardiansReport();
      cubit.bindGuardians(pull);
      await cubit.save(DossierSection.guardians);
      expect(repo.saves, isEmpty);
      expect(cubit.state.open, isEmpty);
    });

    test('unbind ne débranche que sa propre étape', () async {
      start(benoit());
      final shown = [_joseph];
      DossierGuardiansReport older() => const DossierGuardiansReport();
      DossierGuardiansReport newer() =>
          DossierGuardiansReport(dirty: true, drafts: shown);
      cubit
        ..bindGuardians(older)
        ..bindGuardians(newer)
        ..unbindGuardians(older)
        ..open(DossierSection.guardians);
      await cubit.save(DossierSection.guardians);
      expect(repo.saves.single.guardians, shown);
    });
  });

  test('P3 un numéro refusé par le dépôt : section Tuteurs, sans '
      '« Réessayer »', () {
    final error = DossierEditRules.errorOf(
      const ValidationFailure('Numéro de tuteur incomplet : +24381'),
      const [DossierSection.guardians],
      const DossierEditState(),
    );
    expect(error.section, DossierSection.guardians);
    expect(error.kind, DossierEditErrorKind.guardians);
  });
}

extension on ConfirmParentDraft {
  ConfirmParentDraft copyWithName(String firstName) => ConfirmParentDraft(
    id: this.id,
    firstName: firstName,
    lastName: lastName,
    surname: surname,
    phoneNumber: phoneNumber,
    relationshipType: relationshipType,
    primaryGuardian: primaryGuardian,
  );
}
