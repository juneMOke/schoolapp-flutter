import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_delivery.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_add_foot.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_add_size_row.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_student_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la popin d'ajout rend ; [from] : le bouton, d'où part l'article qui
/// vole vers le panier.
typedef PosAddition = ({
  Map<String?, int> quantities,
  CartBeneficiary? student,
  Rect from,
});

/// Combien, dans quelles tailles, et pour quel élève (R4).
class PosAddPopin extends StatefulWidget {
  final BoutiqueArticle article;

  /// Le panier et le stock au moment de l'ouverture.
  final PosState state;
  final Future<CartBeneficiary?> Function(BuildContext context) pickStudent;

  const PosAddPopin({
    super.key,
    required this.article,
    required this.state,
    required this.pickStudent,
  });

  @override
  State<PosAddPopin> createState() => _PosAddPopinState();
}

class _PosAddPopinState extends State<PosAddPopin> {
  final _addKey = GlobalKey();
  late final Map<String?, int> _quantities = {
    // Rien à choisir : une pièce est déjà là (I1).
    if (!widget.article.sizeScheme.hasSizes) null: 1,
  };
  CartBeneficiary? _student;

  BoutiqueArticle get _article => widget.article;

  int get _count => _quantities.values.fold(0, (sum, n) => sum + n);

  /// Ce qui ne part pas tout de suite, le panier déjà servi.
  int get _later {
    if (!CartDelivery.controls(_article, widget.state.stock)) return 0;
    var later = 0;
    for (final MapEntry(key: size, value: picked) in _quantities.entries) {
      final left = _left(size);
      if (picked > left) later += picked - left;
    }
    return later;
  }

  int _left(String? size) => PosText.leftOf(
    _article,
    widget.state.stock,
    size: size,
    inCart: _inCart(size),
  );

  int _inCart(String? size) =>
      widget.state.cart.quantityOfSize(_article.id, size);

  Future<void> _choose() async {
    final student = await widget.pickStudent(context);
    if (!mounted || student == null) return;
    setState(() => _student = student);
  }

  void _submit() {
    if (_count == 0) return;
    final box = _addKey.currentContext?.findRenderObject() as RenderBox?;
    Navigator.of(context).pop<PosAddition>((
      quantities: {
        for (final entry in _quantities.entries)
          if (entry.value > 0) entry.key: entry.value,
      },
      student: _student,
      from: box == null ? Rect.zero : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: PosText.familyLine(_article, l10n),
      title: _article.label,
      width: AppDimensions.boutiquePosAddWidth,
      onSubmit: _count == 0 ? null : _submit,
      head: [
        Text(
          PosText.priceRule(_article, l10n),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PosPanel(child: _sizes(l10n)),
          const SizedBox(height: AppSpacing.md),
          PosPanel(child: _forWhom(l10n)),
        ],
      ),
      foot: PosAddFoot(
        article: _article,
        state: widget.state,
        quantities: _quantities,
        student: _student,
        addKey: _addKey,
        onAdd: _count == 0 ? null : _submit,
      ),
    );
  }

  Widget _sizes(AppLocalizations l10n) {
    final keys = _article.sizeScheme.stockKeys;
    final later = _later;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.md,
          children: [
            PosHeading(
              BoutiqueFamilyStyle.iconOf(_article.family),
              _article.sizeScheme.hasSizes
                  ? l10n.boutiquePosQuantityBySize
                  : l10n.boutiquePosQuantity,
            ),
            Text(
              _count == 0
                  ? l10n.boutiquePosNothingSelected
                  : l10n.boutiquePosSelected(_count),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.bleuArdoise,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        for (final (index, size) in keys.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.border),
          PosAddSizeRow(
            article: _article,
            stock: widget.state.stock,
            size: size,
            picked: _quantities[size] ?? 0,
            inCart: _inCart(size),
            onPicked: (value) => setState(() => _quantities[size] = value),
          ),
        ],
        if (later > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          PosLaterNotice(text: l10n.boutiquePosAddLater(later)),
        ],
      ],
    );
  }

  Widget _forWhom(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          PosHeading(Icons.person_outline, l10n.boutiquePosForWhom),
          if (!_article.requiresLevel)
            Text(
              l10n.boutiquePosOptionalHere,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      PosStudentChip(
        student: _student,
        label: _article.requiresLevel
            ? l10n.boutiquePosChooseStudentPrice
            : l10n.boutiquePosChooseStudent,
        onPick: _choose,
        onClear: () => setState(() => _student = null),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        l10n.boutiquePosStudentLater,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}
