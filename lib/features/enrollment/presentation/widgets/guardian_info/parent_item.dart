import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_card_header.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_numbered_header.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_link_existing_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_phones_field.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_alerts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_phones.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_probe.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef ParentItemStateChanged =
    void Function(String parentId, ParentItemFormState state);
typedef ParentItemValueChanged =
    void Function(String parentId, ParentItemValue value);

class ParentItem extends StatefulWidget {
  final ParentSummary parent;
  final bool isPrimary;
  final bool isExpanded;
  final VoidCallback? onToggleExpanded;
  final ValueChanged<bool?>? onPrimaryChanged;
  final bool isEmergencyContact;
  final ValueChanged<bool?>? onEmergencyContactChanged;
  final ParentItemStateChanged? onFormStateChanged;
  final ParentItemValueChanged? onValueChanged;
  final VoidCallback? onRemoveRequested;
  final bool isEditable;

  /// Ouvre la recherche d'une fiche parent existante POUR CETTE CARTE — la
  /// fiche choisie la remplace. `null` masque le bandeau d'appel (carte non
  /// éditable, ou déjà rattachée).
  final VoidCallback? onLinkExistingRequested;

  /// true si ce tuteur a été rattaché via "Rechercher un parent" cette
  /// session — verrouille les champs d'identité (voir [GuardianFieldsGrid]).
  final bool identityLocked;

  /// Numéros des AUTRES tuteurs de l'élève : R13 vaut aussi entre deux
  /// tuteurs d'un même dossier.
  final List<String> otherGuardianPhones;

  /// Sonde des parents connus (R13, R15) ; `null` = pas de sonde.
  final ParentItemProbe? probe;

  /// « Rattacher sa fiche » depuis une alerte : la fiche [LocalParent]
  /// remplace cette carte.
  final ValueChanged<LocalParent>? onLinkParentRequested;

  /// Rang de la carte (« Tuteur 1 ») : habillage de l'assistant v2.2 ;
  /// `null` garde la carte d'origine.
  final int? number;

  const ParentItem({
    super.key,
    required this.parent,
    required this.isPrimary,
    this.number,
    required this.isExpanded,
    this.onToggleExpanded,
    this.onPrimaryChanged,
    this.isEmergencyContact = false,
    this.onEmergencyContactChanged,
    this.onFormStateChanged,
    this.onValueChanged,
    this.onRemoveRequested,
    this.onLinkExistingRequested,
    this.isEditable = true,
    this.identityLocked = false,
    this.otherGuardianPhones = const [],
    this.probe,
    this.onLinkParentRequested,
  });

  @override
  State<ParentItem> createState() => _ParentItemState();
}

class _ParentItemState extends State<ParentItem> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _surnameController;
  late final TextEditingController _emailController;
  late final ParentItemPhones _phones;

  late RelationshipType _selectedRelationshipType;
  late ParentItemValue _initialValue;
  bool _isHydratingFromParent = false;

  ParentItemProbeResult _probe = ParentItemProbeResult.empty;
  int _probeGeneration = 0;
  bool _homonymDismissed = false;

  @override
  void initState() {
    super.initState();
    final initial = ParentItemValue.fromParent(widget.parent);
    _firstNameController = TextEditingController(text: initial.firstName);
    _lastNameController = TextEditingController(text: initial.lastName);
    _surnameController = TextEditingController(text: initial.surname);
    _emailController = TextEditingController(text: initial.email);
    _phones = ParentItemPhones(
      initialPrimary: initial.phoneNumber,
      onChanged: _onFieldChanged,
    )..hydrate(initial.phoneNumber, initial.secondaryPhones);
    _initialValue = initial;
    _selectedRelationshipType = initial.relationshipType;
    for (final c in _textControllers) {
      c.addListener(_onFieldChanged);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _emitAll();
      _runProbe();
    });
  }

  List<TextEditingController> get _textControllers => [
    _firstNameController,
    _lastNameController,
    _surnameController,
    _emailController,
  ];

  @override
  void didUpdateWidget(covariant ParentItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parent != widget.parent) {
      _hydrate(widget.parent);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _emitAll();
        _runProbe();
      });
    } else if (oldWidget.otherGuardianPhones != widget.otherGuardianPhones) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _emitAll();
      });
    }
  }

  void _hydrate(ParentSummary parent) {
    _isHydratingFromParent = true;
    try {
      final initial = ParentItemValue.fromParent(parent);
      _firstNameController.text = initial.firstName;
      _lastNameController.text = initial.lastName;
      _surnameController.text = initial.surname;
      _emailController.text = initial.email;
      _phones.hydrate(initial.phoneNumber, initial.secondaryPhones);
      _initialValue = initial;
      _selectedRelationshipType = initial.relationshipType;
      _homonymDismissed = false;
    } finally {
      _isHydratingFromParent = false;
    }
  }

  ParentItemValue _currentValue() => ParentItemValue(
    firstName: _firstNameController.text,
    lastName: _lastNameController.text,
    surname: _surnameController.text,
    phoneNumber: _phones.primary.text,
    email: _emailController.text,
    relationshipType: _selectedRelationshipType,
    secondaryPhones: _phones.secondaryValues,
  );

  ParentItemAlerts _alerts(ParentItemValue value) => ParentItemAlerts(
    value: value,
    probe: widget.identityLocked ? ParentItemProbeResult.empty : _probe,
    otherGuardianPhones: widget.otherGuardianPhones,
    homonymDismissed: _homonymDismissed,
    initial: _initialValue,
  );

  ParentItemFormState _currentState() {
    final value = _currentValue();
    final changed = value.changedComparedTo(_initialValue);
    return ParentItemFormState(
      // R13/R14 bloquent l'étape tant qu'ils ne sont pas réglés.
      valid: value.isValidAgainst(_initialValue) && !_alerts(value).blocking,
      dirty: changed.values.any((v) => v),
      changedFields: changed,
    );
  }

  void _emitAll() {
    widget.onValueChanged?.call(widget.parent.id, _currentValue());
    widget.onFormStateChanged?.call(widget.parent.id, _currentState());
  }

  void _onFieldChanged() {
    if (_isHydratingFromParent) return;
    // Les erreurs des numéros se lisent au rendu : la carte se redessine à
    // chaque frappe, sans attendre que l'étape change d'état.
    if (mounted) setState(() {});
    _emitAll();
    _runProbe();
  }

  /// Sonde à chaque saisie ; seule la plus récente écrit (génération).
  Future<void> _runProbe() async {
    final probe = widget.probe;
    if (probe == null || widget.identityLocked) return;
    final generation = ++_probeGeneration;
    final result = await probe.run(
      parentId: widget.parent.id,
      value: _currentValue(),
    );
    if (!mounted || generation != _probeGeneration) return;
    setState(() => _probe = result);
    _emitAll();
  }

  void _onRelationshipChanged(RelationshipType value) {
    if (_selectedRelationshipType == value) return;
    setState(() => _selectedRelationshipType = value);
    _emitAll();
  }

  void _phonesGesture(void Function() gesture) => setState(gesture);

  @override
  void dispose() {
    for (final c in _textControllers) {
      c
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    _phones.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = _currentValue();
    final state = _currentState();
    final alerts = _alerts(value);
    final editable = widget.isEditable;
    final number = widget.number;
    final showLinkBanner =
        number == null &&
        editable &&
        !widget.identityLocked &&
        widget.onLinkExistingRequested != null;
    final linkParent = widget.onLinkParentRequested;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: widget.isExpanded ? AppColors.bleuArdoise : AppColors.border,
          width: widget.isExpanded && number == null ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (number != null)
            GuardianNumberedHeader(
              number: number,
              parent: widget.parent,
              isPrimary: widget.isPrimary,
              isEmergencyContact: widget.isEmergencyContact,
              isExpanded: widget.isExpanded,
              isComplete: state.valid,
              onToggle: widget.onToggleExpanded,
              onRemove: widget.onRemoveRequested,
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GuardianCardHeader(
                      parent: widget.parent,
                      isPrimary: widget.isPrimary,
                      isEmergencyContact: widget.isEmergencyContact,
                      isExpanded: widget.isExpanded,
                      isComplete: state.valid,
                      onToggle: widget.onToggleExpanded,
                    ),
                  ),
                  if (widget.onRemoveRequested != null)
                    IconButton(
                      onPressed: widget.onRemoveRequested,
                      tooltip: l10n.guardianDeleteAction,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                    ),
                ],
              ),
            ),
          if (widget.isExpanded) ...[
            Divider(
              height: 1,
              thickness: 1,
              indent: number == null ? AppSpacing.sm : 0,
              endIndent: number == null ? AppSpacing.sm : 0,
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?alerts.buildBanner(
                    context,
                    editable: editable,
                    onRemoveNumber: (phone) =>
                        _phonesGesture(() => _phones.removeNumber(phone)),
                    onLinkParent: linkParent,
                    onDismissHomonym: () =>
                        setState(() => _homonymDismissed = true),
                  ),
                  if (showLinkBanner) ...[
                    GuardianLinkExistingBanner(
                      onPressed: widget.onLinkExistingRequested,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  GuardianFieldsGrid(
                    firstNameController: _firstNameController,
                    lastNameController: _lastNameController,
                    surnameController: _surnameController,
                    phonesField: GuardianPhonesField(
                      primaryController: _phones.primary,
                      secondaryControllers: _phones.secondaries,
                      errors: alerts.phoneErrors(l10n),
                      readOnly: !editable || widget.identityLocked,
                      onAdd: () => _phonesGesture(_phones.add),
                      onRemoveSecondary: (i) =>
                          _phonesGesture(() => _phones.removeSecondary(i)),
                      onMakePrimary: (i) =>
                          _phonesGesture(() => _phones.makePrimary(i)),
                    ),
                    emailController: _emailController,
                    selectedRelationshipType: _selectedRelationshipType,
                    onRelationshipTypeChanged: _onRelationshipChanged,
                    isEditable: editable,
                    isPrimary: widget.isPrimary,
                    onPrimaryChanged: widget.onPrimaryChanged,
                    isEmergencyContact: widget.isEmergencyContact,
                    onEmergencyContactChanged: widget.onEmergencyContactChanged,
                    identityReadOnly: widget.identityLocked,
                    phonesLast: number != null,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
