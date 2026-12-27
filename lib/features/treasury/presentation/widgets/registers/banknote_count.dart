import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_failure_text.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Lit les coupures d'une devise.
typedef BanknotesLoader =
    Future<Either<Failure, List<int>>> Function(TreasuryCurrency currency);

/// Compter la caisse billet par billet : une ligne par coupure, le total en
/// bas. Le total remplit le montant ([onTotal]) dès qu'un nombre change ;
/// rien n'est rempli tant que rien n'est compté.
class BanknoteCount extends StatefulWidget {
  final TreasuryCurrency currency;
  final BanknotesLoader loader;

  /// Les billets déjà comptés, tenus à jour ici et gardés par la saisie.
  final Map<int, int> counts;
  final bool enabled;
  final ValueChanged<int> onTotal;

  const BanknoteCount({
    super.key,
    required this.currency,
    required this.loader,
    required this.counts,
    required this.enabled,
    required this.onTotal,
  });

  @override
  State<BanknoteCount> createState() => _BanknoteCountState();
}

class _BanknoteCountState extends State<BanknoteCount> {
  List<int>? _values;
  Failure? _failure;
  final _counts = <int, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failure != null) setState(() => _failure = null);
    final result = await widget.loader(widget.currency);
    if (!mounted) return;
    setState(
      () => result.fold((failure) => _failure = failure, (values) {
        _values = values;
        for (final value in values) {
          _counts[value] = TextEditingController(
            text: '${widget.counts[value] ?? 0}',
          );
        }
      }),
    );
  }

  @override
  void dispose() {
    for (final count in _counts.values) {
      count.dispose();
    }
    super.dispose();
  }

  int _countOf(int value) => int.tryParse(_counts[value]!.text) ?? 0;

  int get _total =>
      _counts.keys.fold(0, (total, value) => total + value * _countOf(value));

  void _step(int value, int delta) {
    _counts[value]!.text = '${_countOf(value) + delta}';
    _changed();
  }

  void _changed() {
    setState(() {});
    for (final value in _counts.keys) {
      widget.counts[value] = _countOf(value);
    }
    widget.onTotal(_total);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_failure case final failure?) {
      return TreasuryNote(
        icon: Icons.error_outline,
        tone: TreasuryTones.outflow,
        text: l10n.treasuryNotesFailed(l10n.treasuryFailureReason(failure)),
        action: EteeloButton.ghost(
          label: l10n.treasuryRetry,
          fullWidth: false,
          onPressed: _load,
        ),
      );
    }
    final values = _values;
    if (values == null) {
      return Semantics(
        label: l10n.treasuryNotesLoading,
        child: const EteeloSkeletonBox(
          height: AppDimensions.treasuryNewRegisterMinHeight,
          borderRadius: AppRadius.brMd,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heads(l10n),
        for (final value in values) ...[
          const Divider(height: 1, color: AppColors.border),
          _row(l10n, value),
        ],
        const Divider(height: 1, thickness: 2, color: AppColors.bleuProfond),
        const SizedBox(height: AppSpacing.sm),
        _totalRow(l10n),
      ],
    );
  }

  Widget _heads(AppLocalizations l10n) {
    Widget head(String text, TextAlign align) => Text(
      text.toUpperCase(),
      textAlign: align,
      style: AppTypography.labelCaps.copyWith(color: AppColors.textSecondary),
    );
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(child: head(l10n.treasuryNotesValue, TextAlign.start)),
            Expanded(
              flex: 2,
              child: head(l10n.treasuryNotesCount, TextAlign.center),
            ),
            Expanded(child: head(l10n.treasuryNotesSubtotal, TextAlign.end)),
          ],
        ),
      ),
    );
  }

  Widget _row(AppLocalizations l10n, int value) {
    final face = TreasuryFormat.bare(value, widget.currency);
    final count = _countOf(value);
    final tone = TreasuryTones.currency(widget.currency);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: AppDimensions.treasuryNoteSwatchWidth,
                  height: AppDimensions.treasuryNoteSwatchHeight,
                  decoration: BoxDecoration(
                    color: tone.soft,
                    border: Border.all(color: tone.border),
                    borderRadius: AppRadius.brSm,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: _fitted(face, Alignment.centerLeft)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          _stepButton(
            Icons.remove,
            l10n.treasuryNotesLess(face),
            count > 0 ? () => _step(value, -1) : null,
          ),
          const SizedBox(width: AppSpacing.xs),
          _field(l10n, value, face),
          const SizedBox(width: AppSpacing.xs),
          _stepButton(
            Icons.add,
            l10n.treasuryNotesMore(face),
            () => _step(value, 1),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _fitted(
              TreasuryFormat.money(value * count, widget.currency),
              Alignment.centerRight,
              muted: count == 0,
            ),
          ),
        ],
      ),
    );
  }

  /// Un montant ne passe jamais à la ligne : trop long, il rétrécit.
  Widget _fitted(String text, Alignment alignment, {bool muted = false}) =>
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: Text(
          text,
          softWrap: false,
          style: AppTextStyles.moneyTabular.copyWith(
            fontWeight: muted ? FontWeight.w400 : FontWeight.w600,
            color: muted ? AppColors.textMuted : AppColors.textPrimary,
          ),
        ),
      );

  Widget _stepButton(IconData icon, String tooltip, VoidCallback? onPressed) {
    final side = pointerTarget(context, AppDimensions.treasuryNoteStep);
    return IconButton(
      onPressed: widget.enabled ? onPressed : null,
      tooltip: tooltip,
      icon: Icon(icon, size: AppDimensions.financeRowIconSize),
      color: AppColors.financeInk,
      style: IconButton.styleFrom(
        fixedSize: Size.square(side),
        minimumSize: Size.square(side),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: AppColors.surfaceRaised,
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
    );
  }

  Widget _field(AppLocalizations l10n, int value, String face) => SizedBox(
    width: AppDimensions.treasuryNoteCountWidth,
    child: Semantics(
      label: l10n.treasuryNotesOf(face),
      child: TextField(
        controller: _counts[value],
        enabled: widget.enabled,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(5),
        ],
        // Toucher le nombre le choisit : la frappe le remplace.
        onTap: () => _counts[value]!.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _counts[value]!.text.length,
        ),
        onChanged: (_) => _changed(),
        style: AppTextStyles.moneyTabular.copyWith(fontWeight: FontWeight.w600),
        decoration: const InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.surfaceRaised,
          contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          border: OutlineInputBorder(
            borderRadius: AppRadius.brMd,
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.brMd,
            borderSide: BorderSide(color: AppColors.border),
          ),
        ),
      ),
    ),
  );

  Widget _totalRow(AppLocalizations l10n) => Semantics(
    liveRegion: true,
    child: Row(
      children: [
        Expanded(
          child: Text(l10n.treasuryNotesTotal, style: AppTypography.titleSmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              TreasuryFormat.money(_total, widget.currency),
              softWrap: false,
              style: AppTextStyles.moneyTabular.copyWith(
                fontSize: AppDimensions.treasuryPeriodTotalSize,
                fontWeight: FontWeight.w800,
                color: AppColors.bleuProfond,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
