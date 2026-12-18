import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fee_editor_messages.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_alert.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_delete.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_identity.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_impact.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_installments.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_levels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps de la fenêtre d'un frais : les champs tiennent leurs
/// contrôleurs ici ; chaque frappe part dans [FeeEditorCubit].
class FeeEditorForm extends StatefulWidget {
  final bool canDelete;

  const FeeEditorForm({super.key, required this.canDelete});

  @override
  State<FeeEditorForm> createState() => _FeeEditorFormState();
}

class _FeeEditorFormState extends State<FeeEditorForm> {
  late final FeeEditorCubit _cubit = context.read<FeeEditorCubit>();
  late final _name = TextEditingController(text: _cubit.state.name);
  late final _total = TextEditingController(
    text: _cents(_cubit.state.totalCents),
  );
  final _amounts = <int, TextEditingController>{};

  static String _cents(int? c) => c == null ? '' : AmountInput.fromCents(c);

  @override
  void initState() {
    super.initState();
    _name.addListener(() => _cubit.setName(_name.text));
    _total.addListener(
      () => _cubit.setTotal(AmountInput.toCentsOrZero(_total.text)),
    );
  }

  TextEditingController _amountOf(int uid) => _amounts.putIfAbsent(uid, () {
    final row = _cubit.state.rows.where((r) => r.uid == uid).firstOrNull;
    final c = TextEditingController(text: _cents(row?.value.cents));
    c.addListener(
      () => _cubit.setAmount(uid, AmountInput.toCentsOrZero(c.text)),
    );
    return c;
  });

  /// « Répartir à parts égales » réécrit les montants : les champs suivent.
  void _syncAmounts(FeeEditorState s) {
    for (final r in s.rows) {
      final c = _amountOf(r.uid);
      final text = _cents(r.value.cents);
      if (c.text != text) c.text = text;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _total.dispose();
    for (final c in _amounts.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final request = _cubit.request;
    final data = request.data;
    return BlocConsumer<FeeEditorCubit, FeeEditorState>(
      listenWhen: (a, b) => a.amountsRevision != b.amountsRevision,
      listener: (_, s) => _syncAmounts(s),
      builder: (context, s) {
        final levelId = request.levelId;
        final cycle = levelId == null ? null : data.cycleOfLevel(levelId);
        final levelName = levelId == null ? '' : data.levelName(levelId) ?? '';
        final message = s.problem != null
            ? FeeEditorMessages.problem(
                s.problem!,
                l10n,
                yearName: data.year.name,
                sumCents: FeeDraftRules.sumOf(s.installments),
                totalCents: s.totalCents ?? 0,
                currency: s.currency,
              )
            : FeeEditorMessages.failure(
                s.status == FeeEditorStatus.failed ? s.failure : null,
                l10n,
                yearName: data.year.name,
                currency: s.currency,
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FeeEditorIdentity(
              name: _name,
              total: _total,
              currency: s.currency,
              feeCode: s.feeCode,
              natures: data.natures,
              natureLocked: s.mode != FeeEditorMode.create,
              onCurrency: _cubit.setCurrency,
              onNature: _cubit.setNature,
            ),
            const SizedBox(height: AppSpacing.md),
            FeeEditorInstallments(
              state: s,
              amountOf: _amountOf,
              yearStart: data.year.startDate,
              yearEnd: data.year.endDate,
              onSplit: _cubit.splitEqually,
              onAdd: _cubit.addRow,
              onDay: _cubit.setDay,
              onRemove: _cubit.removeRow,
            ),
            const SizedBox(height: AppSpacing.md),
            if (s.mode == FeeEditorMode.create) ...[
              FeeEditorLevels(
                data: data,
                cycleId: s.pickerCycleId,
                selected: s.levelIds,
                onCycle: _cubit.showCycle,
                onToggle: _cubit.toggleLevel,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            FeeEditorImpact(
              showScope: s.mode == FeeEditorMode.edit && cycle != null,
              scope: s.scope,
              levelName: levelName,
              cycleName: cycle?.group.name ?? '',
              cycleSize: cycle?.levels.length ?? 0,
              lowered: _lowered(s),
              billsEnrolled: s.mode != FeeEditorMode.edit,
              onScope: _cubit.setScope,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.md),
              FeeEditorAlert(
                message: message,
                attempt: s.attempt,
                incident: FeeEditorMessages.incident(
                  s.status == FeeEditorStatus.failed ? s.failure : null,
                  l10n,
                ),
              ),
            ],
            if (widget.canDelete && s.mode == FeeEditorMode.edit) ...[
              const SizedBox(height: AppSpacing.sm),
              FeeEditorDelete(
                feeName: request.item?.name ?? '',
                levelName: levelName,
                confirming: s.confirmingDelete,
                busy: s.busy,
                onAsk: _cubit.askDelete,
                onKeep: _cubit.keepFee,
                onConfirm: _cubit.delete,
              ),
            ],
          ],
        );
      },
    );
  }

  /// Une baisse par rapport au barème d'origine : le total, ou une tranche
  /// de même rang (U2).
  bool _lowered(FeeEditorState s) {
    if (s.mode != FeeEditorMode.edit) return false;
    final seed = _cubit.request.seed;
    final before = seed.fold(0, (t, i) => t + i.amountInCents);
    if ((s.totalCents ?? 0) < before) return true;
    for (final (i, r) in s.rows.indexed) {
      if (i < seed.length && (r.value.cents ?? 0) < seed[i].amountInCents) {
        return true;
      }
    }
    return false;
  }
}
