import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_pending_text.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_error_spot.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/navigation/discard_changes_confirmation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_agent_announcer.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_scaffold.dart';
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

  /// Une matière tapée attend d'être rangée.
  bool _typing = false;
  final GlobalKey _bodyKey = GlobalKey(debugLabel: 'staff-agent-body');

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

  /// Les pièces que la fiche n'a pas pu recevoir : quitter la page les perd.
  List<String> get _unfiled =>
      context.read<StaffDossierCubit>().state.unfiledLabels;

  /// Quitter la page perdrait-il quelque chose ?
  bool get _wouldLose =>
      _typing ||
      context.read<StaffAgentCubit>().hasChanges ||
      _unfiled.isNotEmpty;

  /// Une création se garde en brouillon ou s'abandonne ; une modification se
  /// perd ou se poursuit. [leavesPage] : la page part avec la réponse.
  Future<bool> _confirmExit({bool leavesPage = true}) async {
    if (_asking) return false;
    _asking = true;
    try {
      final cubit = context.read<StaffAgentCubit>();
      await _settle();
      if (!mounted) return false;
      if (cubit.state.isCreating) return await _confirmCreationExit(cubit);
      final unfiled = leavesPage ? _unfiled : const <String>[];
      final l10n = AppLocalizations.of(context)!;
      final leaves = await confirmDiscardChanges(
        context,
        message: [
          if (cubit.hasChanges || unfiled.isEmpty) l10n.staffDiscardMessage,
          if (unfiled.isNotEmpty)
            l10n.hrAgentLeaveUnfiled(unfiled.length, unfiled.join(', ')),
        ].join('\n'),
      );
      if (leaves) await cubit.forgetContractDraft();
      return leaves;
    } finally {
      _asking = false;
    }
  }

  Future<bool> _confirmCreationExit(StaffAgentCubit cubit) async {
    final choice = await StaffLeaveDialog.show(
      context,
      replacesDraft: cubit.state.draftStatus == StaffDraftStatus.offered,
    );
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
  }

  /// Retour, Échap, « Annuler », « Fermer » : une modification revient à la
  /// consultation, le reste quitte la page.
  Future<void> _leave() async {
    final cubit = context.read<StaffAgentCubit>();
    if (cubit.state.saving) return;
    await _settle();
    if (!mounted) return;
    final editing = cubit.state.isEditable && !cubit.state.isCreating;
    if (editing ? cubit.hasChanges : _wouldLose) {
      final leaves = await _confirmExit(leavesPage: !editing);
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
  Future<void> _settle() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.value();
  }

  Future<void> _settled(
    FutureOr<void> Function(StaffAgentCubit cubit) act,
  ) async {
    final cubit = context.read<StaffAgentCubit>();
    await _settle();
    if (!cubit.isClosed) await act(cubit);
  }

  /// Un geste qui peut être refusé : s'il l'est, le premier champ à corriger
  /// vient à l'œil et prend le focus.
  Future<void> _attempt(
    FutureOr<void> Function(StaffAgentCubit cubit) act,
  ) async {
    await _settled(act);
    if (!mounted) return;
    final state = context.read<StaffAgentCubit>().state;
    if (!state.visibleErrorSteps.contains(state.step)) return;
    // La section fautive se peint, puis remonte en haut : on passe après.
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    final body = _bodyKey.currentContext;
    if (body != null && body.mounted) StaffErrorSpot.reveal(body);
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
        builder: (context, state) => NotificationListener<StaffPendingText>(
          onNotification: (pending) {
            if (pending.waiting != _typing) {
              setState(() => _typing = pending.waiting);
            }
            return true;
          },
          child: RouteExitGuard(
            // Une écriture en vol retient la page : quittée, elle fermerait le
            // cubit avant que le contrat ne se pose à la suite de la fiche.
            isBusy: () => cubit.state.saving,
            hasUnsavedWork: () => _wouldLose,
            confirmExit: _confirmExit,
            child: Builder(
              builder: (guardContext) {
                _guardContext = guardContext;
                return PopScope(
                  canPop:
                      !state.saving &&
                      !_wouldLose &&
                      (state.isCreating || !state.isEditable),
                  onPopInvokedWithResult: (didPop, _) {
                    if (!didPop) unawaited(_leave());
                  },
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.escape): () =>
                          unawaited(_leave()),
                    },
                    // Un champ quitté rend le focus à cette portée, pas à la
                    // route au-dessus : Échap s'entend toujours.
                    child: FocusScope(
                      child: StaffAgentScaffold(
                        state: state,
                        today: widget.today,
                        catalog: _catalog,
                        bodyKey: _bodyKey,
                        hasChanges: cubit.hasChanges,
                        onEdit: () => unawaited(cubit.startEdit()),
                        onLeave: () => unawaited(_leave()),
                        onStep: (step) =>
                            unawaited(_settled((c) => c.goTo(step))),
                        onPrevious: () =>
                            unawaited(_settled((c) => c.previous())),
                        onNext: () => unawaited(_attempt((c) => c.next())),
                        onSave: () => unawaited(_attempt((c) => c.save())),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
