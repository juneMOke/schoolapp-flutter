import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_window_location_sync.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// La Fiche individuelle tenue dans l'adresse : `?vue=an`, `?mois=2026-09`,
/// `categorie`, `profil`, `tri` (et `sens` s'il est inversé), `agent` pour la
/// fenêtre ouverte. Les valeurs par défaut laissent l'adresse nue ; la
/// recherche n'y va pas.
class HrFicheLocation extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final open = state.openAgent;
    final monthInYear = open != null && !open.annual;
    return HrWindowLocationSync(
      agentKey: agentParam,
      monthKey: monthParam,
      current: {
        viewParam: state.yearly ? yearValue : null,
        monthParam: state.yearly
            ? (monthInYear ? state.month : null)
            : (state.isCurrentMonth ? null : state.month),
        categoryParam: state.category?.name,
        profileParam: state.profile?.name,
        sortParam: state.sort == HrProfileSort.name ? null : state.sort.name,
        orderParam: state.ascending == state.sort.ascendingFirst
            ? null
            : state.ascending
            ? ascendingValue
            : descendingValue,
        agentParam: open?.id,
      },
      onLocation: (values) => unawaited(
        cubit.applyLocation(
          yearly: values[viewParam] == yearValue,
          month: values[monthParam],
          category: _byName(StaffCategory.values, values[categoryParam]),
          profile: _byName(PresenceProfile.values, values[profileParam]),
          sort:
              _byName(HrProfileSort.values, values[sortParam]) ??
              HrProfileSort.name,
          ascending: switch (values[orderParam]) {
            ascendingValue => true,
            descendingValue => false,
            _ => null,
          },
          agentId: values[agentParam],
        ),
      ),
      child: child,
    );
  }

  /// Une valeur inconnue (lien tronqué) vaut le défaut.
  static T? _byName<T extends Enum>(List<T> values, String? name) =>
      name == null ? null : values.where((v) => v.name == name).firstOrNull;
}
