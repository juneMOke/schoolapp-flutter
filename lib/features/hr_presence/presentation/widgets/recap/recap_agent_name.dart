import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';

/// « NOM POST-NOM Prénom », en entier : il passe à la ligne, jamais coupé.
class RecapAgentName extends StatelessWidget {
  final HrAttendanceAgent agent;

  const RecapAgentName(this.agent, {super.key});

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelLarge.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
    );
    return Text.rich(
      TextSpan(
        text: PersonNameFormat.family(
          lastName: agent.lastName,
          surname: agent.middleName,
        ),
        children: [
          TextSpan(
            text: ' ${PersonNameFormat.given(agent.firstName)}',
            style: style.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      style: style,
    );
  }
}
