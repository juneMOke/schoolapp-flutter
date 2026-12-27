import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_attendance_report_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_dashboard_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_context.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_dashboard_screen.dart';

export 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_dashboard_screen.dart';

/// RH · Présences ▸ Tableau de bord (v2) — le personnel est-il là ?
///
/// Deux temps séparés : « Aujourd'hui », dont « Ce matin » se lit toujours au
/// registre de la tablette, et « Sur la période », dont tuiles, graphique,
/// calendrier, liste et PDF répondent à une seule question. Le serveur la
/// calcule, ou la tablette sans réseau, et l'écran le dit.
class HrPresenceDashboardPage extends StatelessWidget {
  const HrPresenceDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => TightTextTheme(
    child: MultiBlocProvider(
      providers: [
        BlocProvider<HrPresenceDashboardCubit>(
          create: (context) =>
              getIt<HrPresenceDashboardCubit>()
                ..start(yearStart: HrPresenceContext.yearStart(context)),
        ),
        BlocProvider<HrPresenceTodayCubit>(
          create: (_) => getIt<HrPresenceTodayCubit>()..start(),
        ),
        BlocProvider<HrAttendanceReportCubit>(
          create: (_) => getIt<HrAttendanceReportCubit>(),
        ),
      ],
      child: const HrPresenceDashboardScreen(),
    ),
  );
}
