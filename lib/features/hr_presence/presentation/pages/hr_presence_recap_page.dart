import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_window_location_sync.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_context.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_agent_opener.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_body.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_phone_bar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window_host.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// RH · Présences ▸ Récapitulatif pour la paie : ce que le mois coûte, ce que
/// les absences retiennent, et la clôture en quatre étapes.
///
/// Le mois, les filtres et l'agent ouvert tiennent dans l'adresse
/// (`?mois=AAAA-MM&contrat=vacataire&retenue=1&agent=…`, nue sur le mois en
/// cours). La recherche n'y va pas : chaque frappe serait une entrée
/// d'historique.
class HrPresenceRecapPage extends StatelessWidget {
  static const monthParam = 'mois';
  static const contractParam = 'contrat';
  static const deductedParam = 'retenue';
  static const agentParam = 'agent';

  const HrPresenceRecapPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => getIt<HrPresenceRecapCubit>(
      param1: HrPresenceContext.yearStart(context),
    )..load(),
    child: const HrPresenceRecapScreen(),
  );
}

class HrPresenceRecapScreen extends StatelessWidget {
  final HrPresenceAgentOpener? openWindow;

  /// [openWindow] : la fenêtre d'un agent, remplaçable dans un test.
  const HrPresenceRecapScreen({super.key, this.openWindow});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceRecapCubit>();
    final phone =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return PageActionShortcut(
      action: PageAction.refresh,
      onInvoke: () => unawaited(cubit.retry()),
      child: BlocBuilder<HrPresenceRecapCubit, HrPresenceRecapState>(
        builder: (context, state) => AppPageBackground(
          width: PageContentWidth.wide,
          appBar: ShellChrome.wraps(context)
              ? null
              : ModuleTopBar(
                  eyebrow: l10n.hrPresenceEyebrow,
                  title: l10n.hrPresRecapTitle,
                ),
          bottomNavigationBar: phone ? _bar(state) : null,
          child: HrWindowLocationSync(
            agentKey: HrPresenceRecapPage.agentParam,
            monthKey: HrPresenceRecapPage.monthParam,
            current: {
              HrPresenceRecapPage.monthParam: state.isCurrentMonth
                  ? null
                  : state.month,
              HrPresenceRecapPage.contractParam: state.contract?.name,
              HrPresenceRecapPage.deductedParam: state.deductedFilter
                  ? '1'
                  : null,
              HrPresenceRecapPage.agentParam: state.openAgentId,
            },
            onLocation: (values) {
              cubit
                ..applyDeducted(
                  values[HrPresenceRecapPage.deductedParam] == '1',
                )
                ..applyContract(
                  StaffContractFilter.values
                      .asNameMap()[values[HrPresenceRecapPage.contractParam]],
                )
                ..setOpenAgent(values[HrPresenceRecapPage.agentParam]);
              unawaited(
                cubit.applyLocation(values[HrPresenceRecapPage.monthParam]),
              );
            },
            child: RecapAgentOpener(
              open: openWindow,
              child: RecapBody(state: state),
            ),
          ),
        ),
      ),
    );
  }

  static Widget? _bar(HrPresenceRecapState state) {
    final closing = state.closing;
    if (closing == null ||
        closing.recap.classDays == 0 ||
        closing.recap.staff.isEmpty) {
      return null;
    }
    return PermissionAware(
      builder: (context) =>
          RecapPhoneBar(closing: closing, busy: state.closingBusy),
    );
  }
}
