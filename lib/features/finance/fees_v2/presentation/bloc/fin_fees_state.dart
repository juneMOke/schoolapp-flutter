import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';

/// Les deux vues du bandeau (I1).
enum FinFeesView { byClass, grid }

/// Le filtre de l'échéancier (I8).
enum ScheduleFilter { all, due, upcoming }

enum FinFeesStatus { initial, loading, ready, failure }

/// L'élément mis en avant (halo, M3) : la carte d'un frais ([rank] nul), ou
/// une de ses échéances dans l'échéancier.
/// [seq] change à chaque demande, pour rejouer le halo sur le même élément.
class FinFeesHighlight extends Equatable {
  final String feeItemId;
  final int? rank;
  final int seq;

  /// La classe de la case de la grille à retrouver (M6) ; `null` : la vue
  /// « Par classe ».
  final String? levelId;

  const FinFeesHighlight(this.feeItemId, this.rank, this.seq, [this.levelId]);

  @override
  List<Object?> get props => [feeItemId, rank, seq, levelId];
}

class FinFeesState extends Equatable {
  final FinFeesStatus status;
  final FeeScheduleData? data;
  final Failure? failure;
  final FinFeesView view;
  final String? cycleId;
  final String? levelId;
  final ScheduleFilter filter;
  final FinFeesHighlight? highlight;

  /// Frais repliés dans la vue par classe (cartes « fbm-card » repliables).
  final Set<String> collapsed;

  const FinFeesState({
    this.status = FinFeesStatus.initial,
    this.data,
    this.failure,
    this.view = FinFeesView.byClass,
    this.cycleId,
    this.levelId,
    this.filter = ScheduleFilter.all,
    this.highlight,
    this.collapsed = const {},
  });

  FinFeesState copyWith({
    FinFeesStatus? status,
    FeeScheduleData? data,
    Failure? failure,
    bool clearFailure = false,
    FinFeesView? view,
    String? cycleId,
    String? levelId,
    bool clearLevel = false,
    ScheduleFilter? filter,
    FinFeesHighlight? highlight,
    bool clearHighlight = false,
    Set<String>? collapsed,
  }) => FinFeesState(
    status: status ?? this.status,
    data: data ?? this.data,
    failure: clearFailure ? null : (failure ?? this.failure),
    view: view ?? this.view,
    cycleId: cycleId ?? this.cycleId,
    levelId: clearLevel ? levelId : levelId ?? this.levelId,
    filter: filter ?? this.filter,
    highlight: clearHighlight ? null : (highlight ?? this.highlight),
    collapsed: collapsed ?? this.collapsed,
  );

  @override
  List<Object?> get props => [
    status,
    data,
    failure,
    view,
    cycleId,
    levelId,
    filter,
    highlight,
    collapsed,
  ];
}
