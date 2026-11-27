# smart_onboarding_kit

Drop-in Flutter first-launch onboarding + version-aware **"What's New"** release highlights kit:

- **Live English / বাংলা Language Switcher** right inside the onboarding walkthrough
- **Material 3 PageView Slides** with animated dot indicators, Skip, Next, and Get Started (`শুরু করুন`)
- **Automatic Version-Aware `WhatsNewSheet`** — stays quiet on fresh installs and pops up once automatically when existing users update to a new version

## Install

```yaml
dependencies:
  smart_onboarding_kit:
    git:
      url: https://github.com/Keshab1997/smart_onboarding_kit.git
      ref: main
```

## Quick Start

```dart
final onboarding = OnboardingController();

// 1) First-launch onboarding:
SmartOnboardingFlow(
  controller: onboarding,
  appVersion: '1.0.0',
  slides: const [
    OnboardingSlide(
      icon: Icons.bolt_rounded,
      titleEn: 'Fast & Offline',
      bodyEn: 'Works smoothly even without internet.',
      titleBn: 'দ্রুত ও অফলাইন',
      bodyBn: 'ইন্টারনেট ছাড়াই সহজে ব্যবহার করুন।',
    ),
  ],
  onCompleted: (isBangla) {
    // Save language preference & open HomeScreen
  },
);

// 2) Show "What's New" automatically after an update:
await WhatsNewSheet.showIfNeeded(
  context,
  controller: onboarding,
  bangla: isBangla,
  release: const WhatsNewRelease(
    version: '1.2.0',
    bulletsEn: ['Encrypted backups', 'Dark theme polish'],
    bulletsBn: ['এনক্রিপ্টেড ব্যাকআপ', 'নতুন ডার্ক থিম'],
  ),
);
```
