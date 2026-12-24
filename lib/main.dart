import 'package:google_fonts/google_fonts.dart';

import 'app/app.dart';
import 'app/di/injection.dart';

import 'package:flutter/material.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  configureDependencies();
  runApp(const MeloraApp());
}
