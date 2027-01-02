import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/direction_touch.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le dernier geste de la direction, dit à l'enseignant comme à elle-même.
class DirectionNotice extends StatelessWidget {
  final DirectionTouch touch;

  const DirectionNotice({super.key, required this.touch});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final by = touch.by ?? l10n.crsDirSomeone;
    final date = SuiviLabels.date(context, touch.at.toLocal());
    return EteeloNotice.tinted(
      icon: Icons.account_balance_outlined,
      ink: AppColors.bleuArdoise,
      background: AppColors.bleuArdoiseSoft,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      message: switch (touch.gesture) {
        DirectionGesture.created => l10n.crsDirCreated(by, date),
        DirectionGesture.modified => l10n.crsDirModified(by, date),
        DirectionGesture.announced => l10n.crsDirAnnounced(by, date),
        DirectionGesture.drafted => l10n.crsDirDrafted(by, date),
      },
    );
  }
}
