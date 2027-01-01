import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/core/widgets/page_background_halos.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_body.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_gestures.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_offers.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_action_bars.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_actions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/banners/dossier_banners.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/dossier_sections.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/states/dossier_states.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/duplicate_student_remap_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_journey_app_bar.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_journey_pill_button.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/level_correction/consultation_level_correction.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/suspension/consultation_suspension.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/widgets/level_correction_action.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/widgets/level_correction_banner.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La coquille du dossier : barre du haut (sur-titre, nom, « Fiche
/// d'inscription » dès 900, ←/×), fond des pages, zone qui défile et barre
/// basse sous 976. Les gestes sont filtrés par les droits (Q1).
class DossierScaffold extends StatelessWidget {
  final DossierState state;
  final DateTime today;
  final ScrollController controller;
  final Map<DossierSection, GlobalKey> sectionKeys;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final ValueChanged<DossierSection> onEdit;
  final VoidCallback onEditAll;

  /// Une section (ou tout le dossier) est en modification.
  final bool editing;
  final ValueChanged<DossierGap> onGap;
  final DossierFormBuilder? formFor;
  final DossierRights? rights;

  /// La barre de la modification (lot « modification ») : elle remplace la
  /// barre basse des actions tant qu'une section est ouverte.
  final Widget? editBar;

  /// Ouvert en fenêtre (R15) : la croix seule, sans flèche de retour.
  final bool inWindow;

  const DossierScaffold({
    super.key,
    required this.state,
    required this.today,
    required this.controller,
    required this.sectionKeys,
    required this.onClose,
    required this.onRetry,
    required this.onEdit,
    required this.onEditAll,
    this.editing = false,
    required this.onGap,
    this.formFor,
    this.rights,
    this.editBar,
    this.inWindow = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = DossierLayout.ofContext(context);
    final year = context.watch<AcademicYearContextBloc>().state.context;
    final view = state.view;
    final facts = view == null
        ? null
        : DossierFacts.of(
            view,
            today: today,
            year: year,
            school: _school(context),
          );
    final actions = facts == null
        ? const DossierActions()
        : _actions(context, facts, year);
    final print = actions.onPrint;
    final Widget body = switch (state.phase) {
      DossierPhase.loading =>
        state.skeleton
            ? const _Padded(child: DossierSkeleton())
            : const SizedBox.shrink(),
      DossierPhase.error => DossierErrorState(
        failure: state.failure,
        onRetry: onRetry,
      ),
      DossierPhase.loaded => _loaded(context, facts!, layout, actions, year),
    };
    return Scaffold(
      backgroundColor: AppColors.pageBackgroundGradientEnd,
      appBar: EnrollmentJourneyAppBar(
        modeLabel: l10n.pdModeLabel,
        studentDisplayName: view == null
            ? ''
            : DossierTexts.studentName(view.detail.student),
        currentStep: 0,
        totalSteps: 1,
        showStepIndicator: false,
        showBackButton: !inWindow,
        onExitRequested: onClose,
        action: layout.sheetInTopBar && print != null
            ? EnrollmentJourneyPillButton(
                label: l10n.pdSheet,
                icon: Icons.print_outlined,
                onPressed: print,
              )
            : null,
      ),
      bottomNavigationBar:
          editBar ??
          (facts == null ||
                  layout.side ||
                  !DossierActionsPanel.offersAny(actions)
              ? null
              : DossierBottomBar(actions: actions, phone: layout.phone)),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.pageBackgroundGradientStart,
              AppColors.pageBackgroundGradientEnd,
            ],
          ),
        ),
        child: Stack(
          children: [
            const PageBackgroundHalos(),
            const KubaPatternLayer(),
            Positioned.fill(child: body),
          ],
        ),
      ),
    );
  }

  DossierActions _actions(
    BuildContext context,
    DossierFacts facts,
    AcademicYearContext? year,
  ) {
    final rights = this.rights ?? DossierRights.of(context);
    final gestures = DossierGestures(context, facts, onDone: onRetry);
    final view = facts.view;
    final canEdit = rights.canEdit && DossierOffers.edit(view);
    return DossierActions(
      editing: editing,
      onEdit: canEdit ? onEdit : null,
      onEditAll: canEdit ? onEditAll : null,
      onGap: canEdit ? onGap : null,
      onPrint: rights.canPrint && DossierOffers.sheet(view)
          ? () => gestures.printSheet(canPhoto: rights.canPhoto)
          : null,
      onOpenAttachment: gestures.openAttachment,
      classChange: rights.canChangeClass && DossierOffers.classChange(view)
          ? gestures.classChange(year)
          : null,
      onDeactivate: rights.canSuspend && DossierOffers.deactivate(view)
          ? gestures.deactivate
          : null,
      onReactivate: rights.canSuspend && DossierOffers.reactivate(view)
          ? gestures.reactivate
          : null,
      onRetryFees: onRetry,
    );
  }

  Widget _loaded(
    BuildContext context,
    DossierFacts facts,
    DossierLayout layout,
    DossierActions actions,
    AcademicYearContext? year,
  ) {
    final view = facts.view;
    final enrollmentId = view.detail.enrollment.id;
    final suspension = view.suspension;
    return ConsultationSuspensionScope(
      enrollmentId: enrollmentId,
      child: LevelCorrectionScope(
        enrollmentId: enrollmentId,
        onSettled: onRetry,
        child: DossierBody(
          facts: facts,
          layout: layout,
          actions: actions,
          controller: controller,
          sectionKeys: sectionKeys,
          formFor: formFor,
          banners: [
            DuplicateStudentRemapBanner(
              // Un nouveau refus serveur relit la sonde (B1).
              key: ValueKey(view.syncError),
              enrollmentId: enrollmentId,
              onRemapped: onRetry,
            ),
            LevelCorrectionBanner(
              levelName: levelNameResolver(
                levelOptionsFromAcademicYearContext(year),
              ),
            ),
            if (suspension != null)
              DossierDeactivatedBanner(
                suspension: suspension,
                onReactivate: actions.onReactivate,
              ),
            if (view.pendingSync || view.syncError != null)
              DossierSyncBanner(
                pending: view.pendingSync,
                error: view.syncError,
                // Le chemin d'« À compléter » : défile, puis ouvre.
                onFixGuardians: actions.onGap == null
                    ? null
                    : () => actions.onGap!(DossierGap.guardian),
              ),
          ],
        ),
      ),
    );
  }

  /// L'école de la session ; sans identité montée (banc isolé), rien.
  static School? _school(BuildContext context) {
    try {
      return context.watch<SchoolIdentityCubit>().state.school;
    } on ProviderNotFoundException {
      return null;
    }
  }
}

class _Padded extends StatelessWidget {
  final Widget child;

  const _Padded({required this.child});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: child,
  );
}
