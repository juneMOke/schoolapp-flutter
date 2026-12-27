import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// La Fiche individuelle tenue dans l'adresse : `?vue=an`, `?mois=2026-09`,
/// `categorie`, `profil`, `tri` (et `sens` s'il est inversé), `agent` pour la
/// fenêtre ouverte. Les valeurs par défaut laissent l'adresse nue ; la
/// recherche n'y va pas.
class HrFicheLocation extends StatefulWidget {
  static const viewParam = 'vue';
  static const yearValue = 'an';
  static const monthParam = 'mois';
  static const categoryParam = 'categorie';
  static const profileParam = 'profil';
  static const sortParam = 'tri';
  static const orderParam = 'sens';
  static const ascendingValue = 'asc';
  static const descendingValue = 'desc';
  static const agentParam = 'agent';

  final HrPresenceProfilesState state;
  final HrPresenceProfilesCubit cubit;
  final Widget child;

  const HrFicheLocation({
    super.key,
    required this.state,
    required this.cubit,
    required this.child,
  });

  /// Les paramètres qui ouvrent la fenêtre d'un agent — ceux d'une ancienne
  /// adresse de page d'agent.
  static Map<String, String> openingParams({
    required String agentId,
    required bool yearly,
    String? month,
  }) => {
    if (yearly) viewParam: yearValue,
    if (!yearly && month != null && month.isNotEmpty) monthParam: month,
    agentParam: agentId,
  };

  @override
  State<HrFicheLocation> createState() => _HrFicheLocationState();
}

class _HrFicheLocationState extends State<HrFicheLocation> {
  /// Fenêtre ouverte, passer d'un agent ou d'un mois à l'autre remplace
  /// l'adresse : Précédent ferme la fenêtre, il ne la rembobine pas.
  bool _inWindow = false;

  @override
  void didUpdateWidget(covariant HrFicheLocation oldWidget) {
    super.didUpdateWidget(oldWidget);
    _inWindow =
        oldWidget.state.openAgent != null && widget.state.openAgent != null;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cubit = widget.cubit;
    final open = state.openAgent;
    final monthInYear = open != null && !open.annual;
    return LocationParamsSync(
      current: {
        HrFicheLocation.viewParam: state.yearly
            ? HrFicheLocation.yearValue
            : null,
        HrFicheLocation.monthParam: state.yearly
            ? (monthInYear ? state.month : null)
            : (state.isCurrentMonth ? null : state.month),
        HrFicheLocation.categoryParam: state.category?.name,
        HrFicheLocation.profileParam: state.profile?.name,
        HrFicheLocation.sortParam: state.sort == HrProfileSort.name
            ? null
            : state.sort.name,
        HrFicheLocation.orderParam: state.ascending == state.sort.ascendingFirst
            ? null
            : state.ascending
            ? HrFicheLocation.ascendingValue
            : HrFicheLocation.descendingValue,
        HrFicheLocation.agentParam: open?.id,
      },
      quietKeys: _inWindow
          ? const {HrFicheLocation.agentParam, HrFicheLocation.monthParam}
          : const {},
      onLocation: (values) => unawaited(
        cubit.applyLocation(
          yearly:
              values[HrFicheLocation.viewParam] == HrFicheLocation.yearValue,
          month: values[HrFicheLocation.monthParam],
          category: _byName(
            StaffCategory.values,
            values[HrFicheLocation.categoryParam],
          ),
          profile: _byName(
            PresenceProfile.values,
            values[HrFicheLocation.profileParam],
          ),
          sort:
              _byName(
                HrProfileSort.values,
                values[HrFicheLocation.sortParam],
              ) ??
              HrProfileSort.name,
          ascending: switch (values[HrFicheLocation.orderParam]) {
            HrFicheLocation.ascendingValue => true,
            HrFicheLocation.descendingValue => false,
            _ => null,
          },
          agentId: values[HrFicheLocation.agentParam],
        ),
      ),
      child: widget.child,
    );
  }

  /// Une valeur inconnue (lien tronqué) vaut le défaut.
  static T? _byName<T extends Enum>(List<T> values, String? name) =>
      name == null ? null : values.where((v) => v.name == name).firstOrNull;
}
