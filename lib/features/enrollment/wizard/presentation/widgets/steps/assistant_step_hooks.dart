import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_draft_discarder.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_duplicate_port.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_enrollment_duplicates_use_case.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/enrollment_duplicate_guard.dart';

/// Ce qu'une étape peut faire avant « Continuer » : enregistrer une fiche en
/// cours (Tuteurs), interroger les doublons (Identité). Rend `false` pour
/// rester sur l'étape.
typedef AssistantBeforeNext = Future<bool> Function();

/// Le registre que la page tient pour l'étape affichée.
class AssistantStepHooks {
  AssistantBeforeNext? _beforeNext;

  /// La sonde de doublon (R5 / R19) vit aussi longtemps que la page : ce que
  /// le guichet a assumé (« Continuer quand même ») n'est pas redemandé au
  /// prochain aller-retour. Résolue au premier usage seulement.
  final EnrollmentDuplicateGuard duplicates;

  /// v2.2 (R5, R6) : la sonde à la règle Q21 et la correction en place,
  /// résolues au premier usage.
  final AssistantDuplicatePort Function() duplicatePort;

  /// v2.2 (R17) : l'abandon d'un brouillon, résolu au premier usage.
  final EnrollmentDraftDiscarder Function() discarder;

  /// Les identités dont la secrétaire a dit « ce n'est pas le même élève »
  /// pendant cette saisie : la fenêtre ne revient pas pour elles.
  final Set<String> notDuplicates = <String>{};

  AssistantStepHooks({
    EnrollmentDuplicateGuard? duplicates,
    AssistantDuplicatePort Function()? duplicatePort,
    EnrollmentDraftDiscarder Function()? discarder,
  }) : duplicates =
           duplicates ??
           EnrollmentDuplicateGuard.lazy(
             () => getIt<ProbeEnrollmentDuplicatesUseCase>(),
           ),
       duplicatePort = duplicatePort ?? (() => getIt<AssistantDuplicatePort>()),
       discarder = discarder ?? (() => getIt<EnrollmentDraftDiscarder>());

  void register(AssistantBeforeNext hook) => _beforeNext = hook;

  /// `==` et non `identical` : deux lectures de `state._beforeNext` sont deux
  /// fermetures distinctes, égales seulement au sens de `==`.
  void unregister(AssistantBeforeNext hook) {
    if (_beforeNext == hook) _beforeNext = null;
  }

  Future<bool> beforeNext() async => await _beforeNext?.call() ?? true;
}
