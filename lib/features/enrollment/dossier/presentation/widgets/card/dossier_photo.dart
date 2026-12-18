import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/avatars/person_photo_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_photo_source.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/student_photo/presentation/edit/student_photo_launcher.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_capture_support.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le cadre photo de la carte (R2) : la photo, ou les initiales et
/// « sans photo » sur la teinte de l'élève. Un appui la prend ou la recadre
/// (G5, `student.photo.write`, hors session gelée), comme en v1.
///
/// M1 : à l'ouverture, la photo arrive tournée de −4° à 0,85 et se pose.
class DossierPhoto extends StatelessWidget {
  final String studentId;
  final String studentName;
  final String initials;
  final Color fill;
  final bool compact;

  const DossierPhoto({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.initials,
    required this.fill,
    this.compact = false,
  });

  double get _w => compact ? PdDim.photoCompactWidth : PdDim.photoWidth;
  double get _h => compact ? PdDim.photoCompactHeight : PdDim.photoHeight;

  @override
  Widget build(BuildContext context) {
    final frame = _frame(context);
    final photo = !photoCaptureSupported
        ? frame
        : PermissionGate.access(
            kStudentPhotoWriteAccess,
            fallback: frame,
            child: SessionWriteGate.builder(
              builder: (context, frozen) =>
                  frozen ? frame : _tappable(context, frame),
            ),
          );
    return _PhotoArrival(child: photo);
  }

  /// G5 : sans photo, la prendre ; avec, la recadrer (comme en v1). La
  /// présence se lit sur la clé de la photo, qui suit l'arrivée d'une prise.
  Widget _tappable(BuildContext context, Widget frame) {
    final key = PersonPhotoScope.maybeOf(context)?.photoKeyOf(studentId);
    if (key == null) return _tap(context, frame, hasPhoto: false);
    return ValueListenableBuilder<String?>(
      valueListenable: key,
      builder: (context, value, _) =>
          _tap(context, frame, hasPhoto: value != null),
    );
  }

  Widget _tap(BuildContext context, Widget frame, {required bool hasPhoto}) {
    final l10n = AppLocalizations.of(context)!;
    final label = hasPhoto
        ? l10n.studentFilePhotoChange
        : l10n.studentFilePhotoAdd;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(PdDim.photoRadius),
          onTap: () => hasPhoto
              ? StudentPhotoLauncher.recrop(
                  context,
                  studentId: studentId,
                  studentName: studentName,
                )
              : StudentPhotoLauncher.capture(
                  context,
                  studentId: studentId,
                  studentName: studentName,
                ),
          child: frame,
        ),
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(PdDim.photoRadius);
    final empty = Container(
      width: _w,
      height: _h,
      color: fill,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            initials,
            style: AppTypography.headlineLarge.copyWith(
              fontFamily: AppTypography.displayLarge.fontFamily,
              fontSize: compact ? null : PdDim.initialsSize,
              color: AppColors.textOnDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.pdNoPhoto.toUpperCase(),
              style: AppTypography.eyebrow.copyWith(
                color: AppColors.textOnDark.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      label: l10n.pdPhotoOf(studentName),
      image: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: AppColors.textOnDark,
            width: PdDim.photoBorder,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.gestureShadow,
              offset: Offset(0, PdDim.hoverShadowY),
              blurRadius: PdDim.hoverShadowBlur,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: PersonPhotoOr(
            personId: studentId,
            size: _w,
            frameHeight: _h,
            frameRadius: radius,
            fallback: empty,
          ),
        ),
      ),
    );
  }
}

/// M1 · photo : tournée de −4° à 0,85, posée après un temps (courbe qui
/// dépasse). Mouvement réduit : en place aussitôt.
class _PhotoArrival extends StatefulWidget {
  final Widget child;

  const _PhotoArrival({required this.child});

  @override
  State<_PhotoArrival> createState() => _PhotoArrivalState();
}

class _PhotoArrivalState extends State<_PhotoArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.emphasis,
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: AppMotion.overshoot,
  );
  bool _started = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (etReduceMotion(context)) {
      _c.value = 1;
    } else {
      _timer = Timer(AppMotion.fast, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (context, child) {
      final t = _a.value;
      return Opacity(
        opacity: _c.value,
        child: Transform.rotate(
          angle: PdDim.photoFromTurn * (1 - t),
          child: Transform.scale(
            scale: PdDim.photoFromScale + (1 - PdDim.photoFromScale) * t,
            child: child,
          ),
        ),
      );
    },
  );
}
