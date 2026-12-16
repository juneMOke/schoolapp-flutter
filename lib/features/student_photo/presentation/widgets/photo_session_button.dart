import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_capture_support.dart';

/// « Séance photo », dans la barre de résultats des listes d'inscription.
/// Absent — pas désactivé — sans `student.photo.write`.
class PhotoSessionButton extends StatelessWidget {
  /// Posé sur un bandeau kuba (contour clair) ; faux par défaut.
  final bool onBanner;

  /// Pleine largeur (sous le titre d'un bandeau étroit).
  final bool expand;

  const PhotoSessionButton({
    super.key,
    this.onBanner = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!photoCaptureSupported) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return PermissionGate.access(
      kStudentPhotoWriteAccess,
      child: SessionWriteGate(
        child: onBanner
            ? KubaBannerAction(
                label: l10n.photoSessionButton,
                icon: Icons.photo_camera_outlined,
                expand: expand,
                onPressed: () => context.pushNamed(AppRoutesNames.photoSession),
              )
            : EteeloButton.secondary(
                label: l10n.photoSessionButton,
                icon: Icons.photo_camera_outlined,
                fullWidth: expand,
                onPressed: () => context.pushNamed(AppRoutesNames.photoSession),
              ),
      ),
    );
  }
}
