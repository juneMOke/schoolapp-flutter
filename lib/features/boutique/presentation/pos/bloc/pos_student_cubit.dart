import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_local_enrollments_use_case.dart';

/// Un élève inscrit cette année, tel que la caisse peut le désigner.
class PosStudent extends Equatable {
  final CartBeneficiary beneficiary;
  final String? levelName;

  /// Son inscription est arrivée au serveur ; sinon la vente nommerait un
  /// élève que le serveur ne connaît pas.
  final bool synced;

  const PosStudent({
    required this.beneficiary,
    this.levelName,
    required this.synced,
  });

  bool get isSelectable => synced && beneficiary.schoolLevelId != null;

  /// La classe, ou le niveau d'un élève pas encore affecté.
  String? get group => beneficiary.classroomLabel ?? levelName;

  @override
  List<Object?> get props => [beneficiary, levelName, synced];
}

enum PosStudentStatus { loading, ready, failure }

class PosStudentState extends Equatable {
  final PosStudentStatus status;
  final List<PosStudent> students;
  final String query;
  final String? group;

  const PosStudentState({
    this.status = PosStudentStatus.loading,
    this.students = const [],
    this.query = '',
    this.group,
  });

  static const int minQueryLength = 2;
  static const int maxResults = 60;

  bool get waitsForInput =>
      group == null && query.trim().length < minQueryLength;

  List<String> get groups =>
      {for (final student in students) ?student.group}.toList()..sort();

  /// Par classe si une classe est choisie, sinon par nom ou classe (R6).
  /// Une classe se montre entière ; une recherche s'arrête à [maxResults].
  List<PosStudent> get matches =>
      group != null ? _found.toList() : _found.take(maxResults).toList();

  bool get hasMore => group == null && _found.length > maxResults;

  Iterable<PosStudent> get _found => waitsForInput
      ? const []
      : students.where(
          (s) => group != null
              ? s.group == group &&
                    SearchNormalizationHelper.contains(
                      s.beneficiary.fullName,
                      query,
                    )
              : SearchNormalizationHelper.contains(
                  '${s.beneficiary.fullName} ${s.group ?? ''}',
                  query,
                ),
        );

  @override
  List<Object?> get props => [status, students, query, group];
}

/// « Pour quel élève ? » : les inscrits de l'année, lus une fois sur
/// l'appareil, puis filtrés à la frappe.
class PosStudentCubit extends Cubit<PosStudentState> {
  final SearchLocalEnrollmentsUseCase _search;
  final String academicYearId;

  PosStudentCubit({
    required SearchLocalEnrollmentsUseCase search,
    required this.academicYearId,
  }) : _search = search,
       super(const PosStudentState());

  Future<void> load() async {
    emit(PosStudentState(query: state.query));
    final result = await _search.currentYearEnrolled(
      academicYearId: academicYearId,
    );
    if (isClosed) return;
    emit(
      result.fold(
        (_) => PosStudentState(
          status: PosStudentStatus.failure,
          query: state.query,
        ),
        (items) => PosStudentState(
          status: PosStudentStatus.ready,
          query: state.query,
          students:
              [
                for (final item in items)
                  PosStudent(
                    beneficiary: CartBeneficiary(
                      studentId: item.studentId,
                      fullName: PersonNameFormat.full(
                        lastName: item.lastName,
                        surname: item.surname,
                        firstName: item.firstName,
                      ),
                      schoolLevelId: item.schoolLevelId,
                      classroomLabel: item.classroomName,
                    ),
                    levelName: item.schoolLevelName,
                    synced: item.syncState == SyncState.synced,
                  ),
              ]..sort(
                (a, b) =>
                    a.beneficiary.fullName.compareTo(b.beneficiary.fullName),
              ),
        ),
      ),
    );
  }

  void search(String query) => _emit(query: query, group: state.group);

  /// Un second appui sur la classe choisie la retire.
  void pick(String group) =>
      _emit(query: state.query, group: group == state.group ? null : group);

  void _emit({required String query, required String? group}) => emit(
    PosStudentState(
      status: state.status,
      students: state.students,
      query: query,
      group: group,
    ),
  );
}
