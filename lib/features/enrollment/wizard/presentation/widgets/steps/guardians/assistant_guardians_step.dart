import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_draft_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/enrollment_stepper_flow_bloc.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/enrollment_stepper_flow_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_step_controller.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info_step.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_stepper_state_helper.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_step_hooks.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';

/// Étape 5 · Tuteurs (facultative) : l'étape v1 telle quelle — recherche
/// d'un parent connu, nouveau tuteur, R-D2 / R-D3, numéro principal.
///
/// Elle rapporte sa validité par un `EnrollmentStepperFlowBloc` local ; une
/// fiche en cours s'enregistre avant « Continuer » (sinon on resterait sur
/// une saisie perdue), puis les tuteurs sont relus pour l'aperçu.
class AssistantGuardiansStep extends StatefulWidget {
  final AssistantStepHooks hooks;

  const AssistantGuardiansStep({super.key, required this.hooks});

  static const _flowIndex = 0;

  @override
  State<AssistantGuardiansStep> createState() => _AssistantGuardiansStepState();
}

class _AssistantGuardiansStepState extends State<AssistantGuardiansStep> {
  late final AssistantCubit _cubit;
  late final List<ParentSummary> _initial;
  final _controller = EnrollmentStepSubmitController();
  final _flow = EnrollmentStepperFlowBloc(
    totalSteps: 1,
    initialStepStates: const {
      AssistantGuardiansStep._flowIndex: StepFormState(valid: true),
    },
  );
  StepFormState _state = const StepFormState(valid: true);
  Completer<bool>? _saving;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AssistantCubit>();
    _initial = _cubit.state.guardians.map(_summaryOf).toList(growable: false);
    widget.hooks.register(_beforeNext);
  }

  @override
  void dispose() {
    widget.hooks.unregister(_beforeNext);
    _flow.close();
    super.dispose();
  }

  Future<bool> _beforeNext() async {
    // Rien à enregistrer, ou une fiche invalide : le cubit juge et montre
    // ce qui manque. Seul l'échec d'un enregistrement retient ici.
    if (!_state.dirty || !_state.valid) return true;
    final done = _saving = Completer<bool>();
    _controller.submitForm();
    return done.future;
  }

  void _onFlow(EnrollmentStepperFlowState flow) {
    _state = flow.stateOf(AssistantGuardiansStep._flowIndex);
    _cubit.guardiansReported(valid: _state.valid, dirty: _state.dirty);
  }

  void _onOffline(EnrollmentOfflineState s) {
    if (s is EnrollmentDraftStepSaved) {
      unawaited(_cubit.guardiansSaved());
      _saving?.complete(true);
      _saving = null;
    } else if (s is EnrollmentDraftError ||
        s is EnrollmentDraftGuardianPhoneConflict) {
      _saving?.complete(false);
      _saving = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _flow,
      child: MultiBlocListener(
        listeners: [
          BlocListener<EnrollmentStepperFlowBloc, EnrollmentStepperFlowState>(
            listener: (_, flow) => _onFlow(flow),
          ),
          BlocListener<EnrollmentOfflineBloc, EnrollmentOfflineState>(
            listener: (_, s) => _onOffline(s),
          ),
        ],
        child: GuardianInfoStep(
          parentDetails: _initial,
          studentId: _cubit.state.studentId,
          enrollmentId: _cubit.state.enrollmentId,
          showInlineSaveButton: false,
          flowStepIndex: AssistantGuardiansStep._flowIndex,
          stepController: _controller,
          startWithBlankGuardian: true,
          announceSave: false,
          numbered: true,
        ),
      ),
    );
  }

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
