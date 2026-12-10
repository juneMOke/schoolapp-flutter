import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/offline/get_offline_classrooms_usecase.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_natures_for_year_use_case.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_past_years_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_dashboard_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/contracts/fee_control_contracts.dart';

class RecoveryCatalogState extends Equatable {
  final RecoveryLoadStatus status;

  /// Les natures facturées de l'année et leurs devises, dans l'ordre de
  /// l'école — le choix des frais (A, O1).
  final List<FeeNature> natures;

  /// Les classes de l'année — le choix du périmètre.
  final List<OfflineClassroom> classrooms;

  /// La règle que l'école présélectionne (v3) ; `null` = « a payé quelque
  /// chose », le défaut d'avant. Ne vaut qu'à l'ouverture sans question.
  final RecoveryRuleKind? defaultRule;

  /// Les années passées que le tableau de bord peut relire (v3, § 4), de la
  /// plus récente à la plus ancienne.
  final List<RecoveryPastYear> pastYears;
  final Failure? failure;

  const RecoveryCatalogState({
    this.status = RecoveryLoadStatus.initial,
    this.natures = const [],
    this.classrooms = const [],
    this.defaultRule,
    this.pastYears = const [],
    this.failure,
  });

  @override
  List<Object?> get props => [
    status,
    natures,
    classrooms,
    defaultRule,
    pastYears,
    failure,
  ];
}

/// Ce que la carte de périmètre propose (A) — lu **sur l'appareil**, pour que
/// la page sache quoi demander au serveur, même avant sa première réponse.
class RecoveryCatalogCubit extends Cubit<RecoveryCatalogState> {
  final GetFeeNaturesForYearUseCase _getNatures;
  final GetOfflineClassroomsUseCase _getClassrooms;
  final RecoverySettingsReader? _settings;
  final RecoveryPastYearsReader? _pastYears;

  RecoveryCatalogCubit({
    required GetFeeNaturesForYearUseCase getNatures,
    required GetOfflineClassroomsUseCase getClassrooms,
    RecoverySettingsReader? settings,
    RecoveryPastYearsReader? pastYears,
  }) : _getNatures = getNatures,
       _getClassrooms = getClassrooms,
       _settings = settings,
       _pastYears = pastYears,
       super(const RecoveryCatalogState());

  Future<void> load(String academicYearId) async {
    emit(const RecoveryCatalogState(status: RecoveryLoadStatus.loading));
    final natures = await _getNatures(academicYearId: academicYearId);
    final classrooms = await _getClassrooms(academicYearId: academicYearId);
    final defaultRule = await _readDefaultRule();
    final pastYears = await _readPastYears(academicYearId);
    if (isClosed) return;
    natures.fold(
      (failure) => emit(
        RecoveryCatalogState(
          status: RecoveryLoadStatus.failure,
          failure: failure,
        ),
      ),
      (list) => emit(
        RecoveryCatalogState(
          status: RecoveryLoadStatus.success,
          natures: [
            for (final n in list)
              FeeNature(feeCode: n.feeCode, currencies: n.currencies),
          ],
          // Sans classes locales, le périmètre se réduit à l'établissement et
          // aux cycles : ce n'est pas une panne.
          classrooms: classrooms.fold((_) => const [], (c) => c),
          defaultRule: defaultRule,
          pastYears: pastYears,
        ),
      ),
    );
  }

  /// Sans années lisibles, le tableau de bord reste sur l'année en cours.
  Future<List<RecoveryPastYear>> _readPastYears(String yearId) async {
    final reader = _pastYears;
    if (reader == null) return const [];
    try {
      return await reader.pastAcademicYears(yearId);
    } catch (_) {
      return const [];
    }
  }

  /// Une lecture qui bronche n'empêche pas l'écran : il retombe sur le défaut
  /// d'avant (« a payé quelque chose »).
  Future<RecoveryRuleKind?> _readDefaultRule() async {
    final settings = _settings;
    if (settings == null) return null;
    try {
      return await settings.defaultRecoveryRule();
    } catch (_) {
      return null;
    }
  }
}
