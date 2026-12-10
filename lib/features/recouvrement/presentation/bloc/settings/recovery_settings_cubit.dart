import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

enum RecoverySettingsStatus { idle, saving, saved, failed }

/// Les deux règles qu'une école peut présélectionner (contrat v3, § 1.5).
const recoveryDefaultRuleChoices = [
  RecoveryRuleKind.fullySettled,
  RecoveryRuleKind.exigibleSettled,
];

class RecoverySettingsState extends Equatable {
  final bool loaded;

  /// La règle rangée sur l'appareil ; `null` tant que le référentiel ne l'a
  /// pas dite (serveur d'avant la v3).
  final RecoveryRuleKind? current;

  /// Le choix à l'écran, pas encore enregistré.
  final RecoveryRuleKind? selected;
  final RecoverySettingsStatus status;
  final Failure? failure;

  const RecoverySettingsState({
    this.loaded = false,
    this.current,
    this.selected,
    this.status = RecoverySettingsStatus.idle,
    this.failure,
  });

  bool get dirty => selected != null && selected != current;

  @override
  List<Object?> get props => [loaded, current, selected, status, failure];
}

/// La carte « Recouvrement » des réglages : lit la règle de l'école sur
/// l'appareil, l'écrit en ligne.
class RecoverySettingsCubit extends Cubit<RecoverySettingsState> {
  final RecoverySettingsReader _reader;
  final RecoverySettingsRepository _repository;

  RecoverySettingsCubit({
    required RecoverySettingsReader reader,
    required RecoverySettingsRepository repository,
  }) : _reader = reader,
       _repository = repository,
       super(const RecoverySettingsState());

  Future<void> load() async {
    RecoveryRuleKind? current;
    try {
      current = await _reader.defaultRecoveryRule();
    } catch (_) {
      current = null;
    }
    if (isClosed) return;
    emit(
      RecoverySettingsState(loaded: true, current: current, selected: current),
    );
  }

  void select(RecoveryRuleKind rule) {
    if (!recoveryDefaultRuleChoices.contains(rule)) return;
    emit(
      RecoverySettingsState(
        loaded: state.loaded,
        current: state.current,
        selected: rule,
      ),
    );
  }

  Future<void> save() async {
    final rule = state.selected;
    if (rule == null || state.status == RecoverySettingsStatus.saving) return;
    emit(
      RecoverySettingsState(
        loaded: state.loaded,
        current: state.current,
        selected: rule,
        status: RecoverySettingsStatus.saving,
      ),
    );
    final result = await _repository.saveDefaultRule(rule);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        RecoverySettingsState(
          loaded: state.loaded,
          current: state.current,
          selected: rule,
          status: RecoverySettingsStatus.failed,
          failure: failure,
        ),
      ),
      (accepted) => emit(
        RecoverySettingsState(
          loaded: true,
          current: accepted,
          selected: accepted,
          status: RecoverySettingsStatus.saved,
        ),
      ),
    );
  }
}
