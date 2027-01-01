import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_head.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_leave_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_stepper.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un bouton du pied d'un assistant.
typedef WizardAction = ({
  String label,
  IconData icon,
  KubaButtonTone tone,
  VoidCallback? onPressed,
});

/// La coquille des trois assistants (spec wz) : fenêtre large à pas numérotés,
/// tuiles qui suivent les choix, pied avec retour, résumé et action. Plein
/// écran sous 760. Fermer en cours de saisie se confirme.
class WizardShell extends StatefulWidget {
  final String title;

  /// Sous le titre, à la première étape seulement.
  final String intro;
  final String leaveTitle;
  final List<WizardStep> steps;
  final int step;
  final List<WizardTile> tiles;
  final Widget body;
  final String summary;

  /// `null` à la première étape : le bouton dit « Annuler ».
  final VoidCallback? onBack;
  final List<WizardAction> actions;

  /// Des choix seraient perdus.
  final bool dirty;

  /// Une écriture est en cours : rien ne se ferme, rien ne se retape.
  final bool busy;

  const WizardShell({
    super.key,
    required this.title,
    required this.intro,
    required this.leaveTitle,
    required this.steps,
    required this.step,
    required this.tiles,
    required this.body,
    required this.summary,
    required this.actions,
    this.onBack,
    this.dirty = false,
    this.busy = false,
  });

  @override
  State<WizardShell> createState() => _WizardShellState();
}

class _WizardShellState extends State<WizardShell> {
  final _title = FocusNode(debugLabel: 'titre de l\'étape');
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(WizardShell old) {
    super.didUpdateWidget(old);
    if (old.step == widget.step) return;
    // Une étape neuve se lit du haut, et le lecteur d'écran part du titre.
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _title.requestFocus();
  }

  @override
  void dispose() {
    _title.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (widget.busy) return;
    final navigator = Navigator.of(context);
    if (widget.dirty &&
        !await WizardLeavePopin.ask(context, title: widget.leaveTitle)) {
      return;
    }
    if (navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final full = size.width < AppBreakpoints.detailCompactMax;
    final shape = full
        ? BorderRadius.zero
        : BorderRadius.circular(AppDimensions.rtbPanelRadius);
    return PopScope(
      canPop: !widget.dirty && !widget.busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: full ? double.infinity : AppDimensions.payWizardWidth,
              maxHeight: full
                  ? double.infinity
                  : size.height * AppDimensions.finCollectPopinMaxPart,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: shape,
                boxShadow: AppElevation.shadowPop,
              ),
              child: Material(
                color: AppColors.finCollectPopinBody,
                borderRadius: shape,
                clipBehavior: Clip.antiAlias,
                child: SafeArea(
                  top: full,
                  bottom: false,
                  child: LayoutBuilder(builder: _layout),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints box) {
    final narrow = box.maxWidth < AppBreakpoints.dataTableCardsMax;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // Fenêtre basse : la tête défile avec le contenu, le pied reste.
    final low = box.maxHeight / scale < AppDimensions.payWizardLowHeight;
    final head = _head(context, narrow: narrow, low: low);
    final body = AnimatedSwitcher(
      duration: etDuration(context, AppMotion.standard),
      switchInCurve: AppMotion.outCurve,
      // L'étape quittée part tout de suite : deux formulaires superposés
      // doubleraient les champs.
      layoutBuilder: (current, _) => current ?? const SizedBox.shrink(),
      child: Padding(
        key: ValueKey(widget.step),
        padding: EdgeInsets.all(narrow ? AppSpacing.md : AppSpacing.xl),
        child: widget.body,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!low) head,
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [if (low) head, body],
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        _foot(
          context,
          narrow: narrow,
          // Fenêtre basse : les tuiles disent déjà ces chiffres.
          stacked: box.maxWidth < AppBreakpoints.sideBySideMin,
          low: low,
        ),
      ],
    );
  }

  Widget _head(
    BuildContext context, {
    required bool narrow,
    required bool low,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final step = widget.steps[widget.step];
    return KubaHead(
      filet: true,
      padding: EdgeInsets.all(narrow ? AppSpacing.lg : AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Focus(
                  focusNode: _title,
                  child: Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KubaBannerOvertitle(
                          l10n.payrollWizardStep(
                            '${widget.step + 1}',
                            widget.steps.length,
                            step.label,
                          ),
                        ),
                        Text(
                          widget.title,
                          style: AppTypography.serifTitle.copyWith(
                            color: AppColors.kubaBannerOn,
                            fontSize: AppDimensions.finCollectName,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (widget.step == 0 && !low)
                          Text(
                            widget.intro,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.kubaBannerOnMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              KubaClose(
                tooltip: l10n.payrollPaymentsClose,
                onPressed: widget.busy ? null : () => unawaited(_close()),
              ),
            ],
          ),
          WizardStepper(steps: widget.steps, current: widget.step),
          WizardTiles(tiles: widget.tiles, narrow: narrow),
        ],
      ),
    );
  }

  Widget _foot(
    BuildContext context, {
    required bool narrow,
    required bool stacked,
    required bool low,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final back = widget.onBack;
    final backButton = KubaButton(
      label: back == null
          ? l10n.payrollPaymentsCancel
          : narrow
          ? l10n.payrollWizardBackShort
          : l10n.payrollWizardBack,
      icon: back == null ? Icons.close_rounded : Icons.arrow_back_rounded,
      tone: KubaButtonTone.outline,
      onPressed: widget.busy ? null : back ?? () => unawaited(_close()),
    );
    final summary = Semantics(
      liveRegion: true,
      child: Text(
        widget.summary,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
    final actions = [
      for (final (index, action) in widget.actions.indexed)
        KubaButton(
          label: action.label,
          icon: action.icon,
          tone: action.tone,
          fadedWhenDisabled: true,
          quietWhenDisabled: true,
          busy: widget.busy && index == widget.actions.length - 1,
          onPressed: widget.busy ? null : action.onPressed,
        ),
    ];
    return ColoredBox(
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md + MediaQuery.paddingOf(context).bottom,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  if (!low) summary,
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [backButton, ...actions],
                  ),
                ],
              )
            : Row(
                spacing: AppSpacing.md,
                children: [
                  backButton,
                  Expanded(child: summary),
                  ...actions,
                ],
              ),
      ),
    );
  }
}
