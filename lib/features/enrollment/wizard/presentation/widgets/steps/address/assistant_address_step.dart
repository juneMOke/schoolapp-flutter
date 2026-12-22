import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/address/address_form_content.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/address/address_cascade.dart';

/// Étape 2 · Adresse (facultative) : la cascade v1 (district, commune,
/// quartier, complément), sans bouton d'enregistrement — le brouillon suit.
class AssistantAddressStep extends StatefulWidget {
  const AssistantAddressStep({super.key});

  @override
  State<AssistantAddressStep> createState() => _AssistantAddressStepState();
}

class _AssistantAddressStepState extends State<AssistantAddressStep> {
  late final AssistantCubit _cubit;
  late final TextEditingController _complement;
  AddressGeoCatalog? _catalog;
  bool _catalogLoading = true;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AssistantCubit>();
    _complement = TextEditingController(text: _cubit.state.form.address.address)
      ..addListener(_complementChanged);
    _load();
  }

  Future<void> _load() async {
    try {
      final catalog = await AddressGeoCatalog.load();
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _catalogLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _catalogLoading = false);
    }
  }

  void _complementChanged() {
    final a = _cubit.state.form.address;
    if (a.address != _complement.text) {
      _cubit.updateAddress(a.copyWith(address: _complement.text));
    }
  }

  @override
  void dispose() {
    _complement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssistantCubit, AssistantState>(
      buildWhen: (a, b) => a.form.address != b.form.address,
      builder: (context, state) {
        final a = state.form.address;
        final cascade = AddressCascade(_catalog);
        void choose(int level, String? v) =>
            _cubit.updateAddress(cascade.choose(a, level, v));
        return AddressFormContent(
          cityValue: a.city,
          districtValue: a.district,
          municipalityValue: a.municipality,
          neighborhoodValue: cascade.neighborhoodDisplay(a),
          cityOptions: cascade.cities(a),
          districtOptions: cascade.districts(a),
          municipalityOptions: cascade.municipalities(a),
          neighborhoodOptions: cascade.neighborhoods(a),
          onCityChanged: (v) => choose(0, v),
          onDistrictChanged: (v) => choose(1, v),
          onMunicipalityChanged: (v) => choose(2, v),
          onNeighborhoodChanged: (v) => choose(3, v),
          cityErrorText: null,
          districtErrorText: null,
          municipalityErrorText: null,
          addressErrorText: null,
          additionalAddressController: _complement,
          showInlineSaveButton: false,
          isLoading: false,
          isCatalogLoading: _catalogLoading,
          canSave: false,
          onSave: () {},
          plainLabels: true,
          guided: true,
        );
      },
    );
  }
}
