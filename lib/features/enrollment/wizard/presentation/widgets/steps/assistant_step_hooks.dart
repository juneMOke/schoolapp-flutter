/// Ce qu'une étape peut faire avant « Continuer » : enregistrer une fiche en
/// cours (Tuteurs), interroger les doublons (Identité). Rend `false` pour
/// rester sur l'étape.
typedef AssistantBeforeNext = Future<bool> Function();

/// Le registre que la page tient pour l'étape affichée.
class AssistantStepHooks {
  AssistantBeforeNext? _beforeNext;

  void register(AssistantBeforeNext hook) => _beforeNext = hook;

  void unregister(AssistantBeforeNext hook) {
    if (identical(_beforeNext, hook)) _beforeNext = null;
  }

  Future<bool> beforeNext() async => await _beforeNext?.call() ?? true;
}
