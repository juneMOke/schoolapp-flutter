import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

enum BulletinsStatus { idle, loading, ready, failure }

/// L'écran des bulletins : les cases de la classe ([unites]), la case choisie
/// et ses bulletins scellés ([bulletins], chargés à part : [listStatus]).
class BulletinsState extends Equatable {
  final BulletinsStatus status;
  final String? classroomId;
  final List<BulletinUnite> unites;
  final String? selectedId;
  final ResultatsErrorType errorType;
  final String? incidentCode;
  final BulletinsStatus listStatus;
  final List<BulletinScelle> bulletins;
  final ResultatsErrorType listErrorType;

  const BulletinsState({
    this.status = BulletinsStatus.idle,
    this.classroomId,
    this.unites = const [],
    this.selectedId,
    this.errorType = ResultatsErrorType.none,
    this.incidentCode,
    this.listStatus = BulletinsStatus.idle,
    this.bulletins = const [],
    this.listErrorType = ResultatsErrorType.none,
  });

  BulletinUnite? get selected =>
      unites.where((u) => u.id == selectedId).firstOrNull;

  BulletinsState copyWith({
    BulletinsStatus? status,
    String? classroomId,
    List<BulletinUnite>? unites,
    String? selectedId,
    ResultatsErrorType? errorType,
    String? incidentCode,
    BulletinsStatus? listStatus,
    List<BulletinScelle>? bulletins,
    ResultatsErrorType? listErrorType,
  }) => BulletinsState(
    status: status ?? this.status,
    classroomId: classroomId ?? this.classroomId,
    unites: unites ?? this.unites,
    selectedId: selectedId ?? this.selectedId,
    errorType: errorType ?? this.errorType,
    incidentCode: incidentCode,
    listStatus: listStatus ?? this.listStatus,
    bulletins: bulletins ?? this.bulletins,
    listErrorType: listErrorType ?? this.listErrorType,
  );

  @override
  List<Object?> get props => [
    status,
    classroomId,
    unites,
    selectedId,
    errorType,
    incidentCode,
    listStatus,
    bulletins,
    listErrorType,
  ];
}
