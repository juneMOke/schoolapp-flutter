import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/navigation/dossier_route.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_leave_dialog.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_leave_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de la modification (I1 à I4, I8, R8) : ouvrir, annuler,
/// enregistrer, sortir — la fenêtre de sortie dès qu'une section touchée
/// serait perdue, rien sinon.
class DossierEditFlow {
  final BuildContext Function() _context;
  final DossierEditCubit cubit;
  final DossierView? Function() _view;

  /// La classe de l'élève, pour la carte de la fenêtre de sortie.
  final String? Function() _levelName;
  final String enrollmentId;

  /// Faux en fenêtre (R15) : l'adresse reste celle de l'écran de dessous.
  final bool writesAddress;

  DossierEditFlow({
    required BuildContext Function() context,
    required this.cubit,
    required DossierView? Function() view,
    required String? Function() levelName,
    required this.enrollmentId,
    this.writesAddress = true,
  }) : _context = context,
       _view = view,
       _levelName = levelName;

  DossierEditState get _s => cubit.state;

  /// « Modifier » d'une section, ligne « À compléter » (I1, I4). Une autre
  /// section ouverte seule et modifiée demande d'abord.
  Future<void> open(DossierSection section) async {
    if (_s.saving) return;
    final other = _s.single;
    if (other != null && other != section && _s.dirty.contains(other)) {
      if (!await ask(DossierLeaveKind.cancelOne, [other])) return;
      if (_s.saving) return;
      cubit.cancel(other);
    }
    cubit.open(section);
    _syncAddress();
  }

  /// « Modifier le dossier » (I3).
  void openAll() {
    if (_s.saving) return;
    cubit.openAll();
    _syncAddress();
  }

  /// « Annuler » d'une section (I2, R8).
  Future<void> cancel(DossierSection section) async {
    if (_s.saving) return;
    if (_s.dirty.contains(section) &&
        !await ask(DossierLeaveKind.cancelOne, [section])) {
      return;
    }
    cubit.cancel(section);
    _syncAddress();
  }

  /// « Annuler » de la barre sombre (R6, R8).
  Future<void> cancelAll() async {
    if (_s.saving) return;
    if (_s.hasChanges && !await ask(DossierLeaveKind.cancelAll, _s.dirty)) {
      return;
    }
    cubit.cancelAll();
    _syncAddress();
  }

  Future<void> save(DossierSection section) async {
    await cubit.save(section);
    _syncAddress();
  }

  Future<void> saveAll() async {
    await cubit.saveAll();
    _syncAddress();
  }

  /// La sortie (←, ×, Échap, retour système, Précédent) : `true` pour
  /// quitter. Rien de touché : on part sans question.
  Future<bool> mayLeave() async {
    if (!_s.hasChanges) return true;
    final leave = await ask(DossierLeaveKind.leave, _s.dirty);
    if (leave) cubit.cancelAll();
    return leave;
  }

  Future<bool> ask(DossierLeaveKind kind, List<DossierSection> touched) async {
    final context = _context();
    final view = _view();
    if (!context.mounted || view == null) return false;
    final l10n = AppLocalizations.of(context)!;
    final texts = DossierTexts(l10n);
    final student = view.detail.student;
    return DossierLeaveDialog.show(
      context,
      kind: kind,
      touched: touched,
      student: DossierLeaveStudent(
        initials: DossierTexts.studentInitials(student),
        name: DossierTexts.studentName(student),
        detail: [
          texts.orDash(view.detail.displayMatricule),
          ?_levelName(),
        ].join(' · '),
      ),
    );
  }

  /// La dernière adresse écrite dans le navigateur.
  String? _shown;

  /// Q2 : la section ouverte seule tient dans l'adresse (`?section=`) ; un
  /// rafraîchissement la rouvre. Seule l'adresse du navigateur change,
  /// remplacée, jamais empilée : un `replace` du routeur abandonnerait
  /// l'attente du `push` qui a ouvert le dossier (go_router 17 lui donne une
  /// nouvelle complétion) — la liste ne se relirait plus au retour.
  void _syncAddress() {
    if (!writesAddress) return;
    final context = _context();
    if (!context.mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final shown = router.routeInformationProvider.value;
    final location = DossierRoute.location(enrollmentId, section: _s.single);
    if ((_shown ?? shown.uri.toString()) == location) return;
    _shown = location;
    // L'état du routeur reste celui de l'entrée (Précédent / Suivant la
    // restaurent telle qu'ouverte) ; un état non encodé ne part pas.
    final state = shown.state;
    unawaited(
      SystemNavigator.routeInformationUpdated(
        uri: Uri.parse(location),
        state: state is Map ? state : null,
        replace: true,
      ),
    );
  }
}
