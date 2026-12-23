/// Chemins de l'application (contrat partagé).
abstract final class AppRoutes {
  static const String catalogue = '/catalogue';
  static const String monApprentissage = '/mon-apprentissage';
  static const String studio = '/studio';
  static const String profil = '/profil';
  static const String connexion = '/connexion';
  static const String coursDetail = '/cours/:coursId';
  static const String lessonReader =
      '/inscriptions/:inscriptionId/lecons/:leconId';

  static String coursDetailPath(int coursId) => '/cours/$coursId';

  static String lessonReaderPath({
    required int inscriptionId,
    required int leconId,
  }) =>
      '/inscriptions/$inscriptionId/lecons/$leconId';
}
