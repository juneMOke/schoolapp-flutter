import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_address_step.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_notices.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_diplomas_step.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_identity_step.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_job_step.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_title.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_dossier_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La section courante, défilante, sous sa navigation. En changer la remonte
/// en haut, l'annonce au lecteur d'écran et y porte le focus.
class StaffAgentBody extends StatefulWidget {
  final StaffAgentState state;
  final AddressGeoCatalog? catalog;
  final String today;
  final Widget navigation;

  /// Le bandeau, quand la hauteur manque (téléphone couché, clavier ouvert) :
  /// il défile avec la section au lieu de lui prendre sa place.
  final Widget? header;

  const StaffAgentBody({
    super.key,
    required this.state,
    required this.catalog,
    required this.today,
    required this.navigation,
    this.header,
  });

  @override
  State<StaffAgentBody> createState() => _StaffAgentBodyState();
}

class _StaffAgentBodyState extends State<StaffAgentBody> {
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode(
    debugLabel: 'staff-section',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant StaffAgentBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.step == widget.state.step) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _focus.requestFocus();
      final l10n = AppLocalizations.of(context)!;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          l10n.hrAgentSectionOf(
            StaffStepStyle.titles(l10n)[widget.state.step],
            widget.state.step + 1,
            StaffAgentState.stepCount,
          ),
          Directionality.of(context),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return SingleChildScrollView(
      controller: _scroll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.header ?? const SizedBox.shrink(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: _content(context, state),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, StaffAgentState state) =>
      ContentMaxWidth(
        maxWidth: AppDimensions.staffAgentBodyMaxWidth,
        heightFactor: 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.navigation,
            const SizedBox(height: AppSpacing.lg),
            AbsorbPointer(
              absorbing: state.saving,
              child: StaffAgentNotices(state: state),
            ),
            Focus(
              focusNode: _focus,
              autofocus: true,
              child: EtRiseIn(
                // Changer de section, entrer en saisie, revenir à la
                // consultation : le contenu monte (M2, M6).
                key: ValueKey('staff-step-${state.step}-${state.isEditable}'),
                duration: AppMotion.stepSlide,
                offset: const Offset(0, AppDimensions.staffRise),
                curve: AppMotion.glide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StaffSectionTitle(state: state),
                    const SizedBox(height: AppSpacing.lg),
                    // Ce qui se saisirait pendant l'écriture serait écrasé
                    // par la relecture qui la suit.
                    ExcludeFocus(
                      excluding: state.saving,
                      child: AbsorbPointer(
                        absorbing: state.saving,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _section(context, state),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  List<Widget> _section(BuildContext context, StaffAgentState state) {
    final cubit = context.read<StaffAgentCubit>();
    // Annuler ou renvoyer une période est un geste à part : en saisie, il se
    // mêlerait à ce qui n'est pas encore enregistré.
    final gestures =
        !state.isEditable &&
        !state.saving &&
        state.rights.canWriteContract(hasContract: true);
    return switch (state.step) {
      0 => [StaffIdentityStep(state: state, onChanged: cubit.updateDraft)],
      1 => [
        StaffAddressStep(
          state: state,
          catalog: widget.catalog,
          onChanged: cubit.updateDraft,
        ),
      ],
      2 => [
        StaffJobStep(
          state: state,
          today: widget.today,
          onChanged: cubit.updateDraft,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        StaffContractBlock(
          state: state,
          today: widget.today,
          onChanged: cubit.updateContract,
          onCancel: gestures ? (c) => unawaited(cubit.cancelContract(c)) : null,
          onRetry: gestures ? (c) => unawaited(cubit.retryContract(c)) : null,
          onDiscard: gestures
              ? (c) => unawaited(cubit.discardContract(c))
              : null,
        ),
      ],
      _ => [
        StaffDiplomasStep(state: state, onChanged: cubit.updateDraft),
        StaffDossierPanel(state: state, today: widget.today),
      ],
    };
  }
}
