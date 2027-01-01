import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/address/address_unknown_cascade.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// La cascade ville → district → commune → quartier de la v1, sans état :
/// options de chaque niveau et effet d'un choix sur les niveaux du dessous.
/// « Inconnu(e) » à un niveau rend inconnus tous ceux du dessous.
class AddressCascade {
  final AddressGeoCatalog? catalog;

  const AddressCascade(this.catalog);

  String? _city(AssistantAddress a) =>
      catalog == null ? a.city : catalog!.resolveCity(a.city);

  String? _district(AssistantAddress a) {
    final city = _city(a);
    return catalog == null || city == null
        ? a.district
        : catalog!.resolveDistrict(city, a.district);
  }

  String? _municipality(AssistantAddress a) {
    final city = _city(a), district = _district(a);
    return catalog == null || city == null || district == null
        ? a.municipality
        : catalog!.resolveMunicipality(city, district, a.municipality);
  }

  List<String> cities(AssistantAddress a) => AddressUnknownCascade.options(
    catalog?.cityOptions(include: a.city?.trim()) ?? _single(a.city),
  );

  List<String> districts(AssistantAddress a) {
    final city = _city(a);
    return AddressUnknownCascade.options(
      catalog == null || city == null
          ? _single(a.district)
          : catalog!.districtsForCity(city, include: a.district?.trim()),
      parent: a.city,
    );
  }

  List<String> municipalities(AssistantAddress a) {
    final city = _city(a), district = _district(a);
    return AddressUnknownCascade.options(
      catalog == null || city == null || district == null
          ? _single(a.municipality)
          : catalog!.municipalitiesForDistrict(
              city,
              district,
              include: a.municipality?.trim(),
            ),
      parent: a.district,
    );
  }

  List<String> neighborhoods(AssistantAddress a) {
    final city = _city(a), district = _district(a), m = _municipality(a);
    return AddressUnknownCascade.options(
      catalog == null || city == null || district == null || m == null
          ? _single(a.neighborhood)
          : catalog!.neighborhoodsForMunicipality(
              city,
              district,
              m,
              include: neighborhoodDisplay(a),
            ),
      parent: a.municipality,
    );
  }

  String? neighborhoodDisplay(AssistantAddress a) {
    final city = _city(a), district = _district(a), m = _municipality(a);
    final value = a.neighborhood;
    if (value == null ||
        catalog == null ||
        city == null ||
        district == null ||
        m == null ||
        AddressUnknown.matches(value)) {
      return value;
    }
    return catalog!.neighborhoodDisplayFromName(city, district, m, value);
  }

  /// Le choix fait au niveau [level] (0 ville … 3 quartier).
  AssistantAddress choose(AssistantAddress a, int level, String? value) {
    if (AddressUnknown.matches(value)) {
      const u = AddressUnknown.value;
      return a.copyWith(
        city: level <= 0 ? u : a.city,
        district: level <= 1 ? u : a.district,
        municipality: level <= 2 ? u : a.municipality,
        neighborhood: u,
      );
    }
    final v = value?.trim();
    return switch (level) {
      0 => a.copyWith(
        city: v,
        district: '',
        municipality: '',
        neighborhood: '',
      ),
      1 => a.copyWith(district: v, municipality: '', neighborhood: ''),
      2 => a.copyWith(municipality: v, neighborhood: ''),
      _ => a.copyWith(neighborhood: _neighborhoodName(a, v ?? '')),
    };
  }

  String _neighborhoodName(AssistantAddress a, String display) {
    final city = _city(a), district = _district(a), m = _municipality(a);
    return catalog == null || city == null || district == null || m == null
        ? display
        : catalog!.neighborhoodNameFromDisplay(city, district, m, display);
  }

  static List<String> _single(String? v) =>
      (v ?? '').trim().isEmpty ? const [] : [v!.trim()];
}
