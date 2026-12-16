import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/date_only_json_helper.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_draft_event.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/widgets/enrollment_draft_step_save_listener.dart';
import 'package:school_app_flutter/features/enrollment/presentation/constants/enrollment_form_defaults.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_step_controller.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_catalog.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/personal_info_step_body.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_detail.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/enrollment_stepper_flow_bloc.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/enrollment_stepper_flow_event.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_stepper_state_helper.dart';

class PersonalInfoStep extends StatefulWidget {
  final StudentDetail studentDetail;
  final String enrollmentId;

  /// Année scolaire courante (requise par l'écriture d'identité du brouillon NEW).
  final String academicYearId;

  /// Fiche santé déjà portée par le dossier. Elle vit sur l'INSCRIPTION, pas
  /// sur l'élève — mais se saisit ici, avec le reste de ce qui décrit l'enfant.
  /// En réinscription, elle arrive du dossier N-1 par le seed : le guichet la
  /// relit, la corrige au besoin, et elle repart avec l'agrégat.
  final String? medicalNotes;

  final bool showInlineSaveButton;
  final int? flowStepIndex;
  final VoidCallback? onRefreshRequested;
  final bool isEditable;
  final EnrollmentDetailIntent detailIntent;
  final EnrollmentDetailPolicy detailPolicy;
  final EnrollmentStepSubmitController? stepController;

  const PersonalInfoStep({
    super.key,
    required this.studentDetail,
    required this.enrollmentId,
    this.academicYearId = '',
    this.medicalNotes,
    this.showInlineSaveButton = true,
    this.flowStepIndex,
    this.onRefreshRequested,
    this.isEditable = true,
    required this.detailIntent,
    required this.detailPolicy,
    this.stepController,
  });

  @override
  State<PersonalInfoStep> createState() => PersonalInfoStepState();
}

class PersonalInfoStepState extends State<PersonalInfoStep> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _surnameController;
  late final TextEditingController _birthPlaceController;
  late final TextEditingController _medicalNotesController;

  String _initialFirstName = '';
  String _initialLastName = '';
  String _initialSurname = '';
  String _initialBirthPlace = '';
  String _initialMedicalNotes = '';
  String _initialNationality = '';
  Gender? _initialGender;
  DateTime? _initialDate;

  late Gender _selectedGender;
  late String _selectedNationality;
  DateTime? _selectedDate;
  bool _isDirty = false;
  bool _isValid = false;
  bool _showValidationHints = false;
  bool _isSaving = false;
  bool _isHydratingFromDetail = false;
  // Vrai entre le dispatch d'une écriture locale (NEW) et son état terminal :
  // filtre les états du brouillon issus de la ré-hydratation.
  bool _awaitingDraftSave = false;

  bool get canSubmit => _isValid && _isDirty;
  bool get isDirty => _isDirty;
  bool get isValid => _isValid;
  StepFormState get _stepState =>
      StepFormState(dirty: _isDirty, valid: _isValid, saving: _isSaving);

  void _emitStepState() {
    final state = _stepState;
    final flowStepIndex = widget.flowStepIndex;
    if (flowStepIndex != null && mounted) {
      context.read<EnrollmentStepperFlowBloc>().add(
        EnrollmentStepperStepStateReported(
          step: flowStepIndex,
          stepState: state,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _surnameController = TextEditingController();
    _birthPlaceController = TextEditingController();
    _medicalNotesController = TextEditingController();

    _initializeFromStudent(widget.studentDetail);
    _applySearchPrefill();

    _firstNameController.addListener(_onTextFieldChanged);
    _lastNameController.addListener(_onTextFieldChanged);
    _surnameController.addListener(_onTextFieldChanged);
    _birthPlaceController.addListener(_onTextFieldChanged);
    _medicalNotesController.addListener(_onTextFieldChanged);

    _recomputeFormState(notifyParent: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _emitStepState();
    });

    widget.stepController?.bind(submitForm);
  }

  /// Nouvelle inscription ouverte depuis une recherche (I9, A10) : les noms
  /// saisis remplissent les champs encore vides, à vérifier puis enregistrer.
  void _applySearchPrefill() {
    final intent = widget.detailIntent;
    if (!intent.hasPrefill) return;
    void fill(TextEditingController c, String value) {
      if (c.text.trim().isEmpty && value.isNotEmpty) c.text = value;
    }

    fill(_lastNameController, intent.prefillLastName);
    fill(_surnameController, intent.prefillSurname);
    fill(_firstNameController, intent.prefillFirstName);
  }

  void _onTextFieldChanged() {
    if (_isHydratingFromDetail) return;
    _recomputeFormState();
    if (_showValidationHints) {
      setState(() {
        if (_isValid) {
          _showValidationHints = false;
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant PersonalInfoStep oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.stepController != widget.stepController) {
      oldWidget.stepController?.unbind(submitForm);
      widget.stepController?.bind(submitForm);
    }

    if (oldWidget.studentDetail != widget.studentDetail) {
      _initializeFromStudent(widget.studentDetail);
      _isSaving = false;
      _recomputeFormState(notifyParent: false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _emitStepState();
      });
    }
  }

  void _initializeFromStudent(StudentDetail student) {
    _isHydratingFromDetail = true;
    try {
      _firstNameController.text = student.firstName;
      _lastNameController.text = student.lastName;
      _surnameController.text = student.surname;
      _birthPlaceController.text = _resolveBirthPlaceOrDefault(
        student.birthPlace,
      );
      _selectedNationality = _resolveNationalityOrDefault(student.nationality);
      _selectedGender = student.gender;
      _selectedDate = _formatSelectedDate(student);
      _medicalNotesController.text = widget.medicalNotes ?? '';
    } finally {
      _isHydratingFromDetail = false;
    }

    _initialFirstName = student.firstName.trim();
    _initialLastName = student.lastName.trim();
    _initialSurname = student.surname.trim();
    _initialBirthPlace = student.birthPlace.trim();
    _initialNationality = _selectedNationality.trim();
    _initialGender = student.gender;
    _initialDate = _formatSelectedDate(student);
    _initialMedicalNotes = _medicalNotesController.text.trim();
  }

  /// Lieu de naissance : « Kinshasa » par défaut sur un formulaire ÉDITABLE
  /// dont la valeur est vide (nouveau dossier). L'ancrage `_initialBirthPlace`
  /// reste la valeur persistée (vide) → le défaut compte comme une saisie à
  /// enregistrer, jamais comme un état déjà sauvegardé. Consultation lecture
  /// seule : la valeur affichée reste fidèle au dossier (pas de défaut).
  String _resolveBirthPlaceOrDefault(String rawBirthPlace) {
    if (!widget.isEditable) return rawBirthPlace;
    if (rawBirthPlace.trim().isNotEmpty) return rawBirthPlace;
    return EnrollmentFormDefaults.birthPlace;
  }

  String _resolveNationalityOrDefault(String? rawNationality) {
    final trimmed = rawNationality?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    return NationalityCatalog.defaultNationality;
  }

  void _markCurrentAsSavedSnapshot() {
    _initialFirstName = _firstNameController.text.trim();
    _initialLastName = _lastNameController.text.trim();
    _initialSurname = _surnameController.text.trim();
    _initialBirthPlace = _birthPlaceController.text.trim();
    _initialNationality = _selectedNationality.trim();
    _initialGender = _selectedGender;
    _initialDate = _selectedDate;
    _initialMedicalNotes = _medicalNotesController.text.trim();
  }

  void _recomputeFormState({bool notifyParent = true}) {
    // Prénom facultatif (R2) : il ne conditionne plus l'étape.
    final validNow =
        _lastNameController.text.trim().isNotEmpty &&
        _surnameController.text.trim().isNotEmpty &&
        _birthPlaceController.text.trim().isNotEmpty &&
        _selectedNationality.trim().isNotEmpty &&
        _selectedDate != null;

    final dirtyNow =
        _firstNameController.text.trim() != _initialFirstName ||
        _lastNameController.text.trim() != _initialLastName ||
        _surnameController.text.trim() != _initialSurname ||
        _birthPlaceController.text.trim() != _initialBirthPlace ||
        _selectedNationality.trim() != _initialNationality ||
        _selectedGender != _initialGender ||
        _selectedDate != _initialDate ||
        _medicalNotesController.text.trim() != _initialMedicalNotes;

    if (_isValid != validNow) {
      _isValid = validNow;
    }
    if (_isDirty != dirtyNow) {
      _isDirty = dirtyNow;
    }
    if (notifyParent) {
      _emitStepState();
    }
  }

  void _onSavingChanged(bool saving) {
    if (_isSaving == saving) return;
    _isSaving = saving;
    _emitStepState();
  }

  DateTime? _formatSelectedDate(StudentDetail student) {
    try {
      return DateOnlyJsonHelper.fromJson(student.dateOfBirth);
    } catch (_) {}

    return null;
  }

  @override
  void dispose() {
    widget.stepController?.unbind(submitForm);
    _firstNameController.removeListener(_onTextFieldChanged);
    _lastNameController.removeListener(_onTextFieldChanged);
    _surnameController.removeListener(_onTextFieldChanged);
    _birthPlaceController.removeListener(_onTextFieldChanged);
    _medicalNotesController.removeListener(_onTextFieldChanged);
    _firstNameController.dispose();
    _lastNameController.dispose();
    _surnameController.dispose();
    _birthPlaceController.dispose();
    _medicalNotesController.dispose();
    super.dispose();
  }

  List<String> _buildValidationErrors(AppLocalizations l10n) {
    final errors = <String>[];
    final lastName = _lastNameController.text.trim();
    final surname = _surnameController.text.trim();
    final birthPlace = _birthPlaceController.text.trim();
    final nationality = _selectedNationality.trim();

    if (lastName.isEmpty) {
      errors.add(l10n.requiredFieldError(l10n.lastName));
    }
    if (surname.isEmpty) {
      errors.add(l10n.requiredFieldError(l10n.surname));
    }
    if (_selectedDate == null) {
      errors.add(l10n.requiredFieldError(l10n.dateOfBirth));
    }
    if (birthPlace.isEmpty) {
      errors.add(l10n.requiredFieldError(l10n.birthPlace));
    }
    if (nationality.isEmpty) {
      errors.add(l10n.requiredFieldError(l10n.nationality));
    }

    return errors;
  }

  String? _fieldErrorFor(
    String value,
    String fieldLabel,
    AppLocalizations l10n,
    bool showValidation,
  ) {
    if (!showValidation || value.trim().isNotEmpty) {
      return null;
    }
    return l10n.requiredFieldError(fieldLabel);
  }

  String? _dateErrorFor(AppLocalizations l10n, bool showValidation) {
    if (!showValidation || _selectedDate != null) {
      return null;
    }
    return l10n.requiredFieldError(l10n.dateOfBirth);
  }

  void _onNationalityChanged(String? value) {
    final nextValue = value?.trim() ?? '';
    if (nextValue.isEmpty || nextValue == _selectedNationality) {
      return;
    }
    setState(() => _selectedNationality = nextValue);
    _recomputeFormState();
    if (_showValidationHints && _isValid) {
      setState(() => _showValidationHints = false);
    }
  }

  String _toIsoDate(DateTime? date) {
    if (date == null) return widget.studentDetail.dateOfBirth;
    return DateOnlyJsonHelper.toJson(date);
  }

  void submitForm() {
    _onSave(context);
  }

  void _onSave(BuildContext context) {
    if (!widget.isEditable) return;
    final l10n = AppLocalizations.of(context)!;
    if (!_isValid) {
      final reasons = _buildValidationErrors(l10n);
      setState(() => _showValidationHints = true);
      AppSnackBar.showValidationErrors(
        context,
        title: l10n.personalInfoValidationReasonsTitle,
        reasons: reasons,
      );
      return;
    }
    if (!_isDirty) return;

    // Toute édition écrit l'étape Identité dans le brouillon local — le
    // dispatch de création serveur a été retiré avec la convergence
    // offline-first (l'agrégat part en un flush à la validation).
    _dispatchDraftIdentity();
  }

  void _dispatchDraftIdentity() {
    _awaitingDraftSave = true;
    _onSavingChanged(true);
    context.read<EnrollmentOfflineBloc>().add(
      SaveDraftIdentityRequested(
        enrollmentId: widget.enrollmentId,
        studentId: widget.studentDetail.id,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        surname: _surnameController.text.trim(),
        gender: _selectedGender.name.toUpperCase(),
        dateOfBirth: _toIsoDate(_selectedDate),
        birthPlace: _birthPlaceController.text.trim(),
        nationality: _selectedNationality.trim(),
        // Matricule jamais porté par l'étape : null est ignoré par l'écriture
        // préservante (le matricule seedé RE reste intact).
        matriculationNumber: null,
        // Type/statut par ORIGINE (ex. RE_ENROLLMENT/IN_PROGRESS,
        // PRE_ENROLLMENT/PRE_REGISTERED) : un re-save d'identité ne doit
        // jamais requalifier un brouillon seedé.
        enrollmentType: widget.detailPolicy.draftEnrollmentType,
        status: widget.detailPolicy.draftStatus,
        academicYearId: widget.academicYearId,
        schoolLevelId: null,
        schoolLevelGroupId: null,
        enrollmentDate: DateOnlyJsonHelper.toJson(DateTime.now()),
        // Toujours envoyée — chaîne vide comprise. C'est ce qui rend la fiche
        // EFFAÇABLE : `null` voudrait dire « je n'en parle pas » et laisserait
        // en place ce que le guichet vient justement de retirer.
        medicalNotes: _medicalNotesController.text.trim(),
      ),
    );
  }

  void _onDraftSaved() {
    _awaitingDraftSave = false;
    _markCurrentAsSavedSnapshot();
    _recomputeFormState();
    _onSavingChanged(false);
    if (_showValidationHints) {
      setState(() => _showValidationHints = false);
    }
    AppSnackBar.showSuccess(
      context,
      AppLocalizations.of(context)!.personalInfoSaveSuccess,
    );
    widget.onRefreshRequested?.call();
  }

  void _onDraftError(String message) {
    _awaitingDraftSave = false;
    _onSavingChanged(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showValidation = _showValidationHints || (_isDirty && !_isValid);

    return EnrollmentDraftStepSaveListener(
      enabled: true,
      isAwaiting: () => _awaitingDraftSave,
      onSaved: _onDraftSaved,
      onError: _onDraftError,
      child: PersonalInfoStepBody(
        studentDetail: widget.studentDetail,
        firstNameController: _firstNameController,
        lastNameController: _lastNameController,
        surnameController: _surnameController,
        birthPlaceController: _birthPlaceController,
        medicalNotesController: _medicalNotesController,
        selectedNationality: _selectedNationality,
        nationalityOptions: NationalityCatalog.withOptionalSelection(
          _selectedNationality,
        ),
        selectedGender: _selectedGender,
        selectedDate: _selectedDate,
        onNationalityChanged: _onNationalityChanged,
        onGenderChanged: (g) {
          if (g != null) {
            setState(() => _selectedGender = g);
            _recomputeFormState();
          }
        },
        onDateChanged: (date) {
          setState(() => _selectedDate = date);
          _recomputeFormState();
          if (_showValidationHints && _isValid) {
            setState(() => _showValidationHints = false);
          }
        },
        onSave: _onSave,
        enrollmentId: widget.enrollmentId,
        showInlineSaveButton: widget.showInlineSaveButton,
        canSave: canSubmit,
        isEditable: widget.isEditable,
        firstNameError: null,
        lastNameError: _fieldErrorFor(
          _lastNameController.text,
          l10n.lastName,
          l10n,
          showValidation,
        ),
        surnameError: _fieldErrorFor(
          _surnameController.text,
          l10n.surname,
          l10n,
          showValidation,
        ),
        birthPlaceError: _fieldErrorFor(
          _birthPlaceController.text,
          l10n.birthPlace,
          l10n,
          showValidation,
        ),
        nationalityError: showValidation && _selectedNationality.trim().isEmpty
            ? l10n.requiredFieldError(l10n.nationality)
            : null,
        dateOfBirthError: _dateErrorFor(l10n, showValidation),
      ),
    );
  }
}
