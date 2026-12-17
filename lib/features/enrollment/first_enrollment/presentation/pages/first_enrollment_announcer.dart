import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Après chaque recherche (liste, critère, tri, vue, page), le nombre
/// d'élèves trouvés est annoncé aux lecteurs d'écran (§6.2, Q13).
BlocListener<FirstEnrollmentListCubit, FirstEnrollmentListState>
firstEnrollmentResultsAnnouncer() =>
    BlocListener<FirstEnrollmentListCubit, FirstEnrollmentListState>(
      listenWhen: (p, c) => p.query != c.query && c.view != null,
      listener: (context, state) {
        final view = state.view;
        if (view == null) return;
        SemanticsService.sendAnnouncement(
          View.of(context),
          AppLocalizations.of(context)!.feStudents(view.matchCount),
          Directionality.of(context),
        );
      },
    );
