part of 'assistant_cubit.dart';

/// R1, R4, I1-I3 : avancer, reculer, sauter vers un écran déjà atteint.
mixin _AssistantNavigationFlow on Cubit<AssistantState> {
  void _schedule();

  bool get isSkippable =>
      !(state.current == AssistantScreen.guardians && state.guardiansDirty) &&
      AssistantValidation.isSkippable(
        state.current,
        guardianCount: state.guardians.length,
        attachmentCount: state.attachmentCount,
      );

  /// « Continuer » / « Passer cette étape » : l'étape valide passe à la
  /// suivante, sinon elle reste et dit ce qui manque (le bandeau tremble).
  /// Rend `true` quand on a avancé.
  bool next() {
    final issues = AssistantValidation.issuesOfScreen(
      state.current,
      state.form,
      guardiansValid: state.guardiansValid,
    );
    if (issues.isNotEmpty) {
      emit(state.copyWith(issues: issues, attempt: state.attempt + 1));
      return false;
    }
    if (state.current == AssistantScreen.review) return false;
    final next = AssistantScreen.values[state.current.index + 1];
    emit(
      state.copyWith(
        current: next,
        maxReached: next.index > state.maxReached
            ? next.index
            : state.maxReached,
        passed: {...state.passed, state.current.index},
        issues: const [],
        blockedByConfirm: false,
      ),
    );
    _schedule();
    return true;
  }

  void previous() {
    if (state.current.index == 0) return;
    goTo(AssistantScreen.values[state.current.index - 1]);
  }

  /// Frise (I3) : seulement vers un écran déjà atteint.
  void goTo(AssistantScreen screen) {
    if (state.phase != AssistantPhase.editing) return;
    if (screen.index > state.maxReached || screen == state.current) return;
    emit(
      state.copyWith(
        current: screen,
        issues: const [],
        blockedByConfirm: false,
      ),
    );
  }

  /// « Modifier » / « Compléter », ligne de l'aperçu (I3) : l'écran qui
  /// porte la section.
  void goToSection(AssistantStep section) => goTo(AssistantScreen.of(section));
}
