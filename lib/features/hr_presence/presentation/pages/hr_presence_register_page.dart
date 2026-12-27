import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_body.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_skeleton.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/undo_toast.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/hr_register_location.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_state.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/states/staff_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_day_leave_guard.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';

/// RH · Présences ▸ Registre du jour — le registre du Pointage : lecture
/// locale, gestes en file d'envoi, verrou du jour. C'est le seul écran du
/// module qui fonctionne hors ligne (D1). Le jour, la vue et les filtres
/// tiennent dans l'adresse ([HrRegisterLocation]).
class HrPresenceRegisterPage extends StatelessWidget {
  const HrPresenceRegisterPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<StaffAttendanceCubit>(
    create: (_) => getIt<StaffAttendanceCubit>()..load(),
    child: const HrPresenceRegisterScreen(),
  );
}

class HrPresenceRegisterScreen extends StatelessWidget {
  /// L'heure de la tablette ; fixée par les tests.
  final DateTime Function() now;

  const HrPresenceRegisterScreen({super.key, this.now = DateTime.now});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // F5 / Ctrl+R : relire la tablette et redemander au serveur, sans
    // recharger la page web.
    return PageActionShortcut(
      action: PageAction.refresh,
      onInvoke: () => unawaited(context.read<StaffAttendanceCubit>().reload()),
      child: AppPageBackground(
        width: PageContentWidth.wide,
        // Dans la coquille, sa barre d'en-tête nomme déjà l'écran.
        appBar: ShellChrome.wraps(context)
            ? null
            : ModuleTopBar(
                eyebrow: l10n.hrPresenceEyebrow,
                title: l10n.subMenuHrPresenceRegister,
              ),
        child: BlocConsumer<StaffAttendanceCubit, StaffAttendanceState>(
          listenWhen: (previous, current) =>
              current.notice != null && previous.notice != current.notice,
          listener: (context, state) =>
              showRegisterNotice(context, state.notice!),
          buildWhen: (previous, current) =>
              previous.copyWith(notice: current.notice) != current,
          builder: (context, state) {
            final guard = StaffRegisterActions(context).leaveGuard;
            return PresenceDayExitGuard(
              guard: guard,
              child: HrRegisterLocation(
                state: state,
                cubit: context.read<StaffAttendanceCubit>(),
                guard: guard,
                child: _body(context, state),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, StaffAttendanceState state) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final l10n = AppLocalizations.of(context)!;
          final width = constraints.maxWidth;
          final neverSynced =
              state.load == StaffAttendanceLoad.ready &&
              !state.snapshot.hasEverSynced;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              RegisterBanner(state: state, width: width),
              if (neverSynced) EteeloNotice.warning(l10n.staffFileNotYetSynced),
              switch (state.load) {
                StaffAttendanceLoad.failure => StaffResultsErrorState(
                  failure: state.failure,
                  onRetry: context.read<StaffAttendanceCubit>().load,
                ),
                StaffAttendanceLoad.loading => RegisterSkeleton(
                  width: width,
                  list: state.viewMode == CollectionViewMode.list,
                ),
                StaffAttendanceLoad.ready => RegisterBody(
                  state: state,
                  width: width,
                  now: now,
                ),
              },
            ],
          );
        },
      );
}
