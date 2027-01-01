import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/classes/domain/repositories/offline/classroom_offline_repository.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_address.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_mixed_frises.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_fallback.dart';

/// L'onglet ouvert et les trois choix : ce que l'adresse retient.
class DocumentsViewCubit extends Cubit<DocumentsAddress> {
  DocumentsViewCubit() : super(const DocumentsAddress());

  void apply(DocumentsAddress address) => emit(address);
}

class DocumentsFriseState extends Equatable {
  final String? academicYearId;
  final bool loading;
  final String? yearLabel;

  /// `null` tant que rien n'est lu.
  final List<ResultsFrise>? frises;
  final Failure? failure;

  const DocumentsFriseState({
    this.academicYearId,
    this.loading = false,
    this.yearLabel,
    this.frises,
    this.failure,
  });

  @override
  List<Object?> get props => [
    academicYearId,
    loading,
    yearLabel,
    frises,
    failure,
  ];
}

/// La frise de l'année, à l'échelle de l'école. Lue sur la proclamation,
/// ouverte sous `academics.result.read` — le tableau de bord, lui, est fermé
/// au secrétariat.
class DocumentsFriseCubit extends Cubit<DocumentsFriseState> {
  final PalmaresRepository _repository;
  int _ticket = 0;

  DocumentsFriseCubit(this._repository) : super(const DocumentsFriseState());

  Future<void> load(String academicYearId) async {
    final ticket = ++_ticket;
    final same = state.academicYearId == academicYearId;
    emit(
      DocumentsFriseState(
        academicYearId: academicYearId,
        loading: true,
        yearLabel: same ? state.yearLabel : null,
        frises: same ? state.frises : null,
      ),
    );
    var result = await _repository.proclamation(
      academicYearId,
      ResultsQuestion.opening,
    );
    // Rythmes mixtes : à l'école, le serveur n'offre que l'année. Elle rend
    // la frise de chaque rythme, ce que cette page demande.
    final mixed = result.fold(
      (f) => ResultsFallback.of(f, ResultsQuestion.opening) != null,
      (_) => false,
    );
    if (mixed) {
      if (isClosed || ticket != _ticket) return;
      result = await _repository.proclamation(
        academicYearId,
        ResultsQuestion.schoolYear,
      );
    }
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => DocumentsFriseState(
          academicYearId: academicYearId,
          yearLabel: state.yearLabel,
          frises: state.frises,
          failure: failure,
        ),
        (value) => DocumentsFriseState(
          academicYearId: academicYearId,
          yearLabel: value.entete.base.anneeScolaire,
          frises: mixed ? documentMixedFrises(value.frises) : value.frises,
        ),
      ),
    );
  }
}

class DocumentsRosterState extends Equatable {
  final String? classroomId;
  final bool loading;
  final List<ClassroomMember> students;

  const DocumentsRosterState({
    this.classroomId,
    this.loading = false,
    this.students = const [],
  });

  @override
  List<Object?> get props => [classroomId, loading, students];
}

/// Les élèves de la classe choisie, lus sur l'appareil.
class DocumentsRosterCubit extends Cubit<DocumentsRosterState> {
  final ClassroomOfflineRepository _repository;

  DocumentsRosterCubit(this._repository) : super(const DocumentsRosterState());

  Future<void> ensure(String classroomId) async {
    if (state.classroomId == classroomId) return;
    emit(DocumentsRosterState(classroomId: classroomId, loading: true));
    final result = await _repository.getRoster(classroomId: classroomId);
    if (isClosed || state.classroomId != classroomId) return;
    emit(
      DocumentsRosterState(
        classroomId: classroomId,
        students: result.fold(
          (_) => const [],
          (members) => [...members]
            ..sort(
              (a, b) =>
                  nameOf(a).toLowerCase().compareTo(nameOf(b).toLowerCase()),
            ),
        ),
      ),
    );
  }

  /// « MBAYA NUMBI Emmanuel ».
  static String nameOf(ClassroomMember m) => [
    m.studentLastName,
    ?m.studentMiddleName,
    m.studentFirstName,
  ].where((part) => part.trim().isNotEmpty).join(' ');
}
