import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/hr_presence_recap_body.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_context.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// RH · Présences ▸ Récapitulatif — les totaux du mois par agent, lus au
/// serveur (route 5), et la clôture du mois. Le mois et le contrat tiennent
/// dans l'adresse, avec « avec retenue » (`?mois=AAAA-MM&contrat=vacataire&
/// retenue=1`, nue sur le mois en cours, tous les contrats et tous les
/// agents). La recherche n'y va pas : chaque frappe
/// serait une entrée d'historique.
class HrPresenceRecapPage extends StatelessWidget {
  static const monthParam = 'mois';
  static const contractParam = 'contrat';
  static const deductedParam = 'retenue';

  const HrPresenceRecapPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => getIt<HrPresenceRecapCubit>(
      param1: HrPresenceContext.yearStart(context),
    )..load(),
    child: HrPresenceRecapScreen(
      // La fenêtre de l'agent, sur ce mois.
      onOpenAgent: (context, row) {
        final cubit = context.read<HrPresenceRecapCubit>();
        unawaited(
          showHrPresenceAgentWindow(
            context,
            HrPresenceAgentWindowRequest(
              staffMemberId: row.agent.staffMemberId,
              month: cubit.state.month,
            ),
          ).then((changed) {
            if (changed && !cubit.isClosed) unawaited(cubit.retry());
          }),
        );
      },
    ),
  );
}

class HrPresenceRecapScreen extends StatelessWidget {
  final void Function(BuildContext context, HrAttendanceRecapRow row)?
  onOpenAgent;

  const HrPresenceRecapScreen({super.key, this.onOpenAgent});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceRecapCubit>();
    return PageActionShortcut(
      action: PageAction.refresh,
      onInvoke: () => unawaited(cubit.retry()),
      child: AppPageBackground(
        width: PageContentWidth.wide,
        appBar: ShellChrome.wraps(context)
            ? null
            : ModuleTopBar(
                eyebrow: l10n.hrPresenceEyebrow,
                title: l10n.subMenuHrPresenceRecap,
              ),
        child: BlocBuilder<HrPresenceRecapCubit, HrPresenceRecapState>(
          builder: (context, state) => LocationParamsSync(
            current: {
              HrPresenceRecapPage.monthParam: state.isCurrentMonth
                  ? null
                  : state.month,
              HrPresenceRecapPage.contractParam: state.contract?.name,
              HrPresenceRecapPage.deductedParam: state.deductedFilter
                  ? '1'
                  : null,
            },
            onLocation: (values) {
              cubit.applyDeducted(
                values[HrPresenceRecapPage.deductedParam] == '1',
              );
              cubit.applyContract(
                StaffContractFilter.values
                    .asNameMap()[values[HrPresenceRecapPage.contractParam]],
              );
              unawaited(
                cubit.applyLocation(values[HrPresenceRecapPage.monthParam]),
              );
            },
            child: HrPresenceRecapBody(
              state: state,
              onOpen: (row) => onOpenAgent?.call(context, row),
            ),
          ),
        ),
      ),
    );
  }
}
