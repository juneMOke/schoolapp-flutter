import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « ← Encaissement › 1ère primaire › Banza Kasongo Josué » : le premier
/// maillon ramène à la liste, à la même position (I2, M5).
class AccountBreadcrumb extends StatelessWidget {
  final String? levelName;
  final AccountStudent? student;
  final VoidCallback onBack;

  /// Un dernier maillon après l'élève (« Encaisser ») ; l'élève redevient
  /// alors un lien vers son compte.
  final String? tail;
  final VoidCallback? onStudent;

  const AccountBreadcrumb({
    super.key,
    required this.levelName,
    required this.student,
    required this.onBack,
    this.tail,
    this.onStudent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    const chevron = Icon(
      Icons.chevron_right,
      size: AppDimensions.detailMiniIconSize,
      color: AppColors.textMuted,
    );
    final s = student;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          TextButton.icon(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back,
              size: AppDimensions.detailMiniIconSize,
            ),
            label: Text(l10n.finBillSubMenu),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.bleuArdoise,
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              padding: EdgeInsets.zero,
              textStyle: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (levelName case final level?) ...[
            chevron,
            Text(level, style: style),
          ],
          if (s != null) ...[chevron, _student(s, style)],
          if (tail case final t?) ...[chevron, Text(t, style: _strong(style))],
        ],
      ),
    );
  }

  TextStyle _strong(TextStyle style) =>
      style.copyWith(color: AppColors.financeInk, fontWeight: FontWeight.w700);

  Widget _student(AccountStudent s, TextStyle style) {
    final name = PersonNameFormat.full(
      lastName: s.lastName,
      surname: s.surname,
      firstName: s.firstName,
    );
    final open = onStudent;
    if (tail == null || open == null) {
      return Text(name, style: _strong(style));
    }
    return TextButton(
      onPressed: open,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.bleuArdoise,
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        padding: EdgeInsets.zero,
        textStyle: style.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Text(name),
    );
  }
}
