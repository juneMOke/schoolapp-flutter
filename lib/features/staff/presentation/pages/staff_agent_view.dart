import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_backdrop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_agent_announcer.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_discard_confirmation.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_body.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_footer.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_header.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_navigation.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_leave_dialog.dart';

/// Le corps de la page agent : en-tête, sections, contenu et pied. Lit les
/// cubits que `StaffAgentPage` fournit.
class StaffAgentView extends StatefulWidget {
  final String today;

  /// L'agent a une nouvelle adresse : il vient d'être créé, ou sa fiche est
  /// repartie sous un autre identifiant.
  final ValueChanged<String>? onAddress;

  const StaffAgentView({super.key, required this.today, this.onAddress});

  @override
  State<StaffAgentView> createState() => _StaffAgentViewState();
}

class _StaffAgentViewState extends State<StaffAgentView> {
  AddressGeoCatalog? _catalog;

  /// Le contexte sous la garde de la page : c'est elle, et nulle autre, que
  /// lève une sortie accordée.
  BuildContext? _guardContext;

  /// Une question de sortie est déjà à l'écran.
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCatalog());
  }

  Future<void> _loadCatalog() async {
    try {
      final catalog = await AddressGeoCatalog.load();
      if (!mounted) return;
      setState(() => _catalog = catalog);
    } catch (_) {
      // Référentiel illisible : les listes restent vides, la saisie en cours
      // n'est pas perdue.
    }
  }

  /// Une création se garde en brouillon ou s'abandonne ; une modification se
  /// perd ou se poursuit.
  Future<bool> _confirmExit() async {
    if (_asking) return false;
    _asking = true;
    try {
      final cubit = context.read<StaffAgentCubit>();
      if (!cubit.state.isCreating) return await confirmStaffDiscard(context);
      final choice = await StaffLeaveDialog.show(context);
      switch (choice) {
        case StaffLeaveChoice.keep:
          await cubit.keepDraftAndLeave();
          return true;
        case StaffLeaveChoice.discard:
          await cubit.abandonCreation();
          return true;
        case null:
          return false;
      }
    } finally {
      _asking = false;
    }
  }

  /// Retour, Échap, « Annuler », « Fermer » : une modification revient à la
  /// consultation, le reste quitte la page.
  Future<void> _leave() async {
    final cubit = context.read<StaffAgentCubit>();
    if (cubit.state.saving) return;
    final editing = cubit.state.isEditable && !cubit.state.isCreating;
    if (cubit.hasChanges) {
      final leaves = await _confirmExit();
      if (!mounted || !leaves) return;
    }
    if (editing) {
      cubit.cancelEdit();
      return;
    }
    // La question est posée : la sortie qui suit ne la repose pas.
    RouteExitGuard.release(_guardContext ?? context);
    Navigator.of(context).pop();
  }

  /// Le champ quitté range d'abord ce qu'on y tapait (une matière) : sur une
  /// tablette, toucher un bouton ne lui retire pas le focus.
  Future<void> _settled(void Function(StaffAgentCubit cubit) act) async {
    final cubit = context.read<StaffAgentCubit>();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.value();
    if (!cubit.isClosed) act(cubit);
  }

  void _adoptAddress(BuildContext context, StaffAgentState state) {
    final id = state.member?.id;
    if (id == null) return;
    unawaited(context.read<StaffDossierCubit>().load(id));
    widget.onAddress?.call(id);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StaffAgentCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<StaffAgentCubit, StaffAgentState>(
          listenWhen: (a, b) => a.noticeSeq != b.noticeSeq,
          listener: StaffAgentAnnouncer.agent,
        ),
        BlocListener<StaffAgentCubit, StaffAgentState>(
          listenWhen: (a, b) => a.member?.id != b.member?.id,
          listener: _adoptAddress,
        ),
        BlocListener<StaffDossierCubit, StaffDossierState>(
          listenWhen: (a, b) => a.outcomeSeq != b.outcomeSeq,
          listener: StaffAgentAnnouncer.dossier,
        ),
      ],
      child: BlocBuilder<StaffAgentCubit, StaffAgentState>(
        builder: (context, state) => RouteExitGuard(
          // Une écriture en vol retient la page : quittée, elle fermerait le
          // cubit avant que le contrat ne se pose à la suite de la fiche.
          isBusy: () => cubit.state.saving,
          hasUnsavedWork: () => cubit.hasChanges,
          confirmExit: _confirmExit,
          child: Builder(
            builder: (guardContext) {
              _guardContext = guardContext;
              return PopScope(
                canPop:
                    !state.saving &&
                    !cubit.hasChanges &&
                    (state.isCreating || !state.isEditable),
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) unawaited(_leave());
                },
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.escape): () =>
                        unawaited(_leave()),
                  },
                  child: _page(context, state, cubit),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _page(
    BuildContext context,
    StaffAgentState state,
    StaffAgentCubit cubit,
  ) {
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final low = height < AppBreakpoints.bannerCompactMaxHeight;
    final header = StaffAgentHeader(
      state: state,
      today: widget.today,
      onBack: () => unawaited(_leave()),
      onEdit: state.isEditable || !state.canEdit || state.saving
          ? null
          : () => unawaited(cubit.startEdit()),
    );
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Toujours une place, même vide : la section garde la sienne, et le
          // champ en saisie son focus, quand le clavier s'ouvre.
          if (low) const SizedBox.shrink() else header,
          Expanded(
            child: Stack(
              children: [
                StaffSectionBackdrop(step: state.step),
                const KubaPatternLayer(),
                StaffAgentBody(
                  state: state,
                  catalog: _catalog,
                  today: widget.today,
                  header: low ? header : null,
                  navigation: StaffAgentNavigation(
                    state: state,
                    today: widget.today,
                    onTap: cubit.goTo,
                  ),
                ),
              ],
            ),
          ),
          StaffAgentFooter(
            state: state,
            hasChanges: cubit.hasChanges,
            onPrevious: () => unawaited(_settled((c) => c.previous())),
            onNext: () => unawaited(_settled((c) => c.next())),
            onSave: () => unawaited(_settled((c) => unawaited(c.save()))),
            onLeave: () => unawaited(_leave()),
          ),
        ],
      ),
    );
  }
}
