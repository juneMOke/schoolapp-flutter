import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';

/// « Ce que dit le bulletin » de l'élève aperçu : [cours] nul tant qu'il
/// charge.
class BulletinPreviewState extends Equatable {
  final String? key;
  final List<BulletinCours>? cours;
  final Failure? failure;

  const BulletinPreviewState({this.key, this.cours, this.failure});

  @override
  List<Object?> get props => [key, cours, failure];
}

/// L'aperçu d'un bulletin : les chiffres figés d'un bulletin scellé, ou la
/// fiche de Résultats par classe pour un provisoire. En ligne.
class BulletinPreviewCubit extends Cubit<BulletinPreviewState> {
  final BulletinsRepository _bulletins;
  final ClassResultsRepository _results;

  /// Un provisoire porte la même clé d'une étape à l'autre : seule la
  /// dernière demande compte.
  int _serial = 0;

  BulletinPreviewCubit(this._bulletins, this._results)
    : super(const BulletinPreviewState());

  Future<void> open(
    BulletinRow row, {
    required String classroomId,
    required String cibleKey,
  }) async {
    if (state.key == row.key && state.failure == null) return;
    final serial = ++_serial;
    emit(BulletinPreviewState(key: row.key));
    final bulletin = row.bulletin;
    final studentId = row.studentId;
    if (bulletin == null && studentId == null) {
      // Une ligne sans élève connu n'a rien à demander.
      emit(BulletinPreviewState(key: row.key, cours: const []));
      return;
    }
    final result = bulletin != null
        ? await _bulletins.cours(bulletin.id)
        : (await _results.sheet(
            classroomId: classroomId,
            studentId: studentId!,
            cibleKey: cibleKey,
          )).map(
            (sheet) => [
              for (final c in sheet.cours)
                BulletinCours(libelle: c.libelle, pourcentage: c.pourcentage),
            ],
          );
    if (isClosed || serial != _serial) return;
    result.fold(
      (failure) => emit(BulletinPreviewState(key: row.key, failure: failure)),
      (cours) => emit(BulletinPreviewState(key: row.key, cours: cours)),
    );
  }

  void clear() {
    _serial++;
    emit(const BulletinPreviewState());
  }
}
