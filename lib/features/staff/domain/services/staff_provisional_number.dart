/// Le matricule provisoire d'une fiche créée sur la tablette :
/// « PROV-AG-24189 », en attendant celui du serveur.
///
/// Un repère **d'écran seulement** : jamais envoyé, jamais imprimé, et rien ne
/// se fonde sur lui. Deux agents pourraient porter le même (cinq chiffres
/// tirés de l'identifiant) ; l'identifiant, lui, les distingue toujours.
abstract final class StaffProvisionalNumber {
  static const String prefix = 'PROV-AG-';

  /// Toujours le même pour un même [staffMemberId].
  static String of(String staffMemberId) {
    // Hachage FNV-1a sur 32 bits : stable d'une version de Dart à l'autre,
    // ce que `hashCode` ne promet pas.
    var hash = 0x811c9dc5;
    for (final unit in staffMemberId.toLowerCase().codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return '$prefix${(hash % 100000).toString().padLeft(5, '0')}';
  }
}
