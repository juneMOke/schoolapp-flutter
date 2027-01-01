import 'package:flutter/foundation.dart' show listEquals;
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form_mapper.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';

/// Les règles pures de la modification : saisie de départ, « modifié »,
/// contrôles de l'assistant (A5), traduction des refus.
abstract final class DossierEditRules {
  /// « Modifier le dossier » ouvre cinq sections : les frais restent en
  /// lecture (R6, R10).
  static const List<DossierSection> allSections = [
    DossierSection.identity,
    DossierSection.address,
    DossierSection.schooling,
    DossierSection.guardians,
    DossierSection.attachments,
  ];

  /// Les sections qui s'écrivent par `DossierRepository.save` (les pièces
  /// partent d'elles-mêmes, dès l'ajout).
  static const Set<DossierSection> saved = {
    DossierSection.identity,
    DossierSection.address,
    DossierSection.schooling,
    DossierSection.guardians,
  };

  /// La saisie de départ, reprise du dossier comme dans l'assistant : une
  /// première scolarisation rangée devient « Première scolarisation », un
  /// ancien élève « Déjà chez nous ».
  static AssistantForm formOf(DossierView view) {
    final form = AssistantFormMapper.formOf(
      view.detail,
      fallbackYearId: view.detail.enrollment.academicYearId,
    );
    if (view.firstSchooling &&
        form.previousYear.schooling != PreviousSchooling.elsewhere) {
      return form.copyWith(
        previousYear: const AssistantPreviousYear(
          schooling: PreviousSchooling.firstSchool,
        ),
      );
    }
    return view.detail.enrollment.formerStudent
        ? AssistantFormMapper.asOurs(form)
        : form;
  }

  /// [base], dont les sections que [take] retient viennent de [from].
  static AssistantForm merge(
    AssistantForm base,
    AssistantForm from,
    bool Function(DossierSection) take,
  ) => base.copyWith(
    identity: take(DossierSection.identity) ? from.identity : null,
    address: take(DossierSection.address) ? from.address : null,
    previousYear: take(DossierSection.schooling) ? from.previousYear : null,
  );

  /// La section [s] diffère-t-elle de [base] ? Un champ vide vaut `null` :
  /// la cascade d'adresse écrit `''` là où le dossier relu a `null`.
  static bool differs(
    DossierSection s,
    DossierEditState state,
    AssistantForm base,
  ) => switch (s) {
    DossierSection.identity => !_same(
      _identityKey(state.identity),
      _identityKey(base.identity),
    ),
    DossierSection.address => !_same(
      _addressKey(state.address),
      _addressKey(base.address),
    ),
    DossierSection.schooling => state.previousYear != base.previousYear,
    DossierSection.guardians =>
      state.guardians.dirty || state.guardians.drafts != null,
    DossierSection.attachments || DossierSection.fees => false,
  };

  /// Le premier refus parmi [sections], dans l'ordre de l'écran (R6).
  static DossierEditError? firstIssue(
    Iterable<DossierSection> sections,
    DossierEditState state,
  ) {
    for (final s in DossierSection.values.where(sections.contains)) {
      final form = AssistantForm(
        identity: state.identity,
        previousYear: state.previousYear,
      );
      switch (s) {
        case DossierSection.identity:
          // A14 : seuls nom, post-nom et sexe bloquent ; l'état civil
          // manquant met le dossier « à compléter », sans refuser.
          final issues = [
            for (final issue in AssistantValidation.issuesOf(
              AssistantStep.identity,
              form,
            ))
              if (_blockingIdentity.contains(issue)) issue,
          ];
          if (issues.isNotEmpty) {
            return DossierEditError(
              section: s,
              kind: DossierEditErrorKind.missing,
              issues: issues,
            );
          }
        case DossierSection.schooling:
          // « Première scolarisation » vide les champs : la moyenne n'y
          // compte plus.
          if (state.previousYear.schooling.carriesDetails &&
              AssistantValidation.issuesOf(
                AssistantStep.previousYear,
                form,
              ).isNotEmpty) {
            return DossierEditError(
              section: s,
              kind: DossierEditErrorKind.rate,
            );
          }
        case DossierSection.guardians:
          if (!state.guardians.valid) {
            return DossierEditError(
              section: s,
              kind: DossierEditErrorKind.guardians,
            );
          }
        default:
          break;
      }
    }
    return null;
  }

  /// Un refus du dépôt, rangé sous la section qu'il concerne.
  static DossierEditError errorOf(
    Failure failure,
    List<DossierSection> sent,
    DossierEditState state,
  ) {
    final guardians =
        failure is DuplicateParentPhoneFailure ||
        failure is GuardianInputContradictionFailure ||
        failure is AmbiguousEmergencyContactFailure;
    if (guardians && sent.contains(DossierSection.guardians)) {
      return DossierEditError(
        section: DossierSection.guardians,
        kind: DossierEditErrorKind.guardians,
        failure: failure,
      );
    }
    if (failure is ValidationFailure &&
        sent.contains(DossierSection.identity)) {
      final issues = [
        for (final issue in AssistantValidation.issuesOf(
          AssistantStep.identity,
          AssistantForm(identity: state.identity),
        ))
          if (_blockingIdentity.contains(issue)) issue,
      ];
      if (issues.isNotEmpty) {
        return DossierEditError(
          section: DossierSection.identity,
          kind: DossierEditErrorKind.missing,
          issues: issues,
          failure: failure,
        );
      }
    }
    // Le numéro d'un tuteur refusé par le dépôt (R-D3) : à corriger dans la
    // section, rien à « Réessayer ».
    if (failure is ValidationFailure &&
        sent.contains(DossierSection.guardians)) {
      return DossierEditError(
        section: DossierSection.guardians,
        kind: DossierEditErrorKind.guardians,
        failure: failure,
      );
    }
    return DossierEditError(
      section: sent.first,
      kind: DossierEditErrorKind.failed,
      failure: failure,
    );
  }

  static bool _same(List<Object?> a, List<Object?> b) => listEquals(a, b);

  /// Ce qui refuse l'enregistrement de l'identité (R16, A14).
  static const _blockingIdentity = {
    AssistantIssue.lastName,
    AssistantIssue.surname,
    AssistantIssue.gender,
  };

  static List<Object?> _identityKey(AssistantIdentity i) => [
    i.lastName.trim(),
    i.surname.trim(),
    i.firstName.trim(),
    i.dateOfBirth,
    i.birthPlace.trim(),
    _blank(i.nationality),
    i.gender,
  ];

  static List<Object?> _addressKey(AssistantAddress a) => [
    _blank(a.city),
    _blank(a.district),
    _blank(a.municipality),
    _blank(a.neighborhood),
    _blank(a.address),
  ];

  static String? _blank(String? v) {
    final t = v?.trim() ?? '';
    return t.isEmpty ? null : t;
  }
}
