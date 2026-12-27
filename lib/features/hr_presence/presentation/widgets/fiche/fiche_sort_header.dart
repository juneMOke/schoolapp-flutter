import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête terre cuite d'un tableau de la fiche.
class FicheHeaderBar extends StatelessWidget {
  final List<Widget> children;

  const FicheHeaderBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.terreCuite,
    child: Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.hrPresFileRowEdge + AppSpacing.md,
        right: AppSpacing.md,
      ),
      child: Row(children: children),
    ),
  );

  static TextStyle get style => AppTypography.labelMedium.copyWith(
    color: AppColors.textOnDark,
    fontWeight: FontWeight.w700,
    letterSpacing: AppTypography.capsLetterSpacing,
  );
}

/// Un intitulé qui trie : souligné et fléché quand c'est lui, deux chevrons
/// sinon ; le retoucher inverse.
class FicheSortHeader extends StatelessWidget {
  final String label;
  final HrProfileSort sort;
  final HrPresenceProfilesState state;
  final bool centered;

  const FicheSortHeader({
    super.key,
    required this.label,
    required this.sort,
    required this.state,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = state.sort == sort;
    void tap() => context.read<HrPresenceProfilesCubit>().sortBy(sort);
    return Semantics(
      button: true,
      label: !active
          ? label
          : state.ascending
          ? l10n.hrPresFileSortAscending(label)
          : l10n.hrPresFileSortDescending(label),
      onTap: tap,
      excludeSemantics: true,
      child: InkWell(
        onTap: tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            mainAxisAlignment: centered
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: FicheHeaderBar.style.copyWith(
                    decoration: active ? TextDecoration.underline : null,
                    decorationColor: AppColors.textOnDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                !active
                    ? Icons.unfold_more_rounded
                    : state.ascending
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: AppSpacing.gridGap,
                color: AppColors.textOnDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
