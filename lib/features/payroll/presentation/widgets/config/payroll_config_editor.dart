import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/eteelo_submit_shortcut.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/discard_changes_confirmation.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_impact.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/config/payroll_config_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_settings_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_banner.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_body.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_draft.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_recap_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_save_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page du barème : la saisie vit ici, sous le bandeau, les rubriques et la
/// barre basse. Rien n'est envoyé avant le récapitulatif.
class PayrollConfigEditor extends StatefulWidget {
  final PayrollSnapshot snapshot;
  final String month;
  final bool readOnly;

  const PayrollConfigEditor({
    super.key,
    required this.snapshot,
    required this.month,
    required this.readOnly,
  });

  @override
  State<PayrollConfigEditor> createState() => _PayrollConfigEditorState();
}

class _PayrollConfigEditorState extends State<PayrollConfigEditor> {
  late final _draft = PayrollConfigDraft(widget.snapshot.settings);
  final _body = GlobalKey<PayrollConfigBodyState>();
  bool _reviewing = false;

  @override
  void didUpdateWidget(covariant PayrollConfigEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    _draft.rebase(widget.snapshot.settings);
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_reviewing || widget.readOnly || _draft.hasErrors) return;
    final changes = _draft.changes;
    if (changes.isEmpty) return;
    final settings = _draft.effective;
    _reviewing = true;
    final confirmed = await PayrollConfigRecapPopin.show(
      context,
      PayrollConfigRecapPopin(
        changes: changes,
        impact: PayrollSettingsImpact.of(
          widget.snapshot,
          settings,
          currentMonth: widget.month,
        ),
        unlimited: PayrollSettingsDiff.opensUnlimitedDeclaration(
          _draft.base,
          settings,
        ),
      ),
    );
    _reviewing = false;
    if (!confirmed || !mounted) return;
    final payroll = context.read<PayrollCubit>();
    final result = await context.read<PayrollConfigCubit>().save(settings);
    if (!mounted) return;
    if (result.settings case final saved?) _draft.adopt(saved);
    _announce(result.outcome, changes.length);
    if (result.outcome == PayrollConfigOutcome.saved ||
        result.outcome == PayrollConfigOutcome.changedElsewhere) {
      await payroll.refresh();
    }
  }

  void _announce(PayrollConfigOutcome outcome, int count) {
    final l10n = AppLocalizations.of(context)!;
    switch (outcome) {
      case PayrollConfigOutcome.saved:
        AppSnackBar.showSuccess(context, l10n.payrollCfgSaved(count));
      case PayrollConfigOutcome.offline:
        AppSnackBar.showWarning(context, l10n.payrollCfgOffline);
      case PayrollConfigOutcome.busy:
        AppSnackBar.showWarning(context, l10n.payrollCfgFailBusy);
      case PayrollConfigOutcome.changedElsewhere:
        AppSnackBar.showWarning(context, l10n.payrollCfgFailChanged);
      case PayrollConfigOutcome.invalid:
        AppSnackBar.showError(context, l10n.payrollCfgFailInvalid);
      case PayrollConfigOutcome.forbidden:
        AppSnackBar.showError(context, l10n.payrollCfgFailForbidden);
      case PayrollConfigOutcome.failed:
        AppSnackBar.showError(context, l10n.payrollCfgFailOther);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final config = context.watch<PayrollConfigCubit>().state;
    final PayrollConfigForm form = (draft: _draft, readOnly: widget.readOnly);
    return RouteExitGuard(
      isBusy: () => config.saving,
      hasUnsavedWork: () => !widget.readOnly && _draft.isDirty,
      confirmExit: () => confirmDiscardChanges(
        context,
        message: l10n.payrollSettingsDiscardMessage,
      ),
      child: EteeloSubmitShortcut(
        autofocus: false,
        onSubmit: widget.readOnly ? null : () => unawaited(_save()),
        child: ListenableBuilder(
          listenable: _draft,
          builder: (context, _) => AppPageBackground(
            width: PageContentWidth.wide,
            appBar: PayrollSettingsScreen.topBar(context),
            bottomNavigationBar: widget.readOnly
                ? null
                : PayrollConfigSaveBar(
                    draft: _draft,
                    saving: config.saving,
                    onSave: () => unawaited(_save()),
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                LayoutBuilder(
                  builder: (context, box) => PayrollConfigBanner(
                    form: form,
                    month: widget.month,
                    width: box.maxWidth,
                    changedAt: config.versions
                        .where((version) => version.current)
                        .firstOrNull
                        ?.at,
                    saving: config.saving,
                    onSave: () => unawaited(_save()),
                    onGo: (section) =>
                        unawaited(_body.currentState?.go(section)),
                  ),
                ),
                if (!widget.snapshot.hasEverSynced)
                  EteeloNotice.warning(l10n.payrollSettingsNotYetSynced),
                if (widget.readOnly)
                  EteeloNotice.warning(l10n.payrollCfgReadOnlyNotice),
                PayrollConfigBody(
                  key: _body,
                  form: form,
                  snapshot: widget.snapshot,
                  month: widget.month,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
