import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_student_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Pour quel élève ? » : par nom ou par classe (R6). Rend l'élève choisi.
class PosStudentPopin extends StatefulWidget {
  const PosStudentPopin({super.key});

  @override
  State<PosStudentPopin> createState() => _PosStudentPopinState();
}

class _PosStudentPopinState extends State<PosStudentPopin> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PosStudentCubit>();
    return BlocBuilder<PosStudentCubit, PosStudentState>(
      builder: (context, state) => KubaPopin(
        overtitle: l10n.boutiquePosTitle,
        title: l10n.boutiquePosForWhom,
        width: AppDimensions.boutiqueBeneficiaryDialogMaxWidth,
        head: [
          Text(
            l10n.boutiquePosStudentHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EteeloSearchField(
                    controller: _text,
                    focusNode: _focus,
                    hint: l10n.boutiquePosStudentSearch,
                    clearLabel: l10n.boutiquePosSearchClear,
                    onChanged: cubit.search,
                  ),
                  if (state.groups.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (final group in state.groups)
                          EteeloFilterChip(
                            label: group,
                            selected: state.group == group,
                            color: AppColors.bleuArdoise,
                            soft: AppColors.bleuArdoise,
                            ink: AppColors.textOnDark,
                            padTapTarget: true,
                            onTap: () => cubit.pick(group),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _results(l10n, state, cubit),
          ],
        ),
      ),
    );
  }

  Widget _results(
    AppLocalizations l10n,
    PosStudentState state,
    PosStudentCubit cubit,
  ) {
    if (state.status == PosStudentStatus.loading) {
      return const EteeloSkeletonBox(height: AppDimensions.minTouchTarget);
    }
    if (state.status == PosStudentStatus.failure) {
      return Column(
        children: [
          _message(l10n.boutiqueBeneficiaryLoadFailed),
          TextButton(
            onPressed: cubit.load,
            child: Text(l10n.boutiqueErrorRetry),
          ),
        ],
      );
    }
    if (state.waitsForInput) return _message(l10n.boutiquePosStudentStart);
    final matches = state.matches;
    if (matches.isEmpty) return _message(l10n.boutiquePosStudentNone);
    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          for (final student in matches)
            ListTile(
              enabled: student.isSelectable,
              minTileHeight: AppDimensions.minTouchTarget,
              title: Text(
                student.beneficiary.fullName,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                !student.synced
                    ? l10n.boutiqueBeneficiaryNotSynced
                    : student.isSelectable
                    ? {?student.group, ?student.levelName}.join(' · ')
                    : l10n.boutiqueBeneficiaryNoLevel,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              onTap: () => Navigator.of(context).pop(student.beneficiary),
            ),
          if (state.hasMore) _message(l10n.boutiquePosStudentMore),
        ],
      ),
    );
  }

  Widget _message(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    ),
  );
}
