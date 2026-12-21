import 'package:school_app_flutter/features/enrollment/data/student_documents/report_card_levels_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_fees_builder.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_history_builder.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_event_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_save_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_entities.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/previous_arrears_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_previous_arrears_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

/// Assemble le [DossierView] à partir des tables locales seules (Q3, Q4).
class DossierViewLoader {
  final EnrollmentReadDao _detailDao;
  final DossierReadDao _readDao;
  final DossierEventDao _eventDao;
  final StudentDocumentDao _documentDao;
  final ReportCardLevelsDao _levelsDao;
  final FinanceOfflineRepository _finance;
  final GetPreviousArrearsUseCase? _arrears;

  const DossierViewLoader({
    required EnrollmentReadDao detailDao,
    required DossierReadDao readDao,
    required DossierEventDao eventDao,
    required StudentDocumentDao documentDao,
    required ReportCardLevelsDao levelsDao,
    required FinanceOfflineRepository finance,
    GetPreviousArrearsUseCase? arrears,
  }) : _detailDao = detailDao,
       _readDao = readDao,
       _eventDao = eventDao,
       _documentDao = documentDao,
       _levelsDao = levelsDao,
       _finance = finance,
       _arrears = arrears;

  /// `null` : inscription inconnue de la tablette.
  Future<DossierView?> load(String enrollmentId) async {
    final detail = await _detailDao.getDetail(enrollmentId);
    final extras = await _readDao.enrollmentExtras(enrollmentId);
    if (detail == null || extras == null) return null;
    final enrollment = detail.enrollment;
    final studentId = detail.student.id;
    final yearId = enrollment.academicYearId;

    final documents = await _documentDao.live(studentId);
    final levels = await _levelsDao.below(enrollment.schoolLevelId);
    final filledKeys = {
      for (final d in documents)
        if (d.kind == StudentDocumentKind.reportCard) ?d.level?.levelKey,
    };
    final photo = await _readDao.photo(studentId);
    final suspensions = await _readDao.suspensions(enrollmentId);
    final pending = DossierReadDao.isPending(extras['sync_status']);
    final history = DossierHistoryBuilder.build(
      enrollment: extras,
      events: await _eventDao.eventsOf(enrollmentId),
      suspensions: suspensions,
      photo: photo,
      documents: await _readDao.documents(studentId),
      feePayments: await _readDao.registrationFeePayments(
        studentId: studentId,
        academicYearId: yearId,
      ),
      pendingSections: DossierSaveDao.decodeSections(
        extras['dossier_pending_sections'] as String?,
      ),
      // Un refus garde la saisie : elle reste « en attente » à l'historique.
      pending: pending || extras['sync_error'] != null,
    );

    return DossierView(
      detail: detail,
      firstSchooling: enrollment.firstSchooling,
      gaps: DossierCompleteness.missing(_completeness(detail)),
      recordedAt: DateTime.tryParse(
        extras['recorded_at'] as String? ?? '',
      )?.toUtc(),
      confirmedBy: DossierHistoryBuilder.author(
        extras['confirmed_by_id'],
        extras['confirmed_by_name'],
      ),
      fees: await _fees(studentId, yearId),
      attachments: [
        for (final d in documents)
          DossierAttachment(
            id: d.id,
            kind: d.kind,
            fileName: d.fileName ?? '',
            state: d.state,
            levelName: d.level?.levelName,
            mimeType: d.mimeType,
            sizeBytes: d.sizeBytes,
          ),
      ],
      reportCardsExpected: levels.length,
      reportCardsFilled: levels
          .where((l) => filledKeys.contains(l.levelKey))
          .length,
      hasPhoto: _hasPhoto(photo),
      suspension: _openSuspension(suspensions),
      history: history,
      pendingSync: pending,
      syncError: extras['sync_error'] as String?,
    );
  }

  Future<DossierFees> _fees(String studentId, String yearId) async {
    final charges = await _finance.getCharges(studentId);
    final arrearsUseCase = _arrears;
    final arrears = arrearsUseCase == null
        ? PreviousArrears.none
        : (await arrearsUseCase(studentId)).fold(
            // v1 : une panne de lecture vaut « aucun arriéré ».
            (_) => PreviousArrears.none,
            (a) => a,
          );
    return charges.fold(
      (_) => DossierFeesBuilder.build(
        charges: const [],
        academicYearId: yearId,
        arrears: arrears,
      ),
      (list) => DossierFeesBuilder.build(
        charges: list,
        academicYearId: yearId,
        arrears: arrears,
      ),
    );
  }

  static DossierCompletenessInput _completeness(LocalEnrollmentDetail d) {
    final e = d.enrollment;
    return DossierCompletenessInput(
      firstName: d.student.firstName,
      dateOfBirth: d.student.dateOfBirth,
      birthPlace: d.student.birthPlace,
      nationality: d.student.nationality,
      municipality: d.student.municipality,
      neighborhood: d.student.neighborhood,
      previousYearValues: [
        e.previousSchoolName,
        e.previousAcademicYear,
        e.previousSchoolLevelGroup,
        e.previousSchoolLevel,
        e.previousSchoolLevelId,
        e.previousRate,
        e.previousRank,
        e.validatedPreviousYear,
      ],
      guardianPhones: [
        for (final p in d.parents) [?p.phoneNumber, ...p.secondaryPhones],
      ],
      firstSchooling: e.firstSchooling,
    );
  }

  /// Un geste en file l'emporte sur le miroir serveur.
  static bool _hasPhoto(Map<String, Object?>? p) {
    if (p == null) return false;
    return switch (p['pending_op']) {
      'PUT' => true,
      'DELETE' => false,
      _ => p['sha256'] != null,
    };
  }

  static DossierSuspension? _openSuspension(List<Map<String, Object?>> rows) {
    for (final r in rows) {
      if (r['reactivated_at'] != null) continue;
      final since = DateTime.tryParse(r['suspended_at'] as String? ?? '');
      if (since == null) continue;
      return DossierSuspension(
        periodId: r['id']! as String,
        since: since.toUtc(),
        reason: r['reason'] as String?,
        precision: r['precision'] as String?,
        by: DossierHistoryBuilder.author(
          r['suspended_by_user_id'],
          r['suspended_by_user_name'],
        ),
      );
    }
    return null;
  }
}
