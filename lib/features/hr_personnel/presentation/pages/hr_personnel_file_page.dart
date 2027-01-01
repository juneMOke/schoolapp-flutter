import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_file_change.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/context/hr_agent_intent.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_file_notice.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_query_location.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_body.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// RH · Personnel ▸ Fichier du personnel (v2) — l'écran de travail : trouver un
/// agent, ouvrir sa fiche, en créer une, voir ce qui n'est pas encore parti.
///
/// Tout se lit sur la tablette. La fiche se pousse par-dessus : quand elle se
/// referme, recherche, filtres, affichage et page sont restés en place.
class HrPersonnelFilePage extends StatelessWidget {
  const HrPersonnelFilePage({super.key});

  @override
  Widget build(BuildContext context) => TightTextTheme(
    child: BlocProvider<HrPersonnelCubit>(
      create: (_) => getIt<HrPersonnelCubit>()..load(),
      child: const HrPersonnelFileScreen(),
    ),
  );
}

class HrPersonnelFileScreen extends StatefulWidget {
  const HrPersonnelFileScreen({super.key});

  @override
  State<HrPersonnelFileScreen> createState() => _HrPersonnelFileScreenState();
}

class _HrPersonnelFileScreenState extends State<HrPersonnelFileScreen> {
  /// Le haut des résultats : une page tournée y remonte.
  final _results = GlobalKey();
  HrRowFlash? _flash;

  HrPersonnelCubit get _cubit => context.read<HrPersonnelCubit>();

  SyncStatus? get _network => context.read<SyncStatusCubit?>()?.state.status;

  /// Ouvre la fiche de [row], ou une fiche neuve. À sa fermeture : relire,
  /// faire luire l'agent, dire ce qui a changé.
  Future<void> _open({StaffFileRow? row, String prefill = ''}) async {
    final before = _cubit.state.snapshot;
    if (row == null) {
      await HrAgentIntent.openNew(
        context,
        subMenuId: MenuConstants.hrPersonnelFileId,
        prefill: prefill,
      );
    } else {
      await HrAgentIntent.open(
        context,
        subMenuId: MenuConstants.hrPersonnelFileId,
        agentId: row.member.id,
      );
    }
    if (!mounted) return;
    await _cubit.refresh();
    if (!mounted) return;
    final change = HrFileChange.between(
      before,
      _cubit.state.snapshot,
      agentId: row?.member.id,
    );
    final lit = change?.member.id ?? row?.member.id;
    if (lit != null) setState(() => _flash = HrRowFlash(lit));
    if (change != null) {
      HrFileNotice.show(
        context,
        change,
        online: _network != SyncStatus.offline,
      );
    }
  }

  Future<void> _resend(StaffFileRow row) async {
    final l10n = AppLocalizations.of(context)!;
    final count = await _cubit.resend(row.member.id);
    if (!mounted) return;
    if (count == null) {
      AppSnackBar.showError(context, l10n.hrFileResendFailed);
    } else if (count == 0) {
      AppSnackBar.showWarning(context, l10n.hrFileResendNothing);
    } else {
      // La pastille du haut pousse tout de suite, sans attendre le battement.
      unawaited(context.read<SyncStatusCubit?>()?.notifyLocalWrite());
    }
  }

  /// L'ancienneté ne se choisit pas ici : ni tri ni tranche, même venus d'un
  /// lien du Tableau de bord — l'écran n'aurait rien pour les montrer.
  void _applyLocation(HrLocationFilters asked) => _cubit.applyLocation(
    HrLocationFilters(
      category: asked.category,
      incompleteOnly: asked.incompleteOnly,
      contract: asked.contract,
      unsentOnly: asked.unsentOnly,
      sort: asked.sort == HrRosterSort.nameDescending
          ? HrRosterSort.nameDescending
          : HrRosterSort.name,
      viewMode: asked.viewMode,
      page: asked.page,
    ),
  );

  void _turnPage(int page) {
    _cubit.setPage(page);
    final top = _results.currentContext;
    if (top == null) return;
    unawaited(
      Scrollable.ensureVisible(
        top,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.layout,
        curve: AppMotion.glide,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final network = context.watch<SyncStatusCubit?>()?.state.status;
    return PageRefreshScope(
      onRefresh: _cubit.reload,
      child: DashboardMotionScope(
        motion: DashboardMotion.v21,
        child: AppPageBackground(
          width: PageContentWidth.wide,
          appBar: ShellChrome.wraps(context)
              ? null
              : ModuleTopBar(
                  eyebrow: l10n.hrPersonnelEyebrow,
                  title: l10n.subMenuHrPersonnelFile,
                ),
          child: BlocBuilder<HrPersonnelCubit, HrPersonnelState>(
            buildWhen: (previous, current) => previous != current,
            builder: (context, state) => HrQueryLocation(
              query: state.query,
              viewMode: state.viewMode,
              page: state.page,
              acceptsIncomplete: PermissionGate.allows(context, const [
                Perm.hrDocumentRead,
              ]),
              onLocation: _applyLocation,
              child: LayoutBuilder(
                builder: (context, box) => HrFileBody(
                  state: state,
                  width: box.maxWidth,
                  network: network,
                  flash: _flash,
                  resultsKey: _results,
                  onOpen: (row) => unawaited(_open(row: row)),
                  onCreate: (prefill) => unawaited(_open(prefill: prefill)),
                  onResend: (row) => unawaited(_resend(row)),
                  onPage: _turnPage,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
