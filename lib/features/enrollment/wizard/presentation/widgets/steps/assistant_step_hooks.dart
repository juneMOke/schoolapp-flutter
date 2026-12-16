import 'package:school_app_flutter/core/di/injection.dart';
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

  AssistantStepHooks({EnrollmentDuplicateGuard? duplicates})
    : duplicates =
          duplicates ??
          EnrollmentDuplicateGuard.lazy(
            () => getIt<ProbeEnrollmentDuplicatesUseCase>(),
          );

  void register(AssistantBeforeNext hook) => _beforeNext = hook;

  /// `==` et non `identical` : deux lectures de `state._beforeNext` sont deux
  /// fermetures distinctes, égales seulement au sens de `==`.
  void unregister(AssistantBeforeNext hook) {
    if (_beforeNext == hook) _beforeNext = null;
  }

  Future<bool> beforeNext() async => await _beforeNext?.call() ?? true;
}
