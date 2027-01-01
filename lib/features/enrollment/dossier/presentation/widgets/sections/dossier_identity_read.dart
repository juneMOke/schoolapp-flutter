import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_cells.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 1 en lecture (D2) : nom, post-nom, prénom, naissance, sexe,
/// nationalité, matricule.
class DossierIdentityRead extends StatelessWidget {
  final DossierFacts facts;

  const DossierIdentityRead({super.key, required this.facts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final texts = DossierTexts(l10n);
    final student = facts.view.detail.student;
    final firstNameMissing = facts.view.gaps.contains(DossierGap.firstName);
    final birthMissing = facts.view.gaps.contains(DossierGap.birthDate);
    final placeMissing = facts.view.gaps.contains(DossierGap.birthPlace);
    final born = DateTime.tryParse(student.dateOfBirth.trim());
    final age = DossierTexts.ageOn(student.dateOfBirth, facts.today);
    final birth = birthMissing
        ? l10n.pdToComplete
        : born == null
        ? texts.orDash(student.dateOfBirth)
        : age == null
        ? l10n.pdLongDate(born)
        : l10n.pdBirthDateAge(l10n.pdLongDate(born), l10n.pdAgeYears(age));
    return DossierCellGrid(
      cells: [
        // R17 : nom et post-nom en capitales, le prénom à sa casse de
        // lecture (règle commune des noms), quelle que soit la saisie.
        DossierCell(
          l10n.pdFieldLastName,
          texts.orDash(PersonNameFormat.family(lastName: student.lastName)),
        ),
        DossierCell(
          l10n.pdFieldSurname,
          texts.orDash(PersonNameFormat.family(surname: student.surname)),
        ),
        DossierCell(
          l10n.pdFieldFirstName,
          firstNameMissing
              ? l10n.pdToComplete
              : texts.orDash(PersonNameFormat.given(student.firstName)),
          missing: firstNameMissing,
        ),
        DossierCell(l10n.pdFieldBirthDate, birth, missing: birthMissing),
        DossierCell(
          l10n.pdFieldBirthPlace,
          placeMissing ? l10n.pdToComplete : texts.orDash(student.birthPlace),
          missing: placeMissing,
        ),
        DossierCell(l10n.pdFieldSex, _sex(l10n, student)),
        DossierCell(l10n.pdFieldNationality, texts.orDash(student.nationality)),
        DossierCell(
          l10n.pdFieldMatricule,
          texts.orDash(facts.view.detail.displayMatricule),
        ),
      ],
    );
  }

  String _sex(AppLocalizations l10n, LocalStudent student) {
    if (student.genderUnset) return l10n.pdEmpty;
    return switch (student.gender) {
      OfflineGender.male => l10n.pdSexBoy,
      OfflineGender.female => l10n.pdSexGirl,
      OfflineGender.other => l10n.pdEmpty,
    };
  }
}

/// Section 2 en lecture (D3) ; sans commune ni quartier, le pointillé
/// « Ajouter la commune et le quartier » (I4).
class DossierAddressRead extends StatelessWidget {
  final DossierFacts facts;
  final VoidCallback? onEdit;

  const DossierAddressRead({super.key, required this.facts, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final texts = DossierTexts(l10n);
    final s = facts.view.detail.student;
    String shown(String? v) =>
        AddressUnknown.matches(v) ? l10n.pdEmpty : texts.orDash(v);
    if (facts.view.gaps.contains(DossierGap.address)) {
      final city = (s.city ?? '').trim();
      return DossierDashedEmpty(
        icon: Icons.location_on_outlined,
        title: l10n.pdEmptyAddress,
        hint: city.isEmpty || AddressUnknown.matches(city)
            ? null
            : l10n.pdEmptyAddressCity(city),
        tone: DossierSection.address.tone,
        onTap: onEdit,
      );
    }
    return DossierCellGrid(
      cells: [
        DossierCell(l10n.pdFieldCity, shown(s.city)),
        DossierCell(l10n.pdFieldDistrict, shown(s.district)),
        DossierCell(l10n.pdFieldMunicipality, shown(s.municipality)),
        DossierCell(l10n.pdFieldNeighborhood, shown(s.neighborhood)),
        if ((s.address ?? '').trim().isNotEmpty)
          DossierCell(l10n.pdFieldAddressLine, s.address!.trim()),
      ],
    );
  }
}
