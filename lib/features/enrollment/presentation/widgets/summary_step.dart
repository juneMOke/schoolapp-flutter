import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_attachments_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dossier_incomplete_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart'
    as enrollment;
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/enrollment_summary_widgets.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/student_charges_bloc.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_recap_row.dart';

class SummaryStep extends StatefulWidget {
  final enrollment.EnrollmentDetail enrollmentDetail;
  final ValueChanged<int> onEditRequested;

  const SummaryStep({
    super.key,
    required this.enrollmentDetail,
    required this.onEditRequested,
  });

  @override
  State<SummaryStep> createState() => _SummaryStepState();
}

class _SummaryStepState extends State<SummaryStep> {
  late final StudentChargesBloc _studentChargesBloc;

  String get _studentId => widget.enrollmentDetail.studentDetail.id.trim();

  String get _levelId {
    final fromEnrollment = widget
        .enrollmentDetail
        .enrollmentDetail
        .schoolLevelId
        .trim();
    if (fromEnrollment.isNotEmpty) {
      return fromEnrollment;
    }
    return widget.enrollmentDetail.studentDetail.schoolLevel.id.trim();
  }

  bool get _canLoadCharges => _studentId.isNotEmpty && _levelId.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _studentChargesBloc = getIt<StudentChargesBloc>();
    _requestCharges();
  }

  @override
  void didUpdateWidget(covariant SummaryStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enrollmentDetail != widget.enrollmentDetail) {
      _requestCharges();
    }
  }

  @override
  void dispose() {
    _studentChargesBloc.close();
    super.dispose();
  }

  /// Année du dossier, qui borne la lecture des créances. Vide = pas de borne
  /// (dossier sans année cible) — le récapitulatif retombe alors sur toutes les
  /// années, comme avant, plutôt que de n'afficher aucun frais.
  String get _academicYearId =>
      widget.enrollmentDetail.enrollmentDetail.academicYearId.trim();

  void _requestCharges() {
    if (!_canLoadCharges) return;
    _studentChargesBloc.add(
      StudentChargesRequested(
        studentId: _studentId,
        levelId: _levelId,
        academicYearId: _academicYearId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StudentChargesBloc>.value(
      value: _studentChargesBloc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_studentId.isNotEmpty) ...[
            PhotoRecapRow(
              studentId: _studentId,
              firstName: widget.enrollmentDetail.studentDetail.firstName,
              lastName: widget.enrollmentDetail.studentDetail.lastName,
              studentName: [
                widget.enrollmentDetail.studentDetail.lastName,
                widget.enrollmentDetail.studentDetail.firstName,
              ].where((p) => p.trim().isNotEmpty).join(' '),
            ),
            const SizedBox(height: AppDimensions.spacingM),
          ],
          SummaryCompactHeader(enrollmentDetail: widget.enrollmentDetail),
          const SizedBox(height: AppDimensions.spacingM),
          // R3 : la note « Inscrit — à compléter » dit ce qui manque avant
          // la confirmation (et, sans tuteur, ce que cela coûte, R5).
          if (widget.enrollmentDetail.dossierGaps case final gaps
              when gaps.isNotEmpty) ...[
            DossierIncompleteNote(gaps: gaps, mentionPrintedSheet: true),
            const SizedBox(height: AppDimensions.spacingM),
          ],
          LayoutBuilder(
            builder: (context, constraints) => _sections(
              twoColumns:
                  constraints.maxWidth >=
                  AppBreakpoints.enrollmentSummaryTwoColumnMin,
            ),
          ),
          const SummaryValidationNotice(),
          const SizedBox(height: AppDimensions.spacingM),
        ],
      ),
    );
  }

  /// Les six sections. Sur une carte large, deux colonnes — l'élève et sa
  /// famille, puis sa scolarité et ses frais — au lieu de six blocs à faire
  /// défiler ; sur tablette, l'ordre du parcours.
  Widget _sections({required bool twoColumns}) {
    final detail = widget.enrollmentDetail;
    final onEdit = widget.onEditRequested;
    final personal = SummaryPersonalInfoSection(
      enrollmentDetail: detail,
      onEditRequested: onEdit,
    );
    final address = SummaryAddressSection(
      enrollmentDetail: detail,
      onEditRequested: onEdit,
    );
    final previous = SummaryPreviousAcademicSection(
      enrollmentDetail: detail,
      onEditRequested: onEdit,
    );
    final target = SummaryTargetAcademicSection(
      enrollmentDetail: detail,
      onEditRequested: onEdit,
    );
    final attachments = SummaryAttachmentsSection(
      studentId: _studentId,
      onEditRequested: onEdit,
    );
    final guardians = SummaryGuardiansSection(
      parents: detail.parentDetails,
      onEditRequested: onEdit,
    );
    // Frais : section en lecture seule, sans bouton « Modifier ».
    final charges = SummaryChargesSection(
      canLoadCharges: _canLoadCharges,
      onRetry: _requestCharges,
    );
    if (!twoColumns) {
      return _stack([
        personal,
        address,
        previous,
        target,
        guardians,
        attachments,
        charges,
      ]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _stack([personal, address, guardians, attachments])),
        const SizedBox(width: AppDimensions.spacingM),
        Expanded(child: _stack([target, previous, charges])),
      ],
    );
  }

  static Widget _stack(List<Widget> sections) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final section in sections) ...[
        section,
        const SizedBox(height: AppDimensions.spacingM),
      ],
    ],
  );
}
