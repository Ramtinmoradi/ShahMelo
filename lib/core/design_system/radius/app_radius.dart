import 'package:material_ui/material_ui.dart';

abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double playerArtwork = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double full = 9999;

  static const BorderRadius checkboxRadius = BorderRadius.all(
    Radius.circular(xs),
  );
  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius playerArtworkRadius = BorderRadius.all(
    Radius.circular(playerArtwork),
  );
  static const BorderRadius xlRadius = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(full),
  );
}
