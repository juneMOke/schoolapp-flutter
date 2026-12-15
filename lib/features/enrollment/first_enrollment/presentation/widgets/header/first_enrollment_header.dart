import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_session_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : le bandeau « Première inscription », l'année, l'école et son
/// site ; « Séance photo » et « Nouvelle inscription » à droite dès 820,
/// sous le titre en deux colonnes de 600 à 820 (img12), l'un sous l'autre
/// au téléphone, la pastille au-dessus du titre (img04).
class FirstEnrollmentHeader extends StatelessWidget {
  /// La largeur reçue par la page.
  final double width;

  /// `null` : pas le droit d'inscrire (U7) ou session gelée.
  final VoidCallback? onNewEnrollment;

  const FirstEnrollmentHeader({
    super.key,
    required this.width,
    required this.onNewEnrollment,
  });

  bool get _phone => width < AppBreakpoints.dataTableCardsMax;
  bool get _wide => width >= AppBreakpoints.searchUnfoldMin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.feTitle,
          style: AppTypography.displayMedium.copyWith(
            color: AppColors.kubaBannerOn,
            fontSize: _phone
                ? AppDimensions.feBannerTitleCompact
                : AppDimensions.feBannerTitle,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _subtitle(context, l10n),
          style: AppTextStyles.body.copyWith(
            color: AppColors.presenceMarkOnBannerMuted,
          ),
        ),
      ],
    );
    final create = onNewEnrollment == null
        ? null
        : KubaBannerAction(
            label: l10n.feNewEnrollment,
            icon: Icons.person_add_alt_1_outlined,
            primary: true,
            expand: !_wide,
            onPressed: onNewEnrollment,
          );
    final photo = PhotoSessionButton(onBanner: true, expand: !_wide);

    return Semantics(
      container: true,
      header: true,
      child: KubaBanner(
        stripe: false,
        goldFilet: true,
        child: _wide
            ? _wideLayout(title, photo, create)
            : _stackedLayout(title, photo, create),
      ),
    );
  }

  Widget _wideLayout(Widget title, Widget photo, Widget? create) => Row(
    children: [
      const _Pastille(),
      const SizedBox(width: AppSpacing.lg),
      Expanded(child: title),
      const SizedBox(width: AppSpacing.lg),
      photo,
      if (create != null) ...[const SizedBox(width: AppSpacing.sm), create],
    ],
  );

  Widget _stackedLayout(Widget title, Widget photo, Widget? create) {
    final head = _phone
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Pastille(),
              const SizedBox(height: AppSpacing.md),
              title,
            ],
          )
        : Row(
            children: [
              const _Pastille(),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: title),
            ],
          );
    final actions = _phone
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              photo,
              if (create != null) ...[
                const SizedBox(height: AppSpacing.sm),
                create,
              ],
            ],
          )
        : Row(
            children: [
              Expanded(flex: 2, child: photo),
              if (create != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(flex: 3, child: create),
              ],
            ],
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        head,
        const SizedBox(height: AppSpacing.lg),
        actions,
      ],
    );
  }

  /// « Année scolaire 2026–2027 · Complexe scolaire Eteelo · Gombe » ; ce qui
  /// n'est pas encore connu est omis.
  String _subtitle(BuildContext context, AppLocalizations l10n) {
    final year = context.select<AcademicYearContextBloc, String?>(
      (b) => b.state.context?.academicYear.name,
    );
    final school = _school(context);
    final site = school?.municipality ?? school?.locality;
    return [
      if (year != null) l10n.feSchoolYear(year),
      ?school?.name,
      ?site,
    ].join(' · ');
  }
}

/// L'école de la session ; sans identité montée (test isolé), rien : le
/// bandeau garde l'année seule.
School? _school(BuildContext context) {
  try {
    return context.watch<SchoolIdentityCubit>().state.school;
  } on ProviderNotFoundException {
    return null;
  }
}

class _Pastille extends StatelessWidget {
  const _Pastille();

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.feBannerIcon,
    height: AppDimensions.feBannerIcon,
    decoration: BoxDecoration(
      color: AppColors.kubaBannerOn.withValues(
        alpha: AppDimensions.kubaBannerActionVeil,
      ),
      borderRadius: BorderRadius.circular(AppDimensions.feBannerIconRadius),
      border: Border.all(color: AppColors.presenceMarkOnBannerFaint),
    ),
    child: const Icon(
      Icons.person_add_alt_1_outlined,
      color: AppColors.orDoux,
      size: AppDimensions.feBannerGlyph,
    ),
  );
}
