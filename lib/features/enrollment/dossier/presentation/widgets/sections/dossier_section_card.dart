import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_section_header.dart';

/// Le bouton d'en-tête d'une section : « Modifier » ou « Ajouter » (I1).
class DossierSectionAction {
  final String label;
  final VoidCallback onTap;

  const DossierSectionAction({required this.label, required this.onTap});
}

/// Une section ouverte en modification : les champs, et le pied pleine
/// largeur (consigne ou message rouge, « Annuler » · « Enregistrer »).
class DossierSectionEdit {
  final Widget form;
  final Widget footer;

  const DossierSectionEdit({required this.form, required this.footer});
}

/// `PdSection` (bloc C) : en-tête numéroté à la teinte de l'étape, liseré à
/// gauche, corps en lecture — ou en formulaire quand [edit] est donné (lot
/// « modification ») : fondu enchaîné de 220 (Q13), les champs descendent
/// de 6, le bord prend la teinte du bloc, « En modification » (M2).
///
/// M5 : au survol, l'ombre se creuse et « Modifier » passe de 0,8 à 1 ; au
/// doigt il reste à 0,8, lisible.
class DossierSectionCard extends StatefulWidget {
  final DossierSection section;
  final Widget body;

  /// Le formulaire de la section ouverte ; `null` = lecture.
  final DossierSectionEdit? edit;

  /// M4 : change à chaque enregistrement — un halo vert part du bord.
  final Object? haloId;
  final String? subtitle;

  /// Point ocre près du titre : la section porte un manque (R4).
  final bool incomplete;
  final DossierSectionAction? action;

  const DossierSectionCard({
    super.key,
    required this.section,
    required this.body,
    this.edit,
    this.haloId,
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
    final edit = widget.edit;
    final form = edit?.form;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DossierSectionHeader(
          section: widget.section,
          subtitle: widget.subtitle,
          incomplete: widget.incomplete,
          action: form == null ? widget.action : null,
          editing: form != null,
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
              child: form == null
                  ? widget.body
                  : EtRiseIn(
                      duration: reduce ? Duration.zero : AppMotion.layout,
                      curve: AppMotion.outCurve,
                      offset: const Offset(0, -AppDimensions.motionRiseSmall),
                      child: form,
                    ),
            ),
          ),
        ),
        if (edit != null) ...[
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          edit.footer,
        ],
      ],
    );
    return EtHalo(
      haloId: widget.haloId,
      color: AppColors.gestureOk,
      repeat: 1,
      borderRadius: AppRadius.brLg,
      child: _frame(content, tone, form != null, reduce),
    );
  }

  Widget _frame(Widget content, Color tone, bool editing, bool reduce) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : AppMotion.medium,
        curve: AppMotion.outCurve,
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brLg,
          border: Border.all(
            color: editing ? tone : AppColors.border,
            width: editing ? PdDim.editBorder : 1,
          ),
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
