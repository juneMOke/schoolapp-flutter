import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/card/dossier_card_chips.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/card/dossier_landmarks.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/card/dossier_photo.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A · la carte d'élève (R1, R2) : fond sombre, liseré or, photo,
/// matricule, statut, nom, puces (classe, nouvel/ancien, année) et repères.
class DossierStudentCard extends StatelessWidget {
  final DossierFacts facts;

  /// Disposition téléphone : repères 2 × 2.
  final bool phone;

  /// Fenêtre basse (Q11) : photo et nom réduits.
  final bool low;

  const DossierStudentCard({
    super.key,
    required this.facts,
    required this.phone,
    required this.low,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brCard,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
          ),
          border: Border(
            top: BorderSide(color: AppColors.orDoux, width: PdDim.cardAccent),
          ),
        ),
        child: CustomPaint(
          painter: const _DotsPainter(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, box) => _Head(
                  facts: facts,
                  stacked: box.maxWidth < PdDim.cardSideBySideMin,
                  compact: low || box.maxWidth < PdDim.cardSideBySideMin,
                ),
              ),
              DossierLandmarks(facts: facts, twoByTwo: phone),
            ],
          ),
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  final DossierFacts facts;
  final bool stacked;
  final bool compact;

  const _Head({
    required this.facts,
    required this.stacked,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final view = facts.view;
    final s = view.detail.student;
    final photo = DossierPhoto(
      studentId: s.id,
      studentName: DossierTexts.studentName(s),
      initials: DossierTexts.studentInitials(s),
      fill: PdTones.photoFill(s.gender),
      compact: compact && !stacked,
    );
    final family = PersonNameFormat.family(
      lastName: s.lastName,
      surname: s.surname,
    );
    final given = PersonNameFormat.given(s.firstName);
    final nameStyle = AppTypography.serifTitle.copyWith(
      fontSize: compact ? PdDim.nameSizeCompact : PdDim.nameSize,
      color: AppColors.textOnDark,
      fontWeight: FontWeight.w700,
    );
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            DossierMatriculeChip(
              text: DossierTexts(l10n).orDash(view.detail.displayMatricule),
            ),
            DossierStatusPill(status: DossierStatusLook.of(view)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: family),
              if (given.isNotEmpty)
                TextSpan(
                  text: ' $given',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: AppColors.textOnDark.withValues(alpha: 0.82),
                  ),
                ),
            ],
          ),
          style: nameStyle,
        ),
        const SizedBox(height: AppSpacing.sm),
        DossierCardChips(facts: facts),
      ],
    );
    final pad = compact ? PdDim.cardInsetCompact : PdDim.cardInset;
    return Padding(
      padding: EdgeInsets.all(pad),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                photo,
                const SizedBox(height: AppSpacing.lg),
                identity,
              ],
            )
          : Row(
              children: [
                photo,
                const SizedBox(width: AppSpacing.xl),
                Expanded(child: identity),
              ],
            ),
    );
  }
}

/// La trame de points discrète du fond de carte.
class _DotsPainter extends CustomPainter {
  const _DotsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.stateHoverOnDark;
    const step = PdDim.cardInset;
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), PdDim.photoBorder / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter oldDelegate) => false;
}
