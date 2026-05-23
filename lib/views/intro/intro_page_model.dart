import 'package:flutter/material.dart';

class IntroPageModel {
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;

  IntroPageModel({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
  });
}
