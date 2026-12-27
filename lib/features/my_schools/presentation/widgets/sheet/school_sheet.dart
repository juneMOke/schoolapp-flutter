import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/sheet/school_sheet_body.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/sheet/school_sheet_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// La fiche d'une école. Les chiffres déjà à l'écran s'affichent tout de
/// suite ; le téléphone et les cycles arrivent avec la réponse de l'école.
class SchoolSheet extends StatefulWidget {
  final SchoolLook look;
  final SchoolsDashboard? dashboard;
  final CollectionPeriod period;
  final DateTime asOf;
  final bool isEntering;
  final VoidCallback onClose;

  /// L'équipe ETEELO règle l'école depuis sa fiche.
  final bool canAdminister;

  /// `null` pendant qu'une école s'ouvre. L'adresse `null` = son accueil.
  final ValueChanged<String?>? onOpen;

  const SchoolSheet({
    super.key,
    required this.look,
    required this.dashboard,
    required this.period,
    required this.asOf,
    required this.isEntering,
    required this.onClose,
    this.canAdminister = false,
    required this.onOpen,
  });

  @override
  State<SchoolSheet> createState() => _SchoolSheetState();
}

class _SchoolSheetState extends State<SchoolSheet> {
  SchoolFigures? _detail;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final detail = await context.read<MySchoolsCubit>().sheet(
      widget.look.school.id,
      widget.period,
    );
    if (mounted && detail != null) setState(() => _detail = detail);
  }

  @override
  Widget build(BuildContext context) {
    final figures = _detail ?? widget.dashboard?.byId(widget.look.school.id);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          SchoolSheetHeader(
            look: widget.look,
            figures: figures,
            onClose: widget.onClose,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xl,
              ),
              child: figures == null
                  ? Text(
                      AppLocalizations.of(context)!.msNoValue,
                      style: const TextStyle(color: AppColors.textMutedAa),
                    )
                  : SchoolSheetBody(
                      look: widget.look,
                      figures: figures,
                      dashboard: widget.dashboard,
                      period: widget.period,
                      asOf: widget.asOf,
                      onOpen: widget.onOpen,
                    ),
            ),
          ),
          _footer(context),
        ],
      ),
    );
  }

  static ButtonStyle _outlined(double height, TextStyle text) =>
      OutlinedButton.styleFrom(
        minimumSize: Size(0, height),
        shape: const StadiumBorder(),
        foregroundColor: AppColors.bleuProfond,
        side: const BorderSide(color: AppColors.finCollectFieldBorder),
        textStyle: text,
      );

  Widget _footer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = pointerTarget(context, 44);
    final text = AppTextStyles.action.copyWith(
      fontFamily: AppTextStyles.moneyTabular.fontFamily,
    );
    final onOpen = widget.onOpen;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: 10,
            overflowSpacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: widget.onClose,
                style: _outlined(height, text),
                child: Text(l10n.msClose),
              ),
              if (widget.canAdminister)
                OutlinedButton.icon(
                  onPressed: onOpen == null
                      ? null
                      : () => onOpen(AppRoutesNames.configurationSettingsPath),
                  style: _outlined(height, text),
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  label: Text(l10n.msAdminister),
                ),
              FilledButton(
                onPressed: onOpen == null ? null : () => onOpen(null),
                style: FilledButton.styleFrom(
                  minimumSize: Size(0, height),
                  shape: const StadiumBorder(),
                  backgroundColor: widget.look.tint.solid,
                  foregroundColor: AppColors.textOnDark,
                  textStyle: text,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        widget.isEntering
                            ? l10n.msEntering
                            : l10n.msEnterSchool,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
