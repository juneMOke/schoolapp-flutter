import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/enrollment_stepper_flow_bloc.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/enrollment_stepper_flow_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_step_controller.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_stepper_state_helper.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info_step.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';

/// Section 4 en modification : l'étape Tuteurs v1, comme dans l'assistant
/// (recherche d'un parent connu, nouveau tuteur, numéros R-D2 / R-D3,
/// tuteur principal). Elle n'écrit rien elle-même : ses tuteurs sont remis
/// au cubit du dossier, qui les relit à l'écran à chaque « Enregistrer ».
/// Aucun tuteur enregistré ne se retire (le serveur ne détache pas, contrat
/// F3) ; une carte commencée ici, oui. Sans tuteur, une
/// carte vierge s'ouvre avec « Rattacher un parent existant » · « Saisir un
/// nouveau tuteur ».
class DossierGuardiansForm extends StatefulWidget {
  final LocalEnrollmentDetail detail;

  const DossierGuardiansForm({super.key, required this.detail});

  static const _flowIndex = 0;

  @override
  State<DossierGuardiansForm> createState() => _DossierGuardiansFormState();
}

class _DossierGuardiansFormState extends State<DossierGuardiansForm> {
  late final DossierEditCubit _cubit = context.read<DossierEditCubit>();
  late final List<ParentSummary> _initial = widget.detail.parents
      .map(_summaryOf)
      .toList(growable: false);
  final _controller = EnrollmentStepSubmitController();
  final _step = GlobalKey<GuardianInfoStepState>();
  final _flow = EnrollmentStepperFlowBloc(
    totalSteps: 1,
    initialStepStates: const {
      DossierGuardiansForm._flowIndex: StepFormState(valid: true),
    },
  );

  @override
  void initState() {
    super.initState();
    _cubit.bindGuardians(_pull);
  }

  @override
  void dispose() {
    _cubit.unbindGuardians(_pull);
    _flow.close();
    super.dispose();
  }

  /// La saisie à l'écran ; non touchée, aucun tuteur à réécrire.
  DossierGuardiansReport _pull() {
    final step = _step.currentState;
    if (step == null) return _cubit.state.guardians;
    final snapshot = step.snapshot(revealIssues: true);
    return DossierGuardiansReport(
      valid: snapshot.valid,
      dirty: snapshot.touched,
      drafts: snapshot.touched ? snapshot.drafts : null,
    );
  }

  void _onFlow(EnrollmentStepperFlowState flow) {
    final s = flow.stateOf(DossierGuardiansForm._flowIndex);
    _cubit.guardiansReported(valid: s.valid, dirty: s.dirty);
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _flow,
    child: BlocListener<EnrollmentStepperFlowBloc, EnrollmentStepperFlowState>(
      listener: (_, flow) => _onFlow(flow),
      child: WizardFieldsGridScope(
        threeColumnMin: AppBreakpoints.asstFormGridThreeColMin,
        child: GuardianInfoStep(
          key: _step,
          parentDetails: _initial,
          studentId: widget.detail.student.id,
          enrollmentId: widget.detail.enrollment.id,
          showInlineSaveButton: false,
          flowStepIndex: DossierGuardiansForm._flowIndex,
          stepController: _controller,
          startWithBlankGuardian: true,
          onDraftsSubmitted: _cubit.guardiansSubmitted,
          allowRemoval: false,
          numbered: true,
        ),
      ),
    ),
  );

  static ParentSummary _summaryOf(LocalParent p) => ParentSummary(
    id: p.id,
    firstName: p.firstName,
    lastName: p.lastName,
    surname: p.surname,
    identificationNumber: p.identificationNumber ?? '',
    phoneNumber: p.phoneNumber,
    email: p.email ?? '',
    relationshipType: RelationshipType.fromString(p.relationshipType.apiValue),
    emergencyContact: p.emergencyContact,
    secondaryPhones: p.secondaryPhones,
    primaryGuardian: p.primaryGuardian,
  );
}
