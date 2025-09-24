import 'package:flutter/material.dart';

const seedBlue = Color(0xFF4C6FFF);

const appGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFE9F0FF), Color(0xFF4C6FFF)],
);

ThemeData buildTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: seedBlue),
  useMaterial3: true,
  fontFamily: 'Roboto',
);
