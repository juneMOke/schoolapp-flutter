import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_phone_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le payeur, facultatif : replié sur « Nommer le payeur », ouvert sur ses
/// champs ; « Client de passage » les vide et referme.
class PosPayer extends StatefulWidget {
  final CartPayer payer;

  /// Le payeur reconnu au répertoire pour ce numéro.
  final BoutiquePayer? match;
  final ValueChanged<CartPayer> onChanged;

  const PosPayer({
    super.key,
    required this.payer,
    required this.match,
    required this.onChanged,
  });

  @override
  State<PosPayer> createState() => _PosPayerState();
}

class _PosPayerState extends State<PosPayer> {
  final _phone = TextEditingController();
  final _last = TextEditingController();
  final _middle = TextEditingController();
  final _first = TextEditingController();
  late bool _open = widget.payer != const CartPayer();

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(PosPayer old) {
    super.didUpdateWidget(old);
    if (old.payer == widget.payer) return;
    _fill();
    // Vente finie ou panier vidé : le bloc se replie.
    if (widget.payer == const CartPayer() && !_typing) _open = false;
    _typing = false;
  }

  /// Vrai entre une frappe et son retour : effacer le dernier caractère ne
  /// referme pas le bloc sous les doigts.
  bool _typing = false;

  void _fill() {
    final payer = widget.payer;
    for (final (controller, text) in [
      (_phone, payer.phoneNumber),
      (_last, payer.lastName),
      (_middle, payer.middleName),
      (_first, payer.firstName),
    ]) {
      if (controller.text != text) controller.text = text;
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _last.dispose();
    _middle.dispose();
    _first.dispose();
    super.dispose();
  }

  void _change(CartPayer payer) {
    _typing = true;
    widget.onChanged(payer);
  }

  void _walkIn() {
    setState(() => _open = false);
    widget.onChanged(const CartPayer());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => setState(() => _open = true),
          icon: const Icon(Icons.person_add_alt),
          label: Text(l10n.boutiquePosNamePayer),
        ),
      );
    }
    final payer = widget.payer;
    final match = widget.match;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.boutiquePayerSection,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        EteeloPhoneInput(
          controller: _phone,
          label: l10n.boutiquePayerPhoneLabel,
          onChanged: (text) => _change(payer.copyWith(phoneNumber: text)),
        ),
        if (match != null && !payer.knownFromDirectory) ...[
          const SizedBox(height: AppSpacing.sm),
          _known(l10n, match),
        ],
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, box) {
            final last = _name(
              _last,
              l10n.boutiquePayerLastNameLabel,
              (text) => payer.copyWith(lastName: text),
            );
            final middle = _name(
              _middle,
              l10n.boutiquePayerMiddleNameLabel,
              (text) => payer.copyWith(middleName: text),
            );
            final scale = MediaQuery.textScalerOf(context).scale(1);
            if (box.maxWidth / scale < AppDimensions.boutiquePosPairMin) {
              return Column(
                children: [
                  last,
                  const SizedBox(height: AppSpacing.sm),
                  middle,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: last),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: middle),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        _name(
          _first,
          l10n.boutiquePayerFirstNameLabel,
          (text) => payer.copyWith(firstName: text),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.boutiquePosPayerNote,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _walkIn,
            child: Text(l10n.boutiquePosWalkIn),
          ),
        ),
      ],
    );
  }

  Widget _name(
    TextEditingController controller,
    String label,
    CartPayer Function(String text) next,
  ) => EteeloTextInput(
    controller: controller,
    label: label,
    inputFormatters: [
      LengthLimitingTextInputFormatter(AppConstants.shopNameMaxLength),
    ],
    capitalization: EteeloTextCapitalization.upper,
    onChanged: (text) => _change(next(text)),
  );

  Widget _known(AppLocalizations l10n, BoutiquePayer match) => DecoratedBox(
    decoration: BoxDecoration(
      color: EtTone.ok.soft,
      borderRadius: AppRadius.brMd,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${match.displayName}\n'
              '${l10n.boutiquePayerDirectoryCount(match.saleCount)}',
              style: AppTypography.bodySmall.copyWith(color: EtTone.ok.strong),
            ),
          ),
          TextButton(
            onPressed: () => widget.onChanged(match.toCartPayer()),
            child: Text(l10n.boutiquePayerUse),
          ),
        ],
      ),
    ),
  );
}
