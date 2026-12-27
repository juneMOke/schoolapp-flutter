import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_attendance_report_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_context.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_body.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_window_opener.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/hr_fiche_location.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// RH · Présences ▸ Fiche individuelle — le profil de présence de chaque
/// agent, sur le mois ou l'année, et la fenêtre de l'un d'eux. En ligne, les
/// chiffres du serveur ; hors ligne, ceux de la tablette.
class HrPresenceFichePage extends StatelessWidget {
  const HrPresenceFichePage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => getIt<HrPresenceProfilesCubit>(
          param1: HrPresenceContext.yearStart(context),
        )..load(),
      ),
      BlocProvider<HrAttendanceReportCubit>(
        create: (_) => getIt<HrAttendanceReportCubit>(),
      ),
    ],
    child: const HrPresenceFicheScreen(),
  );
}

class HrPresenceFicheScreen extends StatelessWidget {
  const HrPresenceFicheScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceProfilesCubit>();
    return PageActionShortcut(
      action: PageAction.refresh,
      onInvoke: () => unawaited(cubit.refresh()),
      child: AppPageBackground(
        width: PageContentWidth.wide,
        appBar: ShellChrome.wraps(context)
            ? null
            : ModuleTopBar(
                eyebrow: l10n.hrPresenceEyebrow,
                title: l10n.subMenuHrPresenceFiche,
              ),
        child: FicheWindowOpener(
          child: BlocBuilder<HrPresenceProfilesCubit, HrPresenceProfilesState>(
            builder: (context, state) => HrFicheLocation(
              state: state,
              cubit: cubit,
              child: FicheBody(state: state),
            ),
          ),
        ),
      ),
    );
  }
}
