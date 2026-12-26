import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_field_error_semantics.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_field_messages.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_address_trail.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_read_value.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_synced_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 2 · Adresse — la cascade Ville → District → Commune → Quartier, sur
/// le référentiel partagé avec l'inscription.
///
/// Changer un niveau vide les niveaux inférieurs ; un niveau reste fermé tant
/// que son parent est vide. Le code postal se déduit du quartier : il se lit,
/// il ne se stocke pas.
class StaffAddressStep extends StatelessWidget {
  final StaffAgentState state;

  /// `null` tant que le référentiel se charge.
  final AddressGeoCatalog? catalog;
  final ValueChanged<StaffMemberDraft Function(StaffMemberDraft)> onChanged;

  const StaffAddressStep({
    super.key,
    required this.state,
    required this.catalog,
    required this.onChanged,
  });

  String get _city => state.draft.city.isEmpty
      ? AddressGeoCatalog.defaultCity
      : state.draft.city;

  /// Le quartier tel que le référentiel l'écrit, code postal compris.
  String? get _neighborhoodDisplay {
    final draft = state.draft;
    if (draft.neighborhood.isEmpty || catalog == null) return null;
    return catalog!.neighborhoodDisplayFromName(
      _city,
      draft.district,
      draft.municipality,
      draft.neighborhood,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = state.draft;
    final editable = state.isProfileEditable;
    final display = _neighborhoodDisplay;
    return StaffFormBlock(
      title: l10n.staffBlockAddress,
      subtitle: editable ? l10n.staffBlockAddressHint : null,
      icon: Icons.place_outlined,
      style: StaffStepStyle.of(1),
      children: [
        StaffFieldGrid(
          columns: 2,
          children: editable ? _inputs(l10n) : _read(l10n),
        ),
        if (display != null)
          StaffAddressTrail(
            neighborhoodDisplay: display,
            parts: [
              _city,
              draft.district,
              draft.municipality,
              draft.neighborhood,
            ],
          ),
      ],
    );
  }

  List<Widget> _read(AppLocalizations l10n) => [
    StaffReadValue(label: l10n.staffFieldCity, value: state.draft.city),
    StaffReadValue(label: l10n.staffFieldDistrict, value: state.draft.district),
    StaffReadValue(
      label: l10n.staffFieldMunicipality,
      value: state.draft.municipality,
    ),
    StaffReadValue(
      label: l10n.staffFieldNeighborhood,
      value: state.draft.neighborhood,
    ),
    StaffFieldSpan(
      span: 2,
      child: StaffReadValue(
        label: l10n.hrAgentAddressExtra,
        value: state.draft.address,
      ),
    ),
  ];

  static List<EteeloSelectItem<String>> _items(List<String> values) => [
    for (final value in values) EteeloSelectItem(value: value, label: value),
  ];

  List<Widget> _inputs(AppLocalizations l10n) {
    final draft = state.draft;
    final geo = catalog;
    final city = _city;
    final display = _neighborhoodDisplay;
    String? error(StaffField field) =>
        StaffFieldMessages.forField(l10n, state.visibleErrors, field);
    return [
      EteeloSelectInput<String>(
        label: l10n.staffFieldCity,
        value: city,
        items: _items(geo?.cityOptions(include: city) ?? [city]),
        onChanged: (v) => _change(
          city,
          v,
          (d) => d.copyWith(
            city: v ?? '',
            district: '',
            municipality: '',
            neighborhood: '',
          ),
        ),
      ),
      StaffFieldErrorSemantics(
        errorText: error(StaffField.district),
        child: EteeloSelectInput<String>(
          label: l10n.staffFieldDistrict,
          required: true,
          placeholder: l10n.hrAgentPickDistrict,
          value: draft.district.isEmpty ? null : draft.district,
          errorText: error(StaffField.district),
          items: _items(
            geo?.districtsForCity(city, include: draft.district) ?? const [],
          ),
          onChanged: (v) => _change(
            draft.district,
            v,
            (d) => d.copyWith(
              city: city,
              district: v ?? '',
              municipality: '',
              neighborhood: '',
            ),
          ),
        ),
      ),
      StaffFieldErrorSemantics(
        errorText: error(StaffField.municipality),
        child: EteeloSelectInput<String>(
          label: l10n.staffFieldMunicipality,
          required: true,
          enabled: draft.district.isNotEmpty,
          placeholder: draft.district.isEmpty
              ? l10n.staffPickDistrictFirst
              : l10n.hrAgentPickMunicipality,
          value: draft.municipality.isEmpty ? null : draft.municipality,
          errorText: error(StaffField.municipality),
          items: _items(
            draft.district.isEmpty || geo == null
                ? const []
                : geo.municipalitiesForDistrict(
                    city,
                    draft.district,
                    include: draft.municipality,
                  ),
          ),
          onChanged: (v) => _change(
            draft.municipality,
            v,
            (d) => d.copyWith(municipality: v ?? '', neighborhood: ''),
          ),
        ),
      ),
      StaffFieldErrorSemantics(
        errorText: error(StaffField.neighborhood),
        child: EteeloSelectInput<String>(
          label: l10n.staffFieldNeighborhood,
          required: true,
          enabled: draft.municipality.isNotEmpty,
          placeholder: draft.municipality.isEmpty
              ? l10n.staffPickMunicipalityFirst
              : l10n.hrAgentPickNeighborhood,
          value: display,
          errorText: error(StaffField.neighborhood),
          items: _items(
            GeoOptions.withCurrent(
              draft.municipality.isEmpty || geo == null
                  ? const []
                  : geo.neighborhoodsForMunicipality(
                      city,
                      draft.district,
                      draft.municipality,
                    ),
              display,
            ),
          ),
          onChanged: (picked) => onChanged(
            (d) => d.copyWith(
              neighborhood: picked == null || geo == null
                  ? ''
                  : geo.neighborhoodNameFromDisplay(
                      city,
                      d.district,
                      d.municipality,
                      picked,
                    ),
            ),
          ),
        ),
      ),
      StaffFieldSpan(
        span: 2,
        child: StaffSyncedTextInput(
          value: draft.address,
          label: l10n.hrAgentAddressExtra,
          placeholder: l10n.staffFieldAddressPlaceholder,
          onChanged: (v) => onChanged((d) => d.copyWith(address: v)),
        ),
      ),
    ];
  }

  /// Rechoisir la même valeur ne vide pas les niveaux du dessous.
  void _change(
    String current,
    String? picked,
    StaffMemberDraft Function(StaffMemberDraft) change,
  ) {
    if ((picked ?? '') != current) onChanged(change);
  }
}

/// Une valeur stockée que le référentiel ne propose plus reste affichée.
abstract final class GeoOptions {
  static List<String> withCurrent(List<String> options, String? current) {
    if (current == null || options.contains(current)) return options;
    return [current, ...options];
  }
}
