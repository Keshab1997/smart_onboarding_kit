import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_onboarding_kit/smart_onboarding_kit.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('SmartOnboardingFlow switches EN/Bangla live and completes',
      (tester) async {
    final controller = OnboardingController();
    bool? completedWithBangla;

    await tester.pumpWidget(
      MaterialApp(
        home: SmartOnboardingFlow(
          controller: controller,
          appVersion: '1.0.0',
          slides: const [
            OnboardingSlide(
              icon: Icons.account_balance_wallet_rounded,
              titleEn: 'Track Daily Expenses',
              bodyEn: 'Log expenses in seconds — 100% offline.',
              titleBn: 'প্রতিদিনের খরচ লিখুন',
              bodyBn: 'মাত্র কয়েক সেকেন্ডে অফলাইনে হিসাব রাখুন।',
            ),
            OnboardingSlide(
              icon: Icons.lock_rounded,
              titleEn: 'Encrypted Backup',
              bodyEn: 'Your data stays private on your device.',
              titleBn: 'নিরাপদ এনক্রিপ্টেড ব্যাকআপ',
              bodyBn: 'আপনার ডেটা থাকবে সম্পূর্ণ সুরক্ষিত।',
            ),
          ],
          onCompleted: (isBangla) => completedWithBangla = isBangla,
        ),
      ),
    );

    expect(find.text('Track Daily Expenses'), findsOneWidget);

    // Switch live to Bangla!
    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();
    expect(find.text('প্রতিদিনের খরচ লিখুন'), findsOneWidget);

    // Next -> slide 2 -> Get Started (শুরু করুন)
    await tester.tap(find.text('পরবর্তী'));
    await tester.pumpAndSettle();
    expect(find.text('নিরাপদ এনক্রিপ্টেড ব্যাকআপ'), findsOneWidget);

    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();

    expect(completedWithBangla, isTrue);
    expect(await controller.hasCompletedOnboarding(), isTrue);
  });

  testWidgets('WhatsNewSheet shows only on version upgrade', (tester) async {
    final controller = OnboardingController();
    const releaseV1 = WhatsNewRelease(
      version: '1.0.0',
      bulletsEn: ['Initial launch'],
    );
    const releaseV2 = WhatsNewRelease(
      version: '1.1.0',
      bulletsEn: ['Dark mode added'],
      bulletsBn: ['ডার্ক মোড যুক্ত হয়েছে'],
    );

    // First install -> skipped silently, records 1.0.0
    expect(await controller.shouldShowWhatsNew(releaseV1.version), isFalse);
    // Same version -> still false
    expect(await controller.shouldShowWhatsNew(releaseV1.version), isFalse);

    bool? showed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                showed = await WhatsNewSheet.showIfNeeded(
                  context,
                  controller: controller,
                  release: releaseV2,
                  bangla: true,
                );
              },
              child: const Text('Check'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();

    expect(find.text('নতুন কী এসেছে'), findsOneWidget);
    expect(find.text('ডার্ক মোড যুক্ত হয়েছে'), findsOneWidget);

    await tester.tap(find.text('দারুণ!'));
    await tester.pumpAndSettle();
    expect(showed, isTrue);

    // Asking again for 1.1.0 -> false (already seen!)
    expect(await controller.shouldShowWhatsNew('1.1.0'), isFalse);
  });
}
