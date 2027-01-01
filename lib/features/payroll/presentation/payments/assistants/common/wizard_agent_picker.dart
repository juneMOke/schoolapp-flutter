import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_agent_name.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_member_search.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un agent à cocher. [enabled] faux : il n'y a rien à lui payer.
typedef WizardAgent = ({
  String id,
  StaffMember? member,
  StaffContractKind? contract,
  String? trailing,
  String? note,
  bool enabled,
});

/// La liste à cocher d'un assistant : contrat, recherche, « Tout cocher ».
class WizardAgentPicker extends StatefulWidget {
  final List<WizardAgent> agents;

  /// En minuscules.
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  const WizardAgentPicker({
    super.key,
    required this.agents,
    required this.selected,
    required this.onChanged,
  });

  @override
  State<WizardAgentPicker> createState() => _WizardAgentPickerState();
}

class _WizardAgentPickerState extends State<WizardAgentPicker> {
  StaffContractKind? _contract;
  String _search = '';

  List<WizardAgent> get _shown => [
    for (final agent in widget.agents)
      if ((_contract == null || agent.contract == _contract) &&
          (agent.member == null ||
              StaffMemberSearch.matches(agent.member!, _search)))
        agent,
  ];

  void _toggle(String id, bool checked) {
    final key = id.toLowerCase();
    widget.onChanged(
      checked ? {...widget.selected, key} : ({...widget.selected}..remove(key)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = _shown;
    final open = [
      for (final agent in shown)
        if (agent.enabled) agent.id.toLowerCase(),
    ];
    final checked = open.where(widget.selected.contains).length;
    final kinds = {for (final agent in widget.agents) ?agent.contract};
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (kinds.length > 1)
                HrSegments<StaffContractKind?>(
                  semanticsLabel: l10n.payrollPaymentsKindLabel,
                  selected: _contract,
                  onSelected: (kind) => setState(() => _contract = kind),
                  options: [
                    (
                      value: null,
                      label: l10n.payrollPaymentsAll,
                      dot: null,
                      count: null,
                    ),
                    for (final kind in StaffContractKind.values)
                      if (kinds.contains(kind))
                        (
                          value: kind,
                          label: StaffLabels.contract(l10n, kind),
                          dot: StaffContractTone.of(kind).ink,
                          count: null,
                        ),
                  ],
                ),
              SizedBox(
                width: box.maxWidth < AppBreakpoints.dataTableCardsMax
                    ? box.maxWidth
                    : AppDimensions.payWizardSearch,
                child: DebouncedSearchField(
                  query: _search,
                  label: l10n.payrollPaymentsSearchAgent,
                  hint: l10n.payrollPaymentsSearchAgent,
                  hideLabel: true,
                  onChanged: (text) => setState(() => _search = text),
                ),
              ),
            ],
          ),
          Material(
            color: AppColors.surfaceRaised,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.brMd,
              side: BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: AppColors.surfaceAlt,
                  child: CheckboxListTile(
                    controlAffinity: ListTileControlAffinity.leading,
                    tristate: true,
                    value: checked == 0
                        ? false
                        : checked == open.length
                        ? true
                        : null,
                    onChanged: open.isEmpty
                        ? null
                        : (_) => widget.onChanged(
                            checked == open.length
                                ? widget.selected.difference(open.toSet())
                                : {...widget.selected, ...open},
                          ),
                    title: Text(
                      l10n.payrollWizardCheckAll,
                      style: AppTypography.labelLarge,
                    ),
                    secondary: Text(
                      l10n.payrollWizardSelected(widget.selected.length),
                      style: AppTypography.bodySmall,
                    ),
                  ),
                ),
                for (final agent in shown) _row(agent),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(WizardAgent agent) => CheckboxListTile(
    key: ValueKey(agent.id),
    controlAffinity: ListTileControlAffinity.leading,
    value: agent.enabled && widget.selected.contains(agent.id.toLowerCase()),
    onChanged: agent.enabled
        ? (value) => _toggle(agent.id, value ?? false)
        : null,
    title: PaymentAgentName(
      member: agent.member,
      staffMemberId: agent.id,
      muted: !agent.enabled,
      below: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (agent.contract != null) StaffContractBadge(kind: agent.contract),
          if (agent.note ?? agent.member?.jobTitle case final text?)
            Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
        ],
      ),
    ),
    secondary: agent.trailing == null
        ? null
        : Text(
            agent.trailing!,
            style: AppTypography.labelLarge.copyWith(
              color: agent.enabled ? AppColors.financeInk : AppColors.gestureOk,
              fontWeight: FontWeight.w700,
            ),
          ),
  );
}
