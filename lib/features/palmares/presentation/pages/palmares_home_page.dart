import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_page_header.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/pages/palmares_home_body.dart';
import 'package:school_app_flutter/features/palmares/presentation/pages/palmares_home_scope.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_location.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_refresh_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Palmarès — **la liste de proclamation de chaque classe**, à
/// lire, imprimer et proclamer. Tout est calculé par le serveur (règle 14),
/// sur la question de l'adresse : périmètre, période, onglet.
class PalmaresHomePage extends StatelessWidget {
  const PalmaresHomePage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PalmaresHomeScope(child: PalmaresHomeView());
}

/// La vue, sous des blocs fournis par l'appelant (la page, ou un test).
class PalmaresHomeView extends StatefulWidget {
  const PalmaresHomeView({super.key});

  @override
  State<PalmaresHomeView> createState() => _PalmaresHomeViewState();
}

class _PalmaresHomeViewState extends State<PalmaresHomeView> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _onYear(context, context.read<AcademicYearContextBloc>().state);
  }

  /// L'année connue : les classes pour les listes, puis la question de
  /// l'adresse (un F5 la retrouve).
  void _onYear(BuildContext context, AcademicYearContextState state) {
    final year = state.context?.academicYear.id;
    if (year == null) return;
    context.read<ClassroomOfflineBloc>().add(
      OfflineClassroomsRequested(academicYearId: year),
    );
    unawaited(PalmaresLocation.ask(context, PalmaresLocation.opening(context)));
  }

  static String _today(BuildContext context, String? raw) {
    if (raw == null) return '—';
    final day = DateTime.tryParse(raw);
    return day == null ? raw : ResultsFormat.day(context, day);
  }

  /// Une pièce reçue s'ouvre une fois ; un refus se dit sans quitter la page.
  Future<void> _onPrinted(BuildContext context, PalmaresPrintState s) async {
    final l10n = AppLocalizations.of(context)!;
    final failure = s.failure;
    if (failure != null) {
      AppSnackBar.showError(context, switch (failure) {
        NetworkFailure() => l10n.rclDocumentOffline,
        TooManyRequestsFailure() => l10n.rclDocumentBusy,
        UnauthorizedFailure() => l10n.rclDocumentForbidden,
        _ => l10n.rclDocumentFailed,
      });
      return;
    }
    final document = s.document;
    if (document == null) return;
    await showEteeloDocumentViewer(
      context,
      title: s.title ?? l10n.palmaresTitle,
      document: document,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocListener(
      listeners: [
        BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
          listenWhen: (p, c) =>
              p.context?.academicYear.id != c.context?.academicYear.id,
          listener: _onYear,
        ),
        BlocListener<PalmaresPrintCubit, PalmaresPrintState>(
          listenWhen: (p, c) => p.ticket != c.ticket,
          listener: (context, s) => unawaited(_onPrinted(context, s)),
        ),
      ],
      child: PalmaresLocation(
        child: TreasuryRefreshScope(
          onRefresh: context.read<PalmaresProclamationCubit>().retry,
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlocBuilder<
                  PalmaresProclamationCubit,
                  PalmaresProclamationState
                >(
                  buildWhen: (p, c) =>
                      p.proclamation?.entete != c.proclamation?.entete,
                  builder: (context, state) {
                    final header = state.proclamation?.entete.base;
                    return EteeloPageHeader(
                      eyebrow: l10n.menuResultats,
                      title: l10n.palmaresTitle,
                      subtitle: header == null
                          ? l10n.rtbPageSubtitleNoYear
                          : l10n.rplPageSubtitle(
                              header.anneeScolaire,
                              _today(context, header.aujourdhui),
                              header.seuil,
                            ),
                    );
                  },
                ),
                const SizedBox(height: AppDimensions.spacingL),
                const PalmaresHomeBody(),
                const SizedBox(height: AppDimensions.spacingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
