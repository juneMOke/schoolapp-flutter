import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/address/address_form_content.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/address/address_cascade.dart';

/// Section 2 en modification : la cascade de l'assistant (ville, district,
/// commune, quartier, complément), sans bouton propre — « Enregistrer » est
/// dans le pied de la section.
class DossierAddressForm extends StatefulWidget {
  /// Le catalogue (tests) ; sinon chargé à l'ouverture.
  final AddressGeoCatalog? catalog;

  const DossierAddressForm({super.key, this.catalog});

  @override
  State<DossierAddressForm> createState() => _DossierAddressFormState();
}

class _DossierAddressFormState extends State<DossierAddressForm> {
  late final DossierEditCubit _cubit = context.read<DossierEditCubit>();
  late final TextEditingController _complement;
  late AddressGeoCatalog? _catalog = widget.catalog;
  late bool _catalogLoading = widget.catalog == null;

  @override
  void initState() {
    super.initState();
    _complement = TextEditingController(text: _cubit.state.address.address)
      ..addListener(_complementChanged);
    if (_catalogLoading) _load();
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
    final a = _cubit.state.address;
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
    return BlocBuilder<DossierEditCubit, DossierEditState>(
      buildWhen: (a, b) => a.address != b.address,
      builder: (context, state) {
        final a = state.address;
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
