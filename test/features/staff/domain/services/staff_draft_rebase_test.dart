import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_rebase.dart';

import '../../staff_builders.dart';

/// Une saisie reportée sur une fiche qu'un autre poste a corrigée entre-temps.
void main() {
  final opening = completeDraft().copyWith(branches: const ['Physique']);

  test('rien changé ici : la fiche fraîche, telle quelle', () {
    final fresh = opening.copyWith(phone: '+243990000001', email: 'a@b.cd');
    expect(
      StaffDraftRebase.onto(fresh, opening: opening, mine: opening),
      fresh,
    );
  });

  test('chaque champ changé ici l emporte, les autres suivent la fiche', () {
    final result = StaffDraftRebase.onto(
      opening.copyWith(phone: '+243990000001', firstName: 'Autre'),
      opening: opening,
      mine: opening.copyWith(firstName: 'Paul', birthDate: () => '1990-01-01'),
    );
    expect(result.firstName, 'Paul');
    expect(result.birthDate, '1990-01-01');
    expect(result.phone, '+243990000001');
    expect(result.branches, const ['Physique']);
  });

  test('l adresse va d un bloc', () {
    final result = StaffDraftRebase.onto(
      opening.copyWith(district: 'Tshangu', municipality: 'Ndjili'),
      opening: opening,
      mine: opening.copyWith(neighborhood: 'Yolo'),
    );
    expect(
      (result.district, result.municipality, result.neighborhood),
      (opening.district, opening.municipality, 'Yolo'),
    );
  });

  test('la fonction suit sa catégorie, les matières l enseignant', () {
    final result = StaffDraftRebase.onto(
      opening.copyWith(
        category: () => StaffCategory.support,
        jobTitle: 'Huissier',
      ),
      opening: opening,
      mine: opening.copyWith(branches: const ['Physique', 'Chimie']),
    );
    expect(result.category, StaffCategory.support);
    expect(result.jobTitle, 'Huissier');
    expect(result.branches, isEmpty);
  });
}
