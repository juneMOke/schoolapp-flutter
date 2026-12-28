import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_preview.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/preview_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page A4, à l'échelle.
class PreviewPaper extends StatelessWidget {
  final PreviewTable table;
  final BoardClass classroom;
  final ListsEnv env;
  final ExportSchool school;

  const PreviewPaper({
    super.key,
    required this.table,
    required this.classroom,
    required this.env,
    required this.school,
  });

  static final _text = AppTypography.bodySmall.copyWith(
    fontSize: AppDimensions.clsListPaperText,
    height: 1.2,
    color: AppColors.financeInk,
  );
  static final _bold = _text.copyWith(fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    final words = PreviewTable.words;
    return Container(
      width: AppDimensions.clsListPaperWidth,
      height: AppDimensions.clsListPaperWidth * AppDimensions.clsListPaperRatio,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
        boxShadow: AppElevation.shadowRaised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(words),
          const SizedBox(height: AppSpacing.sm),
          Text(
            table.title,
            style: _bold.copyWith(fontSize: AppDimensions.clsListPaperTitle),
          ),
          Text(
            [
              classroom.name,
              PreviewTable.subtitle(classroom),
            ].where((part) => part.isNotEmpty).join(' · '),
            style: _text,
          ),
          const SizedBox(height: AppSpacing.tight),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => _rows(context, box.maxHeight),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  words.clsListDocTotal(table.rows.length),
                  style: _bold,
                ),
              ),
              Text(
                words.clsListDocEdited(ListsText.longDay(words, env.today)),
                style: _text,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Autant de lignes que la page en porte, l'en-tête compris ; la dernière
  /// place dit ce qui manque.
  Widget _rows(BuildContext context, double height) {
    final room = (height / AppDimensions.clsListPaperRow).floor() - 1;
    final all = table.rows.length;
    final shown = all <= room ? all : math.max(0, room - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _table(table.rows.take(shown).toList()),
        if (shown < all)
          Text(
            AppLocalizations.of(context)!.clsListPreviewMore(all - shown),
            style: _text,
            maxLines: 1,
          ),
      ],
    );
  }

  Widget _head(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.only(bottom: AppSpacing.tight),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.bleuArdoise)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (school.school case final known?)
                Text(known.name, style: _bold),
              Text(
                [
                  if (school.place.isNotEmpty) school.place,
                  l10n.clsListDocYear(env.yearName),
                ].join(' · '),
                style: _text.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        if (school.logo case final logo?)
          Image.memory(
            logo.bytes,
            height: AppDimensions.clsListPaperMark,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
      ],
    ),
  );

  Widget _table(List<List<String>> rows) {
    Widget cell(String text, TextStyle style) => Container(
      height: AppDimensions.clsListPaperRow,
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
      child: Text(
        text,
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return Table(
      columnWidths: {
        for (final (i, w) in table.weights.indexed) i: FlexColumnWidth(w),
      },
      border: const TableBorder(
        horizontalInside: BorderSide(color: AppColors.border, width: 0.5),
        verticalInside: BorderSide(color: AppColors.border, width: 0.5),
        bottom: BorderSide(color: AppColors.border, width: 0.5),
      ),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: AppColors.bleuArdoise),
          children: [
            for (final h in table.headers)
              cell(h, _bold.copyWith(color: AppColors.textOnDark)),
          ],
        ),
        for (final row in rows)
          TableRow(children: [for (final c in row) cell(c, _text)]),
      ],
    );
  }
}
