import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Ce que la tablette sait des agents, à côté des chiffres du serveur : la
/// fonction, le contrat, le numéro WhatsApp, et le détail d'un bulletin que
/// la réponse du tableau de bord ne porte pas.
class PayrollDashboardAgentsState extends Equatable {
  /// `null` tant que la tablette n'est pas lue, ou si sa lecture échoue.
  final PayrollSnapshot? snapshot;
  final Map<String, PayrollMonthView> _views;

  PayrollDashboardAgentsState([this.snapshot]) : _views = {};

  StaffMember? member(String id) => snapshot?.member(id);

  String? jobOf(String id) {
    final job = member(id)?.jobTitle?.trim();
    return job == null || job.isEmpty ? null : job;
  }

  /// Aucun agent, et le fichier du personnel est déjà descendu : la paie ne
  /// peut pas s'établir.
  bool get isStaffFileEmpty =>
      snapshot != null && snapshot!.hasEverSynced && snapshot!.members.isEmpty;

  /// La ligne d'un agent sur [month], calculée ou figée ; `null` sans ligne.
  PayrollAgentMonth? monthOf(String staffMemberId, String month) {
    final snapshot = this.snapshot;
    if (snapshot == null) return null;
    final view = _views[month] ??= PayrollLedger.monthView(snapshot, month);
    final line = view.line(staffMemberId);
    return line == null ? null : PayrollAgentMonth(view: view, line: line);
  }

  /// Le numéro du profil de paie, sinon celui de la fiche ; `null` s'il n'est
  /// pas complet.
  String? phoneOf(String staffMemberId) {
    final phone =
        snapshot?.profiles[staffMemberId]?.payoutPhone ??
        member(staffMemberId)?.phoneNumber;
    return phone == null || !PhoneNumberFormat.isValid(phone) ? null : phone;
  }

  /// Comment une avance a été versée.
  PayoutMode? payoutOf(String advanceId) {
    for (final advance in snapshot?.advances ?? const []) {
      if (advance.id == advanceId) return advance.mode;
    }
    return null;
  }

  @override
  List<Object?> get props => [identityHashCode(snapshot)];
}

/// Lecture locale, silencieuse : son échec ne coûte qu'un détail.
class PayrollDashboardAgentsCubit extends Cubit<PayrollDashboardAgentsState> {
  final LoadPayrollUseCase _load;
  final RecordPayslipShareUseCase _share;

  PayrollDashboardAgentsCubit({
    required LoadPayrollUseCase load,
    required RecordPayslipShareUseCase share,
  }) : _load = load,
       _share = share,
       super(PayrollDashboardAgentsState());

  Future<void> load() async {
    final result = await _load();
    if (isClosed) return;
    result.fold(
      (_) {},
      (snapshot) => emit(PayrollDashboardAgentsState(snapshot)),
    );
  }

  /// WhatsApp s'est ouvert sur le bulletin de cet agent : la trace reste sur
  /// la tablette. Ouvrir n'est pas envoyer.
  Future<void> recordWhatsapp(String month, String staffMemberId) =>
      _share(month, staffMemberId, PayrollShareChannel.whatsapp);
}
