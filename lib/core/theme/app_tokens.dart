import 'package:flutter/animation.dart';

/// Echelle d'espacement de ui-context.md.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Marge de page.
  static const double pageMargin = 20;

  /// Rythme vertical entre sections.
  static const double section = 28;

  /// Marge interieure d'une carte.
  static const double cardPadding = 16;

  /// Marge basse du contenu au-dessus de la barre de navigation flottante.
  static const double bottomNavClearance = 96;
}

/// Rayons de ui-context.md.
abstract final class AppRadius {
  static const double sm = 8;
  static const double field = 12;
  static const double md = 16;
  static const double card = 20;
  static const double xl = 24;

  /// Pilule (boutons, filtres, pastilles, barre de navigation).
  static const double pill = 9999;
}

/// Durees et courbes de mouvement de formaflow_design_system.md.
abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);
}
