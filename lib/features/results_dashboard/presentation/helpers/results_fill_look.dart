import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'allure d'un état de saisie (R5) : couleurs, icône et nom.
class ResultsFillLook {
  final Color color;
  final Color ink;
  final Color soft;

  /// Le fond plein d'une case de classe (« A », « B »).
  final Color cell;
  final IconData icon;
  final String label;

  /// Le nom court du téléphone (« Presque »).
  final String shortLabel;

  const ResultsFillLook._({
    required this.color,
    required this.ink,
    required this.soft,
    required this.cell,
    required this.icon,
    required this.label,
    String? shortLabel,
  }) : shortLabel = shortLabel ?? label;

  factory ResultsFillLook.of(AppLocalizations l10n, ResultsFillState state) {
    ResultsFillLook neutral(IconData icon, String label) => ResultsFillLook._(
      color: AppColors.rdNeutral,
      ink: AppColors.rdNeutralInk,
      soft: AppColors.rdNeutralSoft,
      cell: AppColors.rdNeutralCell,
      icon: icon,
      label: label,
    );
    return switch (state) {
      ResultsFillState.ready => ResultsFillLook._(
        color: AppColors.rdReady,
        ink: AppColors.rdReadyInk,
        soft: AppColors.rdReadySoft,
        cell: AppColors.rdReadyCell,
        icon: Icons.check_circle_outline_rounded,
        label: l10n.rdStateReady,
      ),
      ResultsFillState.almost => ResultsFillLook._(
        color: AppColors.rdAlmost,
        ink: AppColors.rdAlmostInk,
        soft: AppColors.rdAlmostSoft,
        cell: AppColors.rdAlmostCell,
        icon: Icons.schedule_rounded,
        label: l10n.rdStateAlmost,
        shortLabel: l10n.rdStateAlmostShort,
      ),
      ResultsFillState.late => ResultsFillLook._(
        color: AppColors.rdLate,
        ink: AppColors.rdLateInk,
        soft: AppColors.rdLateSoft,
        cell: AppColors.rdLateCell,
        icon: Icons.warning_amber_rounded,
        label: l10n.rdStateLate,
      ),
      ResultsFillState.noGrid => neutral(
        Icons.info_outline_rounded,
        l10n.rdStateNoGrid,
      ),
      ResultsFillState.noStudent => neutral(
        Icons.person_off_outlined,
        l10n.rdStateNoStudent,
      ),
      ResultsFillState.upcoming => neutral(
        Icons.calendar_today_outlined,
        l10n.rdStateUpcoming,
      ),
      ResultsFillState.unknown => neutral(
        Icons.help_outline_rounded,
        l10n.rdStateUnknown,
      ),
    };
  }

  /// L'état d'un groupe : celui de sa classe la moins avancée.
  static ResultsFillState worst(Iterable<ResultsFillState> states) {
    for (final state in const [
      ResultsFillState.late,
      ResultsFillState.almost,
      ResultsFillState.ready,
    ]) {
      if (states.contains(state)) return state;
    }
    return states.firstOrNull ?? ResultsFillState.unknown;
  }

  /// « 7e A » → « A » ; un nom d'un seul mot reste entier.
  static String letter(String name) => name.trim().split(RegExp(r'\s+')).last;

  /// « 5ème période (P5) ».
  static String stage(ResultsFillStage stage) => [
    ?stage.label,
    if (stage.code != null)
      stage.label == null ? stage.code! : '(${stage.code})',
  ].join(' ');
}
