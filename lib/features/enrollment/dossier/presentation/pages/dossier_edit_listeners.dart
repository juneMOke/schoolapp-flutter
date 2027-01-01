import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_edit_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les retours de la modification, hors rendu :
/// - le dossier relu nourrit la saisie des sections fermées ;
/// - à la première lecture, `?section=` défile jusqu'à sa section puis la
///   rouvre (Q2) ;
/// - un enregistrement réussi (M4) : message, annonce aux lecteurs d'écran
///   (Q14), puis défilement doux jusqu'à la section 60 ms après sa
///   fermeture ;
/// - un refus (R6) : retour à la première section fautive.
class DossierEditListeners extends StatefulWidget {
  final Map<DossierSection, GlobalKey> sectionKeys;

  /// La section à rouvrir à la première lecture ; `null` = aucune.
  final DossierSection? initialSection;
  final ValueChanged<DossierSection> onReopen;
  final Widget child;

  const DossierEditListeners({
    super.key,
    required this.sectionKeys,
    required this.onReopen,
    required this.child,
    this.initialSection,
  });

  @override
  State<DossierEditListeners> createState() => _DossierEditListenersState();
}

class _DossierEditListenersState extends State<DossierEditListeners> {
  bool _reopened = false;
  Timer? _scrollTimer;

  @override
  void dispose() {
    _scrollTimer?.cancel();
    super.dispose();
  }

  void _onView(BuildContext context, DossierState state) {
    final view = state.view;
    if (view == null) return;
    context.read<DossierEditCubit>().viewChanged(view);
    final section = widget.initialSection;
    if (_reopened || section == null) return;
    _reopened = true;
    // Après le rendu du dossier : la section existe, on peut y défiler.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onReopen(section);
    });
  }

  void _onSaved(BuildContext context, DossierEditState state) {
    final l10n = AppLocalizations.of(context)!;
    final message = DossierEditTexts.saved(l10n, state.saved);
    AppSnackBar.showSuccess(context, message);
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
    final first = state.saved.firstOrNull;
    if (first == null) return;
    _scrollTimer?.cancel();
    _scrollTimer = Timer(AppMotion.stagger, () => _scrollTo(first));
  }

  void _scrollTo(DossierSection section) {
    final target = widget.sectionKeys[section]?.currentContext;
    if (!mounted || target == null || !target.mounted) return;
    Scrollable.ensureVisible(
      target,
      duration: etReduceMotion(context) ? Duration.zero : AppMotion.layout,
      curve: AppMotion.outCurve,
    );
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<DossierCubit, DossierState>(
        listenWhen: (a, b) => a.view != b.view,
        listener: _onView,
      ),
      BlocListener<DossierEditCubit, DossierEditState>(
        listenWhen: (a, b) => a.savedTick != b.savedTick,
        listener: _onSaved,
      ),
      BlocListener<DossierEditCubit, DossierEditState>(
        listenWhen: (a, b) =>
            b.error != null && (a.attempt != b.attempt || a.error != b.error),
        listener: (_, state) => _scrollTo(state.error!.section),
      ),
    ],
    child: widget.child,
  );
}
