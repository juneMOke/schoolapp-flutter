import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_edit_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bouton d'en-tête d'une section : « Modifier » ou « Ajouter » (I1).
class DossierSectionAction {
  final String label;
  final VoidCallback onTap;

  const DossierSectionAction({required this.label, required this.onTap});
}

/// `PdSection` (bloc C) : en-tête numéroté à la teinte de l'étape, liseré à
/// gauche, corps en lecture — ou en formulaire quand [form] est donné (lot
/// « modification » : fondu enchaîné, Q13).
///
/// M5 : au survol, l'ombre se creuse et « Modifier » passe de 0,8 à 1 ; au
/// doigt il reste à 0,8, lisible.
class DossierSectionCard extends StatefulWidget {
  final DossierSection section;
  final Widget body;

  /// Le formulaire de la section ouverte ; `null` = lecture.
  final Widget? form;
  final String? subtitle;

  /// Point ocre près du titre : la section porte un manque (R4).
  final bool incomplete;
  final DossierSectionAction? action;

  const DossierSectionCard({
    super.key,
    required this.section,
    required this.body,
    this.form,
    this.subtitle,
    this.incomplete = false,
    this.action,
  });

  @override
  State<DossierSectionCard> createState() => _DossierSectionCardState();
}

class _DossierSectionCardState extends State<DossierSectionCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final reduce = etReduceMotion(context);
    final tone = widget.section.tone;
    final form = widget.form;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          section: widget.section,
          subtitle: widget.subtitle,
          incomplete: widget.incomplete,
          action: form == null ? widget.action : null,
          actionOpacity: _hover ? 1 : PdDim.editRestOpacity,
          reduce: reduce,
        ),
        const Divider(height: 1, thickness: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: AnimatedSwitcher(
            duration: reduce ? Duration.zero : AppMotion.standard,
            // Calé en haut à gauche : la pile par défaut centrerait un corps
            // plus étroit que la carte (carte de tuteur, encadrés).
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.topStart,
              children: [...previous, ?current],
            ),
            child: KeyedSubtree(
              key: ValueKey(form != null),
              child: form ?? widget.body,
            ),
          ),
        ),
      ],
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : AppMotion.medium,
        curve: AppMotion.outCurve,
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: form != null ? tone : AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.gestureShadow,
              offset: Offset(
                0,
                _hover ? PdDim.hoverShadowY : PdDim.restShadowY,
              ),
              blurRadius: _hover ? PdDim.hoverShadowBlur : PdDim.restShadowBlur,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.brLg,
          child: Stack(
            children: [
              content,
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: PdDim.sectionAccent,
                child: ColoredBox(color: tone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final DossierSection section;
  final String? subtitle;
  final bool incomplete;
  final DossierSectionAction? action;
  final double actionOpacity;
  final bool reduce;

  const _Header({
    required this.section,
    required this.subtitle,
    required this.incomplete,
    required this.action,
    required this.actionOpacity,
    required this.reduce,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = section.tone;
    final action = this.action;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [PdTones.soft(tone), AppColors.surfaceRaised],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: PdDim.sectionIcon,
              height: PdDim.sectionIcon,
              decoration: BoxDecoration(
                color: tone,
                borderRadius: AppRadius.brSm,
              ),
              child: Icon(
                section.icon,
                size: PdDim.sectionGlyph,
                color: AppColors.textOnDark,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              '${section.number}',
              style: AppTypography.labelSmall.copyWith(color: tone),
            ),
            const SizedBox(width: AppSpacing.tight),
            Expanded(child: _title(l10n)),
            if (action != null) ...[
              const SizedBox(width: AppSpacing.sm),
              AnimatedOpacity(
                opacity: actionOpacity,
                duration: reduce ? Duration.zero : AppMotion.fast,
                child: DossierEditButton(
                  label: action.label,
                  tone: tone,
                  onTap: action.onTap,
                  semanticLabel: l10n.pdEditSection(section.title(l10n)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _title(AppLocalizations l10n) {
    final subtitle = this.subtitle;
    final title = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: section.title(l10n)),
          if (incomplete)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Semantics(
                label: l10n.pdSectionIncomplete,
                child: Container(
                  margin: const EdgeInsets.only(left: AppSpacing.sm),
                  width: PdDim.sectionDot,
                  height: PdDim.sectionDot,
                  decoration: const BoxDecoration(
                    color: AppColors.warning,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
      style: AppTypography.titleMedium.copyWith(
        fontFamily: AppTypography.displayMedium.fontFamily,
        color: AppColors.bleuProfond,
      ),
    );
    if (subtitle == null) return title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
