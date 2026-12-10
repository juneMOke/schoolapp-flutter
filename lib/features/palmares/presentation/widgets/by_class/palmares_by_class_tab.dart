import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/by_class/palmares_class_block_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Par classe (P10) : un bloc par classe du périmètre et, quand il
/// y en a plusieurs, les raccourcis « Aller à : 5e A · 5e B… » (I4).
class PalmaresByClassTab extends StatefulWidget {
  final PalmaresProclamation proclamation;
  final ValueChanged<PalmaresClassBlock> onPrint;
  final ValueChanged<PalmaresClassBlock> onCeremony;

  const PalmaresByClassTab({
    super.key,
    required this.proclamation,
    required this.onPrint,
    required this.onCeremony,
  });

  @override
  State<PalmaresByClassTab> createState() => _PalmaresByClassTabState();
}

class _PalmaresByClassTabState extends State<PalmaresByClassTab> {
  final _keys = <String, GlobalKey>{};

  GlobalKey _keyOf(String classroomId) =>
      _keys.putIfAbsent(classroomId, GlobalKey.new);

  void _goTo(String classroomId) {
    final target = _keys[classroomId]?.currentContext;
    if (target == null) return;
    final motion = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    unawaited(
      Scrollable.ensureVisible(
        target,
        duration: motion ? AppMotion.layout : Duration.zero,
        curve: AppMotion.outCurve,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocks = widget.proclamation.blocs;
    final seuil = widget.proclamation.entete.base.seuil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (blocks.length > 1) ...[
          Wrap(
            spacing: AppDimensions.spacingS,
            runSpacing: AppDimensions.spacingXS,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.rplGoTo,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              for (final b in blocks)
                ActionChip(
                  label: Text(b.classe),
                  onPressed: () => _goTo(b.classroomId),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingM),
        ],
        for (final (i, b) in blocks.indexed) ...[
          if (i > 0) const SizedBox(height: AppDimensions.spacingL),
          EteeloEntrance(
            index: i < 6 ? i : 6,
            child: PalmaresClassBlockView(
              key: _keyOf(b.classroomId),
              block: b,
              seuil: seuil,
              onPrint: () => widget.onPrint(b),
              onCeremony: () => widget.onCeremony(b),
            ),
          ),
        ],
      ],
    );
  }
}
