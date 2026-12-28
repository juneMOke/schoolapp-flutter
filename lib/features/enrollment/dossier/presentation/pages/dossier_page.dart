import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_edit_flow.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/navigation/dossier_draft_redirect.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_edit_listeners.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_offers.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_page_parts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_scaffold.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_edit_forms.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/dossier_sections.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_navigation_helper.dart';

/// Inscriptions ▸ Dossier d'un élève v2 (page 3/3), plein écran.
///
/// Lecture : carte, « À compléter », sections, historique, actions.
/// Modification : une section (I1), « Modifier le dossier » (I3), les
/// lignes « À compléter » (I4) ; sortie gardée (R8, I8), y compris par
/// Précédent du navigateur (`RouteExitGuard`). [onEdit], [onEditAll] et
/// [formFor] remplacent la modification intégrée (tests de lecture).
class DossierPage extends StatefulWidget {
  final String enrollmentId;

  /// Le cubit à utiliser (tests, banc) ; sinon celui du conteneur.
  final DossierCubit? cubit;

  /// Le cubit de la modification (tests, banc) ; sinon celui du conteneur.
  final DossierEditCubit? editCubit;

  /// Q2 : la section ouverte dans l'adresse (`?section=`), rouverte à la
  /// première lecture si les droits le permettent.
  final DossierSection? initialSection;

  /// Remplace « Modifier » d'une section (I1, I4).
  final ValueChanged<DossierSection>? onEdit;

  /// Remplace « Modifier le dossier » (I3).
  final VoidCallback? onEditAll;
  final DossierFormBuilder? formFor;

  /// Le jour de l'école (âge) ; aujourd'hui par défaut.
  final DateTime Function()? today;

  /// Les droits imposés (tests) ; sinon lus de la session.
  final DossierRights? rights;

  /// Ouvert en fenêtre par-dessus un écran (R15, `StudentDossierWindow`) :
  /// sans flèche de retour ; ×, Échap et le retour système referment la
  /// fenêtre (après la question si une section est modifiée).
  final bool inWindow;

  /// La clé suit l'inscription : passer d'un dossier à un autre par la seule
  /// adresse rouvre la page, au lieu de garder l'élève précédent à l'écran.
  DossierPage({
    Key? key,
    required this.enrollmentId,
    this.cubit,
    this.editCubit,
    this.initialSection,
    this.onEdit,
    this.onEditAll,
    this.formFor,
    this.today,
    this.rights,
    this.inWindow = false,
  }) : super(key: key ?? ValueKey('dossier-$enrollmentId'));

  @override
  State<DossierPage> createState() => _DossierPageState();
}

class _DossierPageState extends State<DossierPage> {
  late final DossierCubit _cubit =
      widget.cubit ??
      (getIt.isRegistered<DossierCubit>()
          ? getIt<DossierCubit>()
          : DossierCubit(getIt<DossierRepository>()));
  late final DossierEditCubit _edit =
      widget.editCubit ??
      (getIt.isRegistered<DossierEditCubit>()
          ? getIt<DossierEditCubit>()
          : DossierEditCubit(_cubit.repository));
  late final DossierEditFlow _flow = DossierEditFlow(
    context: () => context,
    cubit: _edit,
    view: () => _cubit.state.view,
    levelName: _levelName,
    enrollmentId: widget.enrollmentId,
    writesAddress: !widget.inWindow,
  );
  final _scroll = ScrollController();
  bool _redirected = false;
  final _sectionKeys = {
    for (final s in DossierSection.values) s: GlobalKey(debugLabel: s.name),
  };

  @override
  void initState() {
    super.initState();
    // I1 : les noms des classes et des cycles viennent du contexte d'année ;
    // la page le demande elle-même s'il n'est pas là.
    final year = context.read<AcademicYearContextBloc>();
    if (year.state.context == null) {
      year.add(const AcademicYearContextRequested());
    }
    _cubit.open(widget.enrollmentId);
  }

  @override
  void dispose() {
    _scroll.dispose();
    if (widget.cubit == null) _cubit.close();
    if (widget.editCubit == null) _edit.close();
    super.dispose();
  }

  String? _levelName() {
    final view = _cubit.state.view;
    if (view == null) return null;
    return DossierFacts.of(
      view,
      today: DateTime.now(),
      year: context.read<AcademicYearContextBloc>().state.context,
    ).levelName;
  }

  bool get _canEdit {
    final view = _cubit.state.view;
    return (widget.rights ?? DossierRights.of(context)).canEdit &&
        (view == null || DossierOffers.edit(view));
  }

  /// ←, ×, Échap (I8) : la fenêtre de sortie si une section est touchée.
  Future<void> _close() async {
    if (_edit.state.saving || !await _flow.mayLeave()) return;
    if (!mounted) return;
    if (widget.inWindow) {
      Navigator.of(context).pop();
      return;
    }
    EnrollmentNavigationHelper.leaveWizardToListing(context);
  }

  void _openSection(DossierSection section) {
    final override = widget.onEdit;
    if (override != null) return override(section);
    if (_canEdit) _flow.open(section);
  }

  /// I4, M6, Q2 : défile jusqu'à la section, puis l'ouvre.
  Future<void> _scrollThenOpen(DossierSection section) async {
    await _reveal(section);
    if (!mounted) return;
    _openSection(section);
    // Une section du bas ne peut monter en haut qu'une fois son formulaire
    // déplié : fermée, la page n'est pas assez longue.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (!etReduceMotion(context)) {
      await Future<void>.delayed(AppMotion.layout);
    }
    if (mounted && _edit.state.isOpen(section)) await _reveal(section);
  }

  Future<void> _reveal(DossierSection section) async {
    final target = _sectionKeys[section]?.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: etReduceMotion(context) ? Duration.zero : AppMotion.layout,
      curve: AppMotion.outCurve,
    );
  }

  /// Un brouillon se reprend dans l'assistant, pas ici.
  void _onView(BuildContext context, DossierState state) {
    final view = state.view;
    if (_redirected || view == null || !DossierOffers.isDraft(view)) return;
    _redirected = true;
    DossierDraftRedirect.resume(context, view.detail.enrollment);
  }

  @override
  Widget build(BuildContext context) {
    final page = DossierEditListeners(
      sectionKeys: _sectionKeys,
      initialSection: widget.initialSection,
      onReopen: _scrollThenOpen,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
        child: Focus(
          autofocus: true,
          child: BlocConsumer<DossierCubit, DossierState>(
            listenWhen: (a, b) => a.view != b.view,
            listener: _onView,
            builder: (context, state) =>
                BlocBuilder<DossierEditCubit, DossierEditState>(
                  buildWhen: dossierPageRebuilds,
                  builder: (context, edit) => _scaffold(context, state, edit),
                ),
          ),
        ),
      ),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _cubit),
        BlocProvider.value(value: _edit),
      ],
      child: DossierExitGuard(
        edit: _edit,
        confirmExit: _flow.mayLeave,
        // En fenêtre, le retour système passe par la même sortie que ×.
        child: widget.inWindow
            ? PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) _close();
                },
                child: page,
              )
            : page,
      ),
    );
  }

  Widget _scaffold(
    BuildContext context,
    DossierState state,
    DossierEditState edit,
  ) {
    final layout = DossierLayout.ofContext(context);
    final single = edit.single;
    final barButtons = single != null && !layout.side;
    return DossierScaffold(
      state: state,
      today: (widget.today ?? DateTime.now)(),
      controller: _scroll,
      sectionKeys: _sectionKeys,
      onClose: _close,
      onRetry: _cubit.reload,
      onEdit: _openSection,
      onEditAll: widget.onEditAll ?? _flow.openAll,
      editing: edit.open.isNotEmpty,
      inWindow: widget.inWindow,
      onGap: (gap) => _scrollThenOpen(gap.section),
      rights: widget.rights,
      formFor:
          widget.formFor ??
          DossierEditForms(
            state: edit,
            barCarriesButtons: barButtons,
            onCancel: _flow.cancel,
            onSave: _flow.save,
          ),
      editBar: edit.all || barButtons
          ? DossierPageEditBar(
              edit: edit,
              layout: layout,
              flow: _flow,
              all: edit.all,
            )
          : null,
    );
  }
}
