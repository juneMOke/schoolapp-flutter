import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_choice_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Libellé, code et famille.
class EditorIdentity extends StatefulWidget {
  final ArticleEditorCubit cubit;

  const EditorIdentity({super.key, required this.cubit});

  @override
  State<EditorIdentity> createState() => _EditorIdentityState();
}

class _EditorIdentityState extends State<EditorIdentity> {
  /// La longueur d'un code neuf (R1) ; un code repris peut être plus long.
  static const _codeLength = 6;
  late final _label = TextEditingController(text: widget.cubit.state.label);
  late final _code = TextEditingController(text: widget.cubit.state.code);

  @override
  void dispose() {
    _label.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = widget.cubit;
    final longest = _codeLength > (cubit.request.article?.code.length ?? 0)
        ? _codeLength
        : cubit.request.article!.code.length;
    final label = EteeloTextInput(
      controller: _label,
      label: l10n.boutiqueStockLabel,
      placeholder: l10n.boutiqueStockLabelHint,
      required: true,
      autofocus: cubit.isNew,
      capitalization: EteeloTextCapitalization.sentence,
      inputFormatters: [LengthLimitingTextInputFormatter(255)],
      onChanged: cubit.setLabel,
    );
    final code = EteeloTextInput(
      controller: _code,
      label: l10n.boutiqueStockCode,
      placeholder: l10n.boutiqueStockCodeAuto,
      capitalization: EteeloTextCapitalization.none,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9_-]')),
        LengthLimitingTextInputFormatter(longest),
        TextInputFormatter.withFunction(
          (_, after) => after.copyWith(text: after.text.toUpperCase()),
        ),
      ],
      onChanged: cubit.setCode,
    );
    final phone =
        MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phone) ...[
            label,
            const SizedBox(height: AppSpacing.sm),
            code,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: label),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: AppDimensions.boutiqueStockCodeWidth,
                  child: code,
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.boutiqueStockFamily,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.tight,
            runSpacing: AppSpacing.xs,
            children: [
              for (final family in ArticleFamily.values)
                BoutiqueChoiceChip(
                  label: BoutiqueFamilyStyle.labelOf(family, l10n),
                  icon: BoutiqueFamilyStyle.iconOf(family),
                  selected: cubit.state.family == family,
                  onTap: () => cubit.setFamily(family),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
