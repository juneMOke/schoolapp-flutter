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
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_scaffold.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/dossier_sections.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_navigation_helper.dart';

/// Inscriptions ▸ Dossier d'un élève v2 (page 3/3), plein écran.
///
/// Lot « lecture » : carte, « À compléter », sections, historique, actions.
/// Le lot « modification » branche [onEdit] / [onEditAll] et [formFor] ;
/// sans eux, les boutons « Modifier » sont posés (selon les droits) mais
/// inertes.
class DossierPage extends StatefulWidget {
  final String enrollmentId;

  /// Le cubit à utiliser (tests, banc) ; sinon celui du conteneur.
  final DossierCubit? cubit;

  /// « Modifier » d'une section (I1, I4) — branché par le lot suivant.
  final ValueChanged<DossierSection>? onEdit;

  /// « Modifier le dossier » (I3) — branché par le lot suivant.
  final VoidCallback? onEditAll;
  final DossierFormBuilder? formFor;

  /// Le jour de l'école (âge) ; aujourd'hui par défaut.
  final DateTime Function()? today;

  /// Les droits imposés (tests) ; sinon lus de la session.
  final DossierRights? rights;

  const DossierPage({
    super.key,
    required this.enrollmentId,
    this.cubit,
    this.onEdit,
    this.onEditAll,
    this.formFor,
    this.today,
    this.rights,
  });

  @override
  State<DossierPage> createState() => _DossierPageState();
}

class _DossierPageState extends State<DossierPage> {
  late final DossierCubit _cubit =
      widget.cubit ??
      (getIt.isRegistered<DossierCubit>()
          ? getIt<DossierCubit>()
          : DossierCubit(getIt<DossierRepository>()));
  final _scroll = ScrollController();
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
    super.dispose();
  }

  void _close() => EnrollmentNavigationHelper.leaveWizardToListing(context);

  /// I4, M6 : défile jusqu'à la section, puis l'ouvre.
  Future<void> _openGap(DossierGap gap) async {
    final section = gap.section;
    final target = _sectionKeys[section]?.currentContext;
    if (target != null) {
      await Scrollable.ensureVisible(
        target,
        duration: etReduceMotion(context) ? Duration.zero : AppMotion.layout,
        curve: AppMotion.outCurve,
      );
    }
    if (!mounted) return;
    widget.onEdit?.call(section);
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
      child: Focus(
        autofocus: true,
        child: BlocBuilder<DossierCubit, DossierState>(
          builder: (context, state) => DossierScaffold(
            state: state,
            today: (widget.today ?? DateTime.now)(),
            controller: _scroll,
            sectionKeys: _sectionKeys,
            onClose: _close,
            onRetry: _cubit.reload,
            onEdit: widget.onEdit ?? (_) {},
            onEditAll: widget.onEditAll ?? () {},
            onGap: _openGap,
            formFor: widget.formFor,
            rights: widget.rights,
          ),
        ),
      ),
    ),
  );
}
