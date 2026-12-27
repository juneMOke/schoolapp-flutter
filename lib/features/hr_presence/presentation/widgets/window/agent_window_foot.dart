import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_reminder.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_sheet_button.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied : la règle du profil, le PDF de la fiche et « Envoyer un rappel ».
class AgentWindowFoot extends StatelessWidget {
  final HrPresenceFicheState state;
  final bool compact;

  const AgentWindowFoot({
    super.key,
    required this.state,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = state.profile;
    final uri = HrPresenceReminder.uriFor(
      phone: state.member?.phoneNumber,
      message: HrPresenceReminder.message(
        l10n,
        name: PersonNameFormat.given(state.agent?.firstName),
        school: _school(context),
        monthLabel: PresenceLabels.month(
          MaterialLocalizations.of(context),
          state.month,
        ),
        month: state.monthData,
      ),
    );
    final actions = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AgentWindowSheetButton(state: state),
        if (uri != null)
          Tooltip(
            message: l10n.hrPresFileRemindTooltip,
            child: KubaButton(
              label: l10n.hrPresFileRemind,
              icon: Icons.chat_bubble_outline_rounded,
              tone: KubaButtonTone.outline,
              height: AppDimensions.finCollectClose,
              onPressed: () => unawaited(_remind(context, uri)),
            ),
          ),
      ],
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      child: compact || profile == null
          ? Align(alignment: Alignment.centerRight, child: actions)
          : Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.hrPresFileProfile(
                      HrPresenceFileLabels.rule(l10n, profile),
                    ),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                actions,
              ],
            ),
    );
  }

  static Future<void> _remind(BuildContext context, Uri uri) async {
    final opened = await HrPresenceReminder.open(uri);
    if (opened || !context.mounted) return;
    AppSnackBar.showError(
      context,
      AppLocalizations.of(context)!.hrPresFileRemindFailed,
    );
  }

  /// Le nom de l'école, vide hors de la coquille.
  static String _school(BuildContext context) {
    try {
      return context.read<SchoolIdentityCubit>().state.school?.name ?? '';
    } on ProviderNotFoundException {
      return '';
    }
  }
}
