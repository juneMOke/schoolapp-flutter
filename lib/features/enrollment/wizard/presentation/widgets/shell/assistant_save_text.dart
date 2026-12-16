import 'package:school_app_flutter/core/components/status/save_state_indicator.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'état du brouillon en mots (§05 « Brouillon »), long pour la barre et
/// l'aperçu, court pour le pied du téléphone.
({SaveState state, String text}) assistantSaveText(
  AppLocalizations l10n,
  AssistantState s, {
  required bool short,
}) {
  if (s.saveFailed) {
    return (
      state: SaveState.idle,
      text: short ? l10n.asstSaveFailedShort : l10n.asstSaveFailed,
    );
  }
  switch (s.saveState) {
    case SaveState.saving:
      return (
        state: SaveState.saving,
        text: short ? l10n.asstSavingShort : l10n.asstSaving,
      );
    case SaveState.saved:
      if (s.resumed && !short) {
        return (state: SaveState.saved, text: l10n.asstSavedOnOpen);
      }
      final time = assistantHhmm(s.savedAt);
      return (
        state: SaveState.saved,
        text: short ? l10n.asstSavedAtShort(time) : l10n.asstSavedAt(time),
      );
    case SaveState.idle:
      return (
        state: SaveState.idle,
        text: short ? l10n.asstSaveIdleShort : l10n.asstSaveIdle,
      );
  }
}

/// « 00h35 » : la notation de la spec.
String assistantHhmm(DateTime? at) {
  if (at == null) return '';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(at.hour)}h${two(at.minute)}';
}
