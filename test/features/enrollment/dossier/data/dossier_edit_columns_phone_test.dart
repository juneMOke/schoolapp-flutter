import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_edit_columns.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// R-D3 aligné sur le formulaire (P3) : un ancien numéro incomplet, inchangé,
/// ne bloque plus l'enregistrement des tuteurs.
DossierEdit _edit(String phone) => DossierEdit(
  enrollmentId: 'e1',
  sections: const {DossierSection.guardians},
  identity: const AssistantIdentity(),
  address: const AssistantAddress(),
  previousYear: const AssistantPreviousYear(),
  guardians: [
    ConfirmParentDraft(
      id: 'p-old',
      firstName: 'Joseph',
      lastName: 'Ilunga',
      phoneNumber: phone,
    ),
  ],
);

const _stored = [
  LocalParent(
    id: 'p-old',
    firstName: 'Joseph',
    lastName: 'Ilunga',
    phoneNumber: '+24381234',
  ),
];

void main() {
  test('un numéro hérité inchangé passe, même incomplet', () {
    expect(
      DossierEditColumns.guardianPhoneIssue(
        _edit('+24381234'),
        stored: _stored,
      ),
      isNull,
    );
  });

  test('un numéro retouché et incomplet reste refusé', () {
    expect(
      DossierEditColumns.guardianPhoneIssue(_edit('+2438123'), stored: _stored),
      isNotNull,
    );
  });

  test('sans la fiche enregistrée, la règle reste stricte', () {
    expect(
      DossierEditColumns.guardianPhoneIssue(_edit('+24381234')),
      isNotNull,
    );
  });
}
