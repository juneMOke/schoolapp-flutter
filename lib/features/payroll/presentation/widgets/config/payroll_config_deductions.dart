import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_deduction.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_notice.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_local_write.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/settings/payroll_deduction_catalog_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/settings/payroll_deduction_delete_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/settings/payroll_deduction_type_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les retenues propres à l'école. Hors de l'enregistrement du barème : chaque
/// geste s'écrit seul, par la file d'envoi, comme en v1.
class PayrollConfigDeductions extends StatefulWidget {
  final PayrollSnapshot snapshot;
  final bool readOnly;

  const PayrollConfigDeductions({
    super.key,
    required this.snapshot,
    required this.readOnly,
  });

  @override
  State<PayrollConfigDeductions> createState() =>
      _PayrollConfigDeductionsState();
}

class _PayrollConfigDeductionsState extends State<PayrollConfigDeductions> {
  List<PayrollDeductionType> get _catalog => widget.snapshot.deductionTypes;

  List<String> get _currencies {
    final settings = widget.snapshot.settings;
    return settings.byCurrency.isEmpty
        ? [settings.firstCurrency]
        : settings.byCurrency.keys.toList();
  }

  Future<void> _perform(
    Future<PayrollNotice?> Function(PayrollCommands commands) gesture,
  ) async {
    await context.read<PayrollCubit>().perform(gesture);
    if (mounted) notifyPayrollLocalWrite(context);
  }

  Future<void> _add() async {
    final draft = await PayrollDeductionTypeDialog.show(
      context,
      PayrollDeductionTypeDialog(
        title: AppLocalizations.of(context)!.payrollDeductionsNewTitle,
        currencies: _currencies,
      ),
    );
    if (draft == null || !mounted) return;
    await _perform(
      (commands) async => commands.deductions?.create(_catalog, draft),
    );
  }

  Future<void> _edit(PayrollDeductionType type) async {
    final draft = await PayrollDeductionTypeDialog.show(
      context,
      PayrollDeductionTypeDialog(
        title: AppLocalizations.of(context)!.payrollDeductionsEditTitle,
        currencies: _currencies,
        initial: type,
        locked: widget.snapshot.deductionTypeInUse(type.id),
      ),
    );
    if (draft == null || !mounted) return;
    await _update(type.rewritten(draft: draft));
  }

  Future<void> _update(PayrollDeductionType type) {
    final used = widget.snapshot.deductionTypeInUse(type.id);
    return _perform(
      (commands) async =>
          commands.deductions?.update(_catalog, type, used: used),
    );
  }

  Future<void> _delete(PayrollDeductionType type) async {
    final confirmed = await PayrollDeductionDeleteDialog.show(
      context,
      type.label,
    );
    if (!confirmed || !mounted) return;
    await _perform((commands) async => commands.deductions?.remove(type.id));
  }

  @override
  Widget build(BuildContext context) => PayrollDeductionCatalogCard(
    catalog: _catalog,
    currencies: _currencies,
    actions: widget.readOnly
        ? null
        : PayrollDeductionCatalogActions(
            onAdd: _add,
            onEdit: _edit,
            onArchive: (type) => _update(type.rewritten(archived: true)),
            onRestore: (type) => _update(type.rewritten(archived: false)),
            onDelete: _delete,
            onMove: (type, {required up}) => _perform(
              (commands) async =>
                  commands.deductions?.move(_catalog, type.id, up: up),
            ),
          ),
  );
}
