import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le matricule de l'agent : celui du serveur, sinon le provisoire de la
/// tablette, en ambre ; à défaut des deux, « en attente ».
class HrFileNumber extends StatelessWidget {
  final StaffMember member;

  const HrFileNumber({super.key, required this.member});

  @override
  Widget build(BuildContext context) => Text(
    member.displayNumber ?? AppLocalizations.of(context)!.staffNumberPending,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.labelSmall.copyWith(
      fontFamily: 'Roboto Mono',
      fontWeight: FontWeight.w400,
      color: member.staffNumber == null
          ? AppColors.staffPartialInk
          : AppColors.textMutedAa,
    ),
  );
}

/// « Nom Post-nom », sans le prénom.
String hrFileFamilyName(StaffMember member) => [
  member.lastName,
  member.middleName ?? '',
].map((part) => part.trim()).where((part) => part.isNotEmpty).join(' ');
