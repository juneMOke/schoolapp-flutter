import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_cells.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_utils.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Appelle le numéro (I5, lien `tel:`).
void dossierCall(String phone) =>
    launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));

String dossierRelation(AppLocalizations l10n, LocalParent p) =>
    EnrollmentSummaryUtils.relationshipLabel(
      RelationshipType.fromString(p.relationshipType.apiValue),
      l10n,
    );

/// Section 4 en lecture (D5) : une carte par tuteur ; sans tuteur, le
/// pointillé rouge « Ajouter un tuteur » (I4). Pas de retrait (F3).
class DossierGuardiansRead extends StatelessWidget {
  final DossierFacts facts;
  final VoidCallback? onEdit;

  const DossierGuardiansRead({super.key, required this.facts, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parents = facts.view.detail.parents;
    if (parents.isEmpty) {
      return DossierDashedEmpty(
        icon: Icons.person_add_alt_outlined,
        title: l10n.pdTodoAddGuardian,
        hint: l10n.pdEmptyGuardianHint,
        tone: AppColors.error,
        onTap: onEdit,
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final columns = dossierWideCard(box.maxWidth) ? 2 : 1;
        final width = columns == 1
            ? box.maxWidth
            : (box.maxWidth - AppSpacing.md) / columns;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final p in parents)
              SizedBox(
                width: width.clamp(0, PdDim.guardianCardMaxWidth).toDouble(),
                child: _GuardianCard(parent: p),
              ),
          ],
        );
      },
    );
  }
}

class _GuardianCard extends StatelessWidget {
  final LocalParent parent;

  const _GuardianCard({required this.parent});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = DossierSection.guardians.tone;
    final relation = dossierRelation(l10n, parent);
    final phones = DossierFacts.phonesOf(parent);
    final name = DossierTexts.parentName(parent);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: PdTones.faint(tone),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: PdTones.line(tone)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: PdDim.guardianAvatar / 2,
            backgroundColor: tone,
            child: Text(
              DossierTexts.parentInitials(parent),
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.textOnDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    _RolePill(
                      text: parent.primaryGuardian
                          ? l10n.pdGuardianRolePrimary(relation)
                          : relation,
                      tone: tone,
                    ),
                  ],
                ),
                for (final phone in phones)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          DossierFacts.displayPhone(phone),
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        // Un ancien numéro tronqué se lit, sans « Appeler ».
                        if (PhoneNumberFormat.isCompleteE164(phone))
                          DossierCallButton(phone: phone, name: name),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  final String text;
  final Color tone;

  const _RolePill({required this.text, required this.tone});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: PdTones.line(tone)),
    ),
    child: Text(text, style: AppTypography.labelSmall.copyWith(color: tone)),
  );
}

/// « Appeler » : pilule verte, cible de 48 dp.
class DossierCallButton extends StatelessWidget {
  final String phone;
  final String name;

  const DossierCallButton({super.key, required this.phone, required this.name});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.pdCallName(name),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1,
          child: FilledButton.icon(
            onPressed: () => dossierCall(phone),
            icon: const Icon(Icons.call_outlined, size: PdDim.callGlyph),
            label: Text(l10n.pdCall),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.vertSavane,
              foregroundColor: AppColors.textOnDark,
              minimumSize: const Size(0, PdDim.editHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              textStyle: AppTypography.labelLarge,
              shape: const StadiumBorder(),
            ),
          ),
        ),
      ),
    );
  }
}
