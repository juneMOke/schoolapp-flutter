import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/banner/bulletins_step_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Les étapes de l'année » : une carte par étape, dans l'ordre où elles se
/// scellent. La frise défile de côté et garde l'étape choisie au milieu.
class BulletinsSteps extends StatefulWidget {
  final List<BulletinUnite> unites;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  const BulletinsSteps({
    super.key,
    required this.unites,
    required this.selectedId,
    required this.onSelect,
  });

  /// La progression d'une étape : celle que l'écran suit, sinon celle que le
  /// serveur annonce.
  static (int, int)? running(ClotureState cloture, BulletinUnite unite) {
    if (cloture.busy && cloture.cible?.id == unite.id) {
      final task = cloture.task;
      return task == null ? (0, 0) : (task.faits, task.total);
    }
    final enCours = unite.clotureEnCours;
    return enCours == null ? null : (enCours.emis, enCours.total);
  }

  @override
  State<BulletinsSteps> createState() => _BulletinsStepsState();
}

class _BulletinsStepsState extends State<BulletinsSteps> {
  final _scroll = ScrollController();
  String? _shown;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _center() {
    if (_shown == widget.selectedId) return;
    final first = _shown == null;
    _shown = widget.selectedId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final index = widget.unites.indexWhere((u) => u.id == widget.selectedId);
      if (index < 0) return;
      double width(BulletinUnite u) => BulletinsStepCard.widthOf(context, u);
      final before = widget.unites
          .take(index)
          .fold<double>(0, (x, u) => x + width(u) + AppSpacing.sm);
      final position = _scroll.position;
      final target =
          (before +
                  width(widget.unites[index]) / 2 -
                  position.viewportDimension / 2)
              .clamp(0.0, position.maxScrollExtent);
      if (first || !resultsMotion(context)) {
        _scroll.jumpTo(target);
      } else {
        unawaited(
          _scroll.animateTo(
            target,
            duration: AppMotion.layout,
            curve: AppMotion.outCurve,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final next = widget.unites.prochaine;
    _center();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppDimensions.rdFriseGap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.bulletinsStepsTitle,
              style: AppTypography.resultsBannerControl.copyWith(
                color: AppColors.kubaBannerOn,
                height: 1.4,
              ),
            ),
            Text(
              l10n.bulletinsStepsRule,
              style: AppTypography.rdCardNote.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
          ],
        ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: l10n.bulletinsStepsGroup,
          child: BlocBuilder<ClotureCubit, ClotureState>(
            buildWhen: (p, c) => p.task != c.task || p.status != c.status,
            builder: (context, cloture) => SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              // La place de l'étiquette « À sceller » et de l'ombre.
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.sm,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    for (final (i, unite) in widget.unites.indexed)
                      ResultsCascade(
                        key: ValueKey(unite.id),
                        index: i,
                        child: BulletinsStepCard(
                          unite: unite,
                          selected: unite.id == widget.selectedId,
                          next: unite.id == next?.id,
                          running: BulletinsSteps.running(cloture, unite),
                          onTap: widget.unites.choisissable(unite)
                              ? () => widget.onSelect(unite.id)
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
