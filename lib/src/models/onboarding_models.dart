import 'package:flutter/material.dart';

/// A single walkthrough slide supporting both English and বাংলা copy.
@immutable
class OnboardingSlide {
  const OnboardingSlide({
    required this.icon,
    required this.titleEn,
    required this.bodyEn,
    this.titleBn,
    this.bodyBn,
    this.accentColor,
  });

  final IconData icon;
  final String titleEn;
  final String bodyEn;
  final String? titleBn;
  final String? bodyBn;
  final Color? accentColor;

  String title({required bool bangla}) =>
      (bangla && titleBn != null && titleBn!.isNotEmpty) ? titleBn! : titleEn;

  String body({required bool bangla}) =>
      (bangla && bodyBn != null && bodyBn!.isNotEmpty) ? bodyBn! : bodyEn;
}

/// Release changelog highlights for [WhatsNewSheet].
@immutable
class WhatsNewRelease {
  const WhatsNewRelease({
    required this.version,
    required this.bulletsEn,
    this.bulletsBn,
    this.headlineEn = "What's New",
    this.headlineBn = 'নতুন কী এসেছে',
  });

  final String version;
  final List<String> bulletsEn;
  final List<String>? bulletsBn;
  final String headlineEn;
  final String headlineBn;

  String headline({required bool bangla}) => bangla ? headlineBn : headlineEn;

  List<String> bullets({required bool bangla}) =>
      (bangla && bulletsBn != null && bulletsBn!.isNotEmpty)
          ? bulletsBn!
          : bulletsEn;
}
