import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_preview.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/preview_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut de l'onglet Excel de la classe.
class PreviewSheet extends StatelessWidget {
  static const _rows = 12;

  final PreviewTable table;
  final BoardClass classroom;
  final ExportSchool school;

  const PreviewSheet({
    super.key,
    required this.table,
    required this.classroom,
    required this.school,
  });

  static final _text = AppTypography.bodySmall.copyWith(
    color: AppColors.financeInk,
  );
  static final _bold = _text.copyWith(fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final more = table.rows.length - _rows;
    return Container(
      width: AppDimensions.clsListSheetWidth,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
        boxShadow: AppElevation.shadowRaised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _band(
            AppColors.clsListXlsxInk,
            Text(
              '${table.title} · ${classroom.name}',
              style: _bold.copyWith(color: AppColors.textOnDark),
            ),
          ),
          _band(
            AppColors.surfaceRaised,
            Text(
              [
                school.school?.name ?? '',
                PreviewTable.subtitle(classroom),
              ].where((part) => part.isNotEmpty).join(' · '),
              style: _text,
            ),
          ),
          Table(
            columnWidths: {
              for (final (i, w) in table.weights.indexed) i: FlexColumnWidth(w),
            },
            border: TableBorder.all(color: AppColors.border),
            children: [
              TableRow(
                decoration: const BoxDecoration(
                  color: AppColors.clsListXlsxSoft,
                ),
                children: [for (final h in table.headers) _cell(h, _bold)],
              ),
              for (final row in table.rows.take(_rows))
                TableRow(children: [for (final c in row) _cell(c, _text)]),
            ],
          ),
          if (more > 0)
            _band(
              AppColors.surfaceRaised,
              Text(
                l10n.clsListPreviewMore(more),
                style: _text.copyWith(color: AppColors.textSecondary),
              ),
            ),
          _band(
            AppColors.clsListTrack,
            Text(
              classroom.name,
              style: _bold.copyWith(color: AppColors.clsListXlsxInk),
            ),
          ),
        ],
      ),
    );
  }

  Widget _band(Color fill, Widget child) => Container(
    color: fill,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.tight,
    ),
    child: child,
  );

  Widget _cell(String text, TextStyle style) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.xs,
      vertical: AppSpacing.xs / 2,
    ),
    child: Text(
      text,
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
