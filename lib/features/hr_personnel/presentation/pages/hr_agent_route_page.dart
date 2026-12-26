import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_loading.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_file_notice.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/home/presentation/widget/off_shell_top_bar.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_agent_page.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/states/staff_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// La fiche d'un agent ouverte par son adresse (`/home/{sousMenu}/{agentId}`).
///
/// L'agent est **toujours relu** dans le fichier local, même ouvert depuis la
/// liste : Suivant du navigateur rejoue la navigation, et un agent passé à
/// l'ouverture reviendrait tel qu'il était. Un agent absent fait tirer les
/// flux une fois avant de se dire introuvable — une tablette neuve n'a
/// peut-être pas encore descendu le fichier ; hors ligne, c'est le réseau qui
/// manque, et la page le dit.
class HrAgentRoutePage extends StatefulWidget {
  final String subMenuId;

  /// `null` : une fiche neuve ([HrAgentRoutePage.create]).
  final String? agentId;

  /// Mots d'une recherche restée vide, pour préremplir une fiche neuve.
  final String prefill;

  /// Prévient l'écran qui a ouvert la fiche, à sa disparition.
  final VoidCallback? onClosed;
  final DateTime Function() now;

  const HrAgentRoutePage({
    super.key,
    required this.subMenuId,
    required String this.agentId,
    this.onClosed,
    this.now = DateTime.now,
  }) : prefill = '';

  /// Une fiche neuve, à son adresse (`…/nouveau`) : le fichier n'est relu
  /// que pour les doublons. Une fois l'agent écrit, l'adresse devient la
  /// sienne — F5 rouvre l'agent, pas un formulaire vide.
  const HrAgentRoutePage.create({
    super.key,
    required this.subMenuId,
    this.prefill = '',
    this.onClosed,
    this.now = DateTime.now,
  }) : agentId = null;

  @override
  State<HrAgentRoutePage> createState() => _HrAgentRoutePageState();
}

enum _Lookup { loading, found, missing, failure }

/// L'agent relu, et le reste du fichier pour les
/// doublons.
typedef _Agent = ({
  StaffMember? member,
  List<StaffMember> others,
  String today,
});

class _HrAgentRoutePageState extends State<HrAgentRoutePage> {
  late final StaffSnapshotSource _source = getIt<StaffSnapshotSource>();
  _Lookup _lookup = _Lookup.loading;
  _Agent? _agent;
  Failure? _failure;

  /// L'agent que la page montre déjà : son adresse vient d'elle.
  String? _adoptedId;

  @override
  void initState() {
    super.initState();
    HrFileNotice.opening();
    unawaited(_resolve());
  }

  /// Une adresse changée à la main (ou par l'historique) garde la même page :
  /// sans relecture, elle montrerait — et modifierait — l'agent d'avant.
  @override
  void didUpdateWidget(HrAgentRoutePage old) {
    super.didUpdateWidget(old);
    if (widget.agentId == old.agentId || widget.agentId == _adoptedId) return;
    _adoptedId = null;
    _agent = null;
    _lookup = _Lookup.loading;
    unawaited(_resolve());
  }

  @override
  void dispose() {
    widget.onClosed?.call();
    super.dispose();
  }

  Future<void> _resolve() async {
    if (_lookup != _Lookup.loading) setState(() => _lookup = _Lookup.loading);
    if (await _read()) return;
    final asked = widget.agentId;
    await _source.pull();
    if (!mounted || asked != widget.agentId) return;
    if (await _read()) return;
    final online = await getIt<ConnectivityService>().isOnline();
    if (!mounted || asked != widget.agentId) return;
    setState(() {
      if (online) {
        _lookup = _Lookup.missing;
      } else {
        _failure = const NetworkFailure('Aucune connexion.');
        _lookup = _Lookup.failure;
      }
    });
  }

  /// Vrai quand la lecture a tranché (agent trouvé, ou base illisible), ou
  /// quand l'adresse a changé entre-temps : la lecture suivante s'en charge.
  Future<bool> _read() async {
    final asked = widget.agentId;
    final result = await _source.read();
    if (!mounted || asked != widget.agentId) return true;
    return result.fold(
      (failure) {
        setState(() {
          _failure = failure;
          _lookup = _Lookup.failure;
        });
        return true;
      },
      (snapshot) {
        final agent = _agentFrom(snapshot);
        if (agent == null) return false;
        setState(() {
          _agent = agent;
          _lookup = _Lookup.found;
        });
        return true;
      },
    );
  }

  _Agent? _agentFrom(StaffFileSnapshot snapshot) {
    final today = HrPersonnelCubit.dayOf(widget.now());
    if (widget.agentId == null) {
      return (member: null, others: snapshot.members, today: today);
    }
    final member = snapshot.members
        .where((m) => m.id == widget.agentId)
        .firstOrNull;
    if (member == null) return null;
    return (member: member, others: snapshot.members, today: today);
  }

  /// L'agent créé prend son adresse, à la place de `…/nouveau` — comme celui
  /// dont la fiche repart sous un autre identifiant — sans nouvelle entrée d'historique ni nouvelle page : la fiche reste montée.
  void _adoptAddress(String memberId) {
    _adoptedId = memberId;
    if (!mounted || GoRouter.maybeOf(context) == null) return;
    final extra = GoRouterState.of(context).extra;
    // Rien n'est quitté : la saisie restée à l'écran (un contrat à renvoyer)
    // ne doit pas faire demander si l'on abandonne.
    RouteExitGuard.releaseOnce(context);
    Router.neglect(
      context,
      () => context.replace(
        AppRoutesNames.hrPersonnelAgentPath(
          subMenuId: widget.subMenuId,
          agentId: memberId,
        ),
        extra: extra,
      ),
    );
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutesNames.homeSubMenuPath(widget.subMenuId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final agent = _agent;
    if (_lookup == _Lookup.found && agent != null) {
      return StaffAgentPage(
        member: agent.member,
        others: agent.others,
        today: agent.today,
        prefill: widget.prefill,
        onAddress: _adoptAddress,
      );
    }

    // La sortie reste offerte pendant la lecture et le tirage.
    if (_lookup == _Lookup.loading || _lookup == _Lookup.found) {
      return StaffAgentLoading(
        creating: widget.agentId == null,
        onBack: _leave,
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final bar = OffShellTopBar(
      eyebrow: l10n.hrPersonnelEyebrow,
      title: widget.subMenuId == MenuConstants.hrPersonnelDashboardId
          ? l10n.subMenuDashboard
          : l10n.subMenuHrPersonnelFile,
      backTooltip: l10n.staffActionBack,
      shellSubMenuId: widget.subMenuId,
    );
    return AppPageBackground(
      appBar: bar,
      child: switch (_lookup) {
        _Lookup.failure => StaffResultsErrorState(
          failure: _failure,
          onRetry: () => unawaited(_resolve()),
        ),
        _ => EteeloEmptyResult(
          label: l10n.hrAgentNotFoundTitle,
          description: l10n.hrAgentNotFoundMessage,
          medallionIcon: Icons.person_search_outlined,
          fullWidthCard: true,
          primaryAction: EteeloButton.primary(
            label: l10n.hrAgentNotFoundAction,
            icon: Icons.arrow_back,
            onPressed: _leave,
            fullWidth: false,
          ),
        ),
      },
    );
  }
}
