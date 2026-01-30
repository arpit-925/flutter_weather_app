import 'package:flutter/material.dart';

class Constants {
  static const Color primaryColor = Color.fromARGB(255, 134, 107, 252);
  static const Color secondaryColor = Color(0xffa1c6fd);
  static const Color tertiaryColor = Color(0xff205cf1);
  static const Color blackColor = Color(0xff000000);
  static const Color greyColor = Color(0xff9b9b9b);

  static final Shader temperatureShader = const LinearGradient(
    colors: [Color(0xffABcff2), Color.fromARGB(235, 75, 111, 147)],
  ).createShader(const Rect.fromLTWH(0, 0, 200, 80));

  static const LinearGradient linearGradientBlue = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.topLeft,
    colors: [Color(0xffABcff2), Color.fromARGB(255, 101, 156, 211)],
  );
}
