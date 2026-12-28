import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_identity.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 3 · Élève » : la saisie assistée (R1). La frappe filtre aussi la liste ;
/// le panneau propose au plus [maxSuggestions] élèves, « {n} élèves trouvés ·
/// ↑ ↓ pour choisir, Entrée pour ouvrir » ; la suggestion choisie ouvre le
/// compte (I1). Échap ferme le panneau puis vide le champ.
class CashierSuggestField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  /// Les élèves que la frappe désigne, dans l'ordre de la liste.
  final List<CashierStudent> Function(String text) suggest;

  /// « 1ère primaire · GO-26-0114 » sous le nom.
  final String Function(CashierStudent student) metaOf;
  final ValueChanged<String> onChanged;
  final ValueChanged<CashierStudent> onOpen;

  static const maxSuggestions = 7;

  const CashierSuggestField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.suggest,
    required this.metaOf,
    required this.onChanged,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) => RawAutocomplete<CashierStudent>(
        textEditingController: controller,
        focusNode: focusNode,
        optionsBuilder: (value) => value.text.trim().isEmpty
            ? const <CashierStudent>[]
            : suggest(value.text).take(maxSuggestions),
        displayStringForOption: (_) => controller.text,
        onSelected: (student) {
          focusNode.unfocus();
          onOpen(student);
        },
        fieldViewBuilder: (context, ctl, focus, submit) => CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () {
              if (ctl.text.isEmpty) return focus.unfocus();
              ctl.clear();
              onChanged('');
            },
          },
          child: EteeloSearchField(
            controller: ctl,
            focusNode: focus,
            hint: l10n.finBillStudentHint,
            clearLabel: l10n.finBillClearSearch,
            radius: AppRadius.brSm,
            height: AppDimensions.minTouchTarget,
            onChanged: onChanged,
            onSubmitted: (_) => submit(),
          ),
        ),
        optionsViewBuilder: (context, onSelected, options) => _Panel(
          width: box.maxWidth,
          options: options.toList(),
          found: suggest(controller.text).length,
          query: controller.text,
          metaOf: metaOf,
          onSelected: onSelected,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final double width;
  final List<CashierStudent> options;

  /// Tous ceux que la frappe désigne, au-delà des proposés.
  final int found;
  final String query;
  final String Function(CashierStudent) metaOf;
  final ValueChanged<CashierStudent> onSelected;

  const _Panel({
    required this.width,
    required this.options,
    required this.found,
    required this.query,
    required this.metaOf,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: EtRiseIn(
          offset: const Offset(0, -AppDimensions.finBillSuggestRise),
          fromScale: AppDimensions.finBillSuggestScale,
          duration: AppMotion.medium,
          child: Container(
            decoration: ResultsPanel.decoration(radius: AppRadius.md.x),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: width,
                maxHeight: AppDimensions.finBillSuggestMaxHeight,
              ),
              child: Material(
                color: AppColors.surfaceRaised,
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: Text(
                        l10n.finBillSuggestHead(found),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (final (i, student) in options.indexed)
                      _Option(
                        student: student,
                        meta: metaOf(student),
                        query: query,
                        highlighted: i == highlighted,
                        onTap: () => onSelected(student),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final CashierStudent student;
  final String meta;
  final String query;
  final bool highlighted;
  final VoidCallback onTap;

  const _Option({
    required this.student,
    required this.meta,
    required this.query,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (highlighted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Scrollable.ensureVisible(context);
      });
    }
    // Le fond passe d'un nom à l'autre en fondu, au clavier aussi (M1).
    return AnimatedContainer(
      duration: etDuration(context, AppMotion.fast),
      color: highlighted ? AppColors.rowHoverWarm : AppColors.surfaceRaised,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CashierIdentity(
                      student: student,
                      meta: meta,
                      query: query,
                      monoMeta: false,
                    ),
                  ),
                  if (highlighted) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.finBillSuggestOpen,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: AppDimensions.detailMiniIconSize,
                      color: AppColors.bleuProfond,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
