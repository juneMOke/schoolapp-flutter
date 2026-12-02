import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/local_enrollment_summary_mapper.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_journey_pill_button.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/local_enrollment_detail_mapper.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_entities.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_previous_arrears_use_case.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/duplicate_student_remap_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_consultation_actions.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_journey_app_bar.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_sheet_action.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/level_correction/consultation_level_correction.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/photo/enrollment_photo_avatar.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_facts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_footer.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_sheet.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/suspension/consultation_suspension.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/widgets/level_correction_action.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/widgets/level_correction_banner.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/bloc/enrollment_suspension_status_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/student_charges_bloc.dart';

/// Vue dossier d'un élève inscrit (spec Détail de l'élève, V1) : le dossier
/// sur une page, au format de la Fiche d'inscription, sans étapes. Pour
/// corriger, chaque section ouvre l'assistant à la bonne étape ([onEdit]).
///
/// Garde les gestes de la consultation (désactivation, correction de niveau,
/// fiche) et leurs bandeaux, au-dessus de la feuille.
class EnrollmentStudentFileView extends StatefulWidget {
  final LocalEnrollmentDetail local;
  final String modeLabel;

  /// Ouvre l'assistant à une étape ; `null` quand le dossier ne se corrige
  /// pas.
  final ValueChanged<EnrollmentWizardStep>? onEdit;
  final VoidCallback onClose;
  final bool offersSuspension;
  final bool offersSheet;
  final bool offersLevelCorrection;
  final VoidCallback onLevelCorrectionSettled;

  const EnrollmentStudentFileView({
    super.key,
    required this.local,
    required this.modeLabel,
    required this.onClose,
    required this.onLevelCorrectionSettled,
    this.onEdit,
    this.offersSuspension = false,
    this.offersSheet = false,
    this.offersLevelCorrection = false,
  });

  @override
  State<EnrollmentStudentFileView> createState() =>
      _EnrollmentStudentFileViewState();
}

class _EnrollmentStudentFileViewState extends State<EnrollmentStudentFileView> {
  // Fourni par le conteneur ; absent (banc de test d'une page), la section
  // des frais dit « Barème non disponible » plutôt que de casser la page.
  late final StudentChargesBloc? _charges =
      getIt.isRegistered<StudentChargesBloc>()
      ? getIt<StudentChargesBloc>()
      : null;
  MoneyBag _arrears = MoneyBag.empty;

  // Le dossier recomposé depuis l'agrégat local, une fois par agrégat et
  // par contexte d'année : `EnrollmentDetail` n'est pas comparable.
  EnrollmentDetail? _detail;
  LocalEnrollmentDetail? _detailOf;
  AcademicYearContext? _detailYear;

  EnrollmentDetail _detailFor(AcademicYearContext? year) {
    if (_detail == null ||
        !identical(_detailOf, widget.local) ||
        !identical(_detailYear, year)) {
      _detail = mapLocalToEnrollmentDetail(
        widget.local,
        levels: schoolLevelsFromAcademicYearContext(year),
        groups: schoolLevelGroupsFromAcademicYearContext(year),
      );
      _detailOf = widget.local;
      _detailYear = year;
    }
    return _detail!;
  }

  String get _studentId => widget.local.student.id.trim();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant EnrollmentStudentFileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.local != widget.local) _load();
  }

  @override
  void dispose() {
    _charges?.close();
    super.dispose();
  }

  Future<void> _load() async {
    if (_studentId.isEmpty) return;
    final detail = _detailFor(
      context.read<AcademicYearContextBloc>().state.context,
    );
    final school = detail.enrollmentDetail;
    final levelId = school.schoolLevelId.trim().isNotEmpty
        ? school.schoolLevelId.trim()
        : detail.studentDetail.schoolLevel.id.trim();
    if (levelId.isNotEmpty) {
      _charges?.add(
        StudentChargesRequested(
          studentId: _studentId,
          levelId: levelId,
          academicYearId: school.academicYearId.trim(),
        ),
      );
    }
    if (!getIt.isRegistered<GetPreviousArrearsUseCase>()) return;
    final result = await getIt<GetPreviousArrearsUseCase>()(_studentId);
    if (!mounted) return;
    // Illisible : pas de reste dû affiché plutôt qu'un « à jour » inventé.
    result.fold((_) {}, (arrears) {
      setState(
        () => _arrears = arrears.isEmpty ? MoneyBag.empty : arrears.totals,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final yearContext = context.watch<AcademicYearContextBloc>().state.context;
    final detail = _detailFor(yearContext);
    final candidate = consultationCandidate(widget.local);
    final levels = levelOptionsFromAcademicYearContext(yearContext);
    final target = candidate.target;
    final onEdit = PermissionGate.allowsAccess(context, kEnrollmentSubmitAccess)
        ? widget.onEdit
        : null;
    final sheet = widget.offersSheet
        ? EnrollmentSheetAction(
            enrollmentId: target.enrollmentId,
            studentId: target.studentId,
            academicYearId: target.academicYearId,
            onLightSurface: true,
          )
        : null;
    final charges = _charges;
    final narrow = studentFileIsNarrow(context);
    final page = ConsultationSuspensionScope(
      enrollmentId: target.enrollmentId,
      child: LevelCorrectionScope(
        enrollmentId: target.enrollmentId,
        onSettled: widget.onLevelCorrectionSettled,
        // Le fond des autres pages (dégradé, halos, motif kuba) ; la feuille
        // reste centrée à 880 par son propre cadre.
        child: AppPageBackground(
          width: PageContentWidth.wide,
          selectableText: true,
          appBar: EnrollmentJourneyAppBar(
            modeLabel: widget.modeLabel,
            studentDisplayName: StudentFileFacts.fullName(detail.studentDetail),
            currentStep: 0,
            totalSteps: EnrollmentWizardStep.values.length,
            showStepIndicator: false,
            // Sous 620, le nom et la photo sont en grand dans le bandeau
            // juste dessous : la barre ne garde que le sur-titre (Q6).
            showStudentName: !narrow,
            onExitRequested: widget.onClose,
            avatar: narrow ? null : enrollmentPhotoAvatar(detail),
            action: EnrollmentConsultationActions(
              candidate: candidate,
              offersSuspension: widget.offersSuspension,
              offersSheet: widget.offersSheet,
              onReedit: null,
              levelCorrection: widget.offersLevelCorrection
                  ? consultationLevelCorrectionSubject(widget.local, levels)
                  : null,
              levels: levels,
            ),
          ),
          bottomNavigationBar: StudentFileFooter(
            onClose: widget.onClose,
            onEditAll: onEdit == null
                ? null
                : () => onEdit(EnrollmentWizardStep.personalInfo),
            sheet: sheet,
          ),
          child: StudentFileSheetFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DuplicateStudentRemapBanner(
                  enrollmentId: target.enrollmentId,
                  onRemapped: widget.onLevelCorrectionSettled,
                ),
                ConsultationSuspendedBanner(candidate: candidate),
                LevelCorrectionBanner(levelName: levelNameResolver(levels)),
                BlocBuilder<
                  EnrollmentSuspensionStatusCubit,
                  EnrollmentSuspensionStatusState
                >(
                  builder: (context, status) => StudentFileSheet(
                    detail: detail,
                    yearContext: yearContext,
                    today: DateTime.now(),
                    arrears: _arrears,
                    onEdit: onEdit,
                    suspendedOn: status.isSuspended
                        ? status.period?.suspendedAt
                        : null,
                    pendingSync: isUnsyncedLocalWrite(
                      widget.local.enrollment.syncState,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // La vue dossier porte moins d'actions en haut que l'assistant : leurs
    // libellés tiennent dès 760 (spec §4.1).
    final labelled = EnrollmentJourneyActionLabels(
      minWidth: AppBreakpoints.enrollmentDossierFooterFullMin,
      child: page,
    );
    return charges == null
        ? labelled
        : BlocProvider.value(value: charges, child: labelled);
  }
}
