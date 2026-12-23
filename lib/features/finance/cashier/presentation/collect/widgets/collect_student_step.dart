import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_buttons.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_target.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_target_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Mauvais élève » : à qui revient ce versement. Une recherche parmi les
/// inscrits de l'année ; une fois l'élève retenu, l'encaissement passe sur
/// son compte, et « Rétablir » revient à celui d'origine.
class CollectStudentStep extends StatefulWidget {
  final CollectCorrection correction;
  final String academicYearId;
  final ValueChanged<PaymentCorrectionTarget?> onChanged;

  const CollectStudentStep({
    super.key,
    required this.correction,
    required this.academicYearId,
    required this.onChanged,
  });

  @override
  State<CollectStudentStep> createState() => _CollectStudentStepState();
}

class _CollectStudentStepState extends State<CollectStudentStep> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search(String query) =>
      context.read<PaymentCorrectionTargetCubit>().search(
        query: query,
        academicYearId: widget.academicYearId,
        excludeStudentId: widget.correction.origin.studentId,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final target = widget.correction.target;
    final student = widget.correction.student;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.finCollectHeadPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.paymentCorrectionStudentLabel,
                style: CollectLook.serif(
                  AppColors.financeInk,
                  AppDimensions.finCollectStepTitle,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (target != null)
              ..._chosen(
                l10n,
                target,
                student.lastName,
                student.surname,
                student.firstName,
              )
            else
              ..._picker(l10n),
          ],
        ),
      ),
    );
  }

  List<Widget> _chosen(
    AppLocalizations l10n,
    PaymentCorrectionTarget target,
    String last,
    String surname,
    String first,
  ) => [
    Text(
      PersonNameFormat.full(
        lastName: target.lastName,
        surname: target.surname,
        firstName: target.firstName,
      ),
      style: CollectLook.text(AppColors.financeInk, weight: FontWeight.w700),
    ),
    Text(
      l10n.paymentCorrectionMovedFrom(
        PersonNameFormat.full(
          lastName: last,
          surname: surname,
          firstName: first,
        ),
      ),
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    ),
    const SizedBox(height: AppSpacing.sm),
    Align(
      alignment: Alignment.centerLeft,
      child: CollectButton(
        label: l10n.paymentCorrectionRestoreStudent,
        icon: Icons.undo_rounded,
        tone: CollectButtonTone.outline,
        onPressed: () => widget.onChanged(null),
      ),
    ),
  ];

  List<Widget> _picker(AppLocalizations l10n) => [
    EteeloTextInput(
      controller: _query,
      label: l10n.paymentCorrectionStudentSearchLabel,
      onChanged: _search,
    ),
    BlocBuilder<PaymentCorrectionTargetCubit, PaymentCorrectionTargetState>(
      builder: (context, state) => Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final r in state.results)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                ),
                title: Text(
                  PersonNameFormat.full(
                    lastName: r.lastName,
                    surname: r.surname,
                    firstName: r.firstName,
                  ),
                  style: CollectLook.text(AppColors.financeInk),
                ),
                subtitle: r.levelName == null ? null : Text(r.levelName!),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                ),
                onTap: () => widget.onChanged(r),
              ),
            if (state.query.trim().isNotEmpty && state.results.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  l10n.paymentCorrectionStudentNoResult,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  ];
}
