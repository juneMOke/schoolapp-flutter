import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_parts.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_rail.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre d'une classe : recherche, sexe, désactivés, compte, télécharger.
class RoomToolbar extends StatelessWidget {
  final RosterQuery query;
  final ClassRoster roster;
  final bool hasSuspended;
  final ValueChanged<RosterQuery> onQuery;

  /// `null` : la classe n'a pas d'élève.
  final VoidCallback? onDownload;

  const RoomToolbar({
    super.key,
    required this.query,
    required this.roster,
    required this.hasSuspended,
    required this.onQuery,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = ListsEnv.isNarrow(context);
    final search = DebouncedSearchField(
      query: query.text,
      label: l10n.clsListSearchClass,
      hint: l10n.clsListSearchClass,
      hideLabel: true,
      clearLabel: l10n.clsListSearchClear,
      onChanged: (text) => onQuery(query.copyWith(text: text)),
    );
    final gender = ListsRail<RosterGender>(
      semanticsLabel: l10n.clsListFilterLabel,
      selected: query.gender,
      onSelected: (gender) => onQuery(query.copyWith(gender: gender)),
      options: [
        RailOption(RosterGender.all, l10n.clsListFilterAll),
        RailOption(
          RosterGender.girls,
          l10n.clsListTileGirls,
          icon: Icons.female,
        ),
        RailOption(RosterGender.boys, l10n.clsListTileBoys, icon: Icons.male),
      ],
    );
    final suspended = hasSuspended
        ? FilterChip(
            label: Text(l10n.clsListShowSuspended),
            selected: query.includeSuspended,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onSelected: (on) => onQuery(query.copyWith(includeSuspended: on)),
          )
        : null;
    final count = Semantics(
      liveRegion: true,
      child: Text(
        roster.matching.length == roster.total
            ? l10n.clsListCount(roster.total)
            : l10n.clsListCountOf(roster.matching.length, roster.total),
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final download = KubaButton(
      label: l10n.clsListDownload,
      icon: Icons.file_download_outlined,
      height: AppDimensions.minTouchTarget,
      onPressed: onDownload,
    );
    if (narrow) {
      return ListsCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            search,
            gender,
            ?suspended,
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [count, download],
            ),
          ],
        ),
      );
    }
    return ListsCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: AppDimensions.clsListSearchWidth,
                  child: search,
                ),
                gender,
                ?suspended,
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          count,
          const SizedBox(width: AppSpacing.md),
          download,
        ],
      ),
    );
  }
}
