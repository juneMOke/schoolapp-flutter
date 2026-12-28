import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_request.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_address.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_gesture_runner.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_rights.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_dialog.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_content.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/states/fin_fees_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Finances ▸ Frais et échéances (v2, `fin-frais`). Le barème se lit sur la
/// tablette ; écrire et imprimer demandent le réseau (U3). La vue, le cycle
/// et la classe vivent dans l'adresse (Q2).
class FinFeesPage extends StatelessWidget {
  const FinFeesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<FinFeesCubit>(),
    child: const _FinFeesView(),
  );
}

class _FinFeesView extends StatefulWidget {
  const _FinFeesView();

  @override
  State<_FinFeesView> createState() => _FinFeesViewState();
}

class _FinFeesViewState extends State<_FinFeesView> {
  FeeEditorResult? _notice;
  int _noticeSeq = 0;
  Timer? _noticeTimer;

  @override
  void initState() {
    super.initState();
    // La page demande elle-même l'année : une adresse ouverte à froid (F5,
    // lien) n'a pas d'année encore chargée.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final year = context.read<AcademicYearContextBloc>();
      year.add(const AcademicYearContextRequested());
      _onYear(year.state);
    });
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    super.dispose();
  }

  void _onYear(AcademicYearContextState year) {
    final ctx = year.context;
    if (ctx != null) context.read<FinFeesCubit>().load(ctx);
  }

  Future<void> _edit(FeeEditorRequest request, bool canDelete) async {
    final result = await FinFeesGestureRunner.edit(
      context,
      request,
      canDelete: canDelete,
    );
    if (!mounted || result == null) return;
    _noticeTimer?.cancel();
    setState(() {
      _notice = result;
      _noticeSeq++;
    });
    _noticeTimer = Timer(AppMotion.noticeHold, () {
      if (mounted) setState(() => _notice = null);
    });
    if (!result.deleted) {
      final id = result.outcome.feeItemId;
      if (id != null) {
        context.read<FinFeesCubit>().highlight(
          id,
          levelId: request.levelId ?? request.levelIds.firstOrNull,
        );
      }
    }
  }

  FinFeesGestures _gestures(FinFeesState s, FinFeesRights rights) {
    final data = s.data!;
    if (!rights.canWrite) {
      return FinFeesGestures(
        print: rights.canPrint
            ? () => FinFeesGestureRunner.print(context)
            : null,
      );
    }
    return FinFeesGestures(
      create: () =>
          _edit(FeeEditorRequest.create(data, levelIds: {?s.levelId}), false),
      createForCycle: (cycleId) {
        final cycle = data.cycles.where((c) => c.group.id == cycleId).first;
        _edit(
          FeeEditorRequest.create(
            data,
            levelIds: {for (final l in cycle.levels) l.id},
          ),
          false,
        );
      },
      edit: (item, levelId) =>
          _edit(FeeEditorRequest.edit(data, item, levelId), true),
      print: rights.canPrint ? () => FinFeesGestureRunner.print(context) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinFeesCubit>();
    final rights = FinFeesRights.of(context);
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: (_, year) => _onYear(year),
      child: BlocBuilder<FinFeesCubit, FinFeesState>(
        builder: (context, s) => LocationParamsSync(
          current: FinFeesAddress.toParams(s),
          onLocation: (v) => cubit.applyAddress(
            view: FinFeesAddress.viewOf(v[FinFeesAddress.view]),
            cycleId: v[FinFeesAddress.cycle],
            levelId: v[FinFeesAddress.level],
          ),
          child: PageRefreshScope(
            onRefresh: cubit.refresh,
            refreshOnSynced: true,
            refreshOnPulled: true,
            child: OnlineOnly(
              builder: (context, online) {
                final ready = s.status == FinFeesStatus.ready && s.data != null;
                final gestures = ready ? _gestures(s, rights) : null;
                final create = gestures?.create;
                final print = gestures?.print;
                return PageActionShortcut(
                  action: PageAction.create,
                  isAllowed: () => online && create != null,
                  onInvoke: () => create?.call(),
                  child: PageActionShortcut(
                    action: PageAction.print,
                    isAllowed: () => online && print != null,
                    onInvoke: () => print?.call(),
                    child: AppPageBackground(
                      width: PageContentWidth.wide,
                      child: _body(context, s, online, gestures),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    FinFeesState s,
    bool online,
    FinFeesGestures? gestures,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (s.status == FinFeesStatus.failure) {
      return FinFeesResultsErrorState(
        failure: s.failure,
        onRetry: context.read<FinFeesCubit>().refresh,
        onReconnect: () =>
            context.read<AuthBloc>().add(const AuthLogoutRequested()),
      );
    }
    if (gestures == null) {
      return EteeloListSkeleton(semanticsLabel: l10n.finFeesLoading);
    }
    return FinFeesContent(
      state: s,
      online: online,
      gestures: gestures,
      notice: _notice,
      noticeSeq: _noticeSeq,
    );
  }
}
