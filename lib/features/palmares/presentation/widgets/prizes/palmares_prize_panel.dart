import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une carte de prix : son titre, « Imprimer » et son contenu.
class PalmaresPrizePanel extends StatelessWidget {
  final IconData icon;
  final bool gold;
  final String title;
  final String subtitle;

  /// `null` : rien à imprimer (encore).
  final Future<Either<Failure, PrintableDocument>> Function(
    PalmaresRepository repository,
  )?
  onPrint;
  final Widget child;

  const PalmaresPrizePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.gold = false,
    this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    final narrow = ResultsHeroFrame.isNarrow(context);
    final print = onPrint == null
        ? null
        : PalmaresPrintButton(title: title, load: onPrint!);
    return ResultsBoardCard(
      large: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            large: true,
            icon: icon,
            ink: gold ? AppColors.rdAlmostInk : AppColors.bleuArdoise,
            soft: gold ? AppColors.rpvGoldSoft : AppColors.rdEye,
            title: title,
            subtitle: subtitle,
            action: narrow ? null : print,
            below: narrow ? print : null,
          ),
          child,
        ],
      ),
    );
  }
}

/// « Imprimer » d'une carte. ⚠️ Chaque impression consomme un numéro de
/// pièce : grisé pendant qu'un document se prépare.
class PalmaresPrintButton extends StatelessWidget {
  final String title;
  final Future<Either<Failure, PrintableDocument>> Function(
    PalmaresRepository repository,
  )
  load;

  const PalmaresPrintButton({
    super.key,
    required this.title,
    required this.load,
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PalmaresPrintCubit, PalmaresPrintState>(
        buildWhen: (p, c) => p.busy != c.busy,
        builder: (context, state) => ResultsBoardButton(
          icon: Icons.print_outlined,
          label: AppLocalizations.of(context)!.rplBlockPrint,
          height: AppDimensions.rdHeroButton - 2,
          onPressed: state.busy
              ? null
              : () => unawaited(
                  context.read<PalmaresPrintCubit>().print(
                    title,
                    () => load(GetIt.instance<PalmaresRepository>()),
                  ),
                ),
        ),
      );
}

/// Le contenu d'une carte de prix : il charge, il échoue, ou il est là.
class PalmaresPrizeBody<T> extends StatelessWidget {
  static const _notOffered = {'CIBLE_NOT_OFFERED', 'SCOPE_NOT_OFFERED'};

  final T? value;
  final Failure? failure;
  final VoidCallback onRetry;
  final Widget Function(T value) builder;

  const PalmaresPrizeBody({
    super.key,
    required this.value,
    required this.failure,
    required this.onRetry,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = this.failure;
    if (failure is ApiValidationFailure &&
        _notOffered.contains(failure.detailCode)) {
      return EteeloEmptyResult(
        medallionIcon: Icons.event_busy_outlined,
        label: l10n.rpvPrizesNotOffered,
        description: l10n.rpvPrizesNotOfferedText,
      );
    }
    if (failure != null) {
      return ClassResultsErrorState(
        failure: failure,
        onRetry: onRetry,
        onReconnect: () =>
            context.read<AuthBloc>().add(const AuthLogoutRequested()),
        onContactAdmin: resultatsContactSupport,
      );
    }
    final value = this.value;
    return value == null
        ? const EteeloBarRowsSkeleton(rows: 4)
        : builder(value);
  }
}
